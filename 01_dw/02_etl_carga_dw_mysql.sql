-- ============================================================================
-- ETL DE CARGA: OLTP (dyjdb) -> DATA WAREHOUSE (datahouse)
-- Version corregida para MySQL / MariaDB (motor real: 12.3.2-MariaDB)
--
-- CAMBIOS respecto al original (02_etl_carga_dw.sql):
--   1. Toda la sintaxis Postgres (TO_CHAR, EXTRACT, GENERATE_SERIES,
--      DATE_TRUNC, MAKE_DATE, ON CONFLICT, IS DISTINCT FROM, d::date)
--      fue reemplazada por su equivalente MySQL/MariaDB.
--   2. Los esquemas "staging.*" y "dw.*" no existen en ningun DDL que
--      me pasaste. Asumo que ambas bases viven en el MISMO servidor
--      MariaDB (asi es como cargaste dyjdb con xampp), asi que se
--      consulta directo "dyjdb.<tabla>" como fuente, y "datahouse.<tabla>"
--      como destino (el nombre real de tu base DW segun el DDL).
--      Si en realidad vas a tener un servidor de staging separado,
--      avisame y lo ajusto a un enfoque con federated/dblink o con
--      un paso previo de export/import.
--   3. BUG corregido: compraestandar NO tiene columna `fecha` (solo
--      `fechaProv`). El filtro incremental usaba c.fecha y hubiera
--      tronado con "Unknown column".
--   4. Se agregaron las cargas de dim_punto_venta, dim_tipo_documento,
--      dim_periodo_control y dim_activo + fact_activos_fijos, que el
--      DDL define y el ETL original referenciaba (via JOIN) pero nunca
--      insertaba -> esas llaves foraneas siempre iban a salir NULL.
--   5. Se corrigio el tipo de dim_empresa.estado (VARCHAR en el DW vs
--      INT en el origen) mapeando 1/0 -> 'ACTIVO'/'INACTIVO', igual que
--      ya se hacia en dim_tercero.
-- ============================================================================

-- ============================================================================
-- PASO 0 - Ejecutar UNA SOLA VEZ (no forma parte de la corrida periodica)
-- Agrega llaves unicas necesarias para poder hacer upsert idempotente,
-- y crea la tabla de checkpoints que el ETL original daba por existente.
-- ============================================================================
--ALTER TABLE datahouse.dim_cuenta_contable   ADD UNIQUE KEY ux_dim_cuenta_origen     (id_cuenta_origen);
--ALTER TABLE datahouse.dim_responsable       ADD UNIQUE KEY ux_dim_responsable_origen (id_persona_origen);
--ALTER TABLE datahouse.dim_punto_venta       ADD UNIQUE KEY ux_dim_puntoventa_origen (id_punto_venta_origen);
--ALTER TABLE datahouse.dim_tipo_documento    ADD UNIQUE KEY ux_dim_tipodoc_origen    (id_tipo_origen);
--ALTER TABLE datahouse.dim_periodo_control   ADD UNIQUE KEY ux_dim_periodo_origen    (id_periodo_origen);
--ALTER TABLE datahouse.dim_activo            ADD UNIQUE KEY ux_dim_activo_origen     (id_activo_origen);
--ALTER TABLE datahouse.fact_control_cierre   ADD UNIQUE KEY ux_fact_control_origen   (id_registro_origen);
CREATE TABLE IF NOT EXISTS datahouse.etl_ultima_carga (
    tabla   VARCHAR(50)  NOT NULL,
    fecha   DATETIME     NOT NULL,
    PRIMARY KEY (tabla)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Recursividad de CTE necesaria para generar ~6570 dias de dim_tiempo
-- (default en MariaDB es 1000). Ejecutar en cada sesion que corra el paso 1.
SET SESSION max_recursive_iterations = 10000;
-- ============================================================================
-- 1. DIMENSION TIEMPO (se genera una sola vez, rango amplio 2015-2032)
-- ============================================================================
INSERT INTO datahouse.dim_tiempo
    (id_tiempo, fecha, anio, mes, nombre_mes, trimestre,
     dia, dia_semana, es_fin_mes, gestion_fiscal)
WITH RECURSIVE seq (n) AS (
    SELECT 0
    UNION ALL
    SELECT n + 1 FROM seq WHERE n < DATEDIFF('2032-12-31', '2015-01-01')
)
SELECT
    CAST(DATE_FORMAT(d, '%Y%m%d') AS UNSIGNED),
    d,
    YEAR(d),
    MONTH(d),
    ELT(MONTH(d), 'Enero','Febrero','Marzo','Abril','Mayo','Junio',
                   'Julio','Agosto','Septiembre','Octubre','Noviembre','Diciembre'),
    QUARTER(d),
    DAY(d),
    ELT(WEEKDAY(d) + 1, 'Lunes','Martes','Miercoles','Jueves','Viernes','Sabado','Domingo'),
    (d = LAST_DAY(d)),
    YEAR(d)
FROM (
    SELECT DATE_ADD('2015-01-01', INTERVAL n DAY) AS d FROM seq
) t
ON DUPLICATE KEY UPDATE fecha = VALUES(fecha);   -- idempotente: no cambia nada en re-corridas

-- ============================================================================
-- 2. DIM_EMPRESA (SCD tipo 2: cierra version anterior si cambio estado/comision)
-- ============================================================================

-- 2.1 Cerrar versiones vigentes que cambiaron en el origen
UPDATE datahouse.dim_empresa d
JOIN dyjdb.empresa s ON d.id_empresa_origen = s.idempresa
SET d.fecha_fin_scd = CURRENT_DATE() - INTERVAL 1 DAY,
    d.es_version_actual = FALSE
WHERE d.es_version_actual = TRUE
  AND (
        NOT (d.estado <=> (CASE WHEN s.estado = 1 THEN 'ACTIVO' ELSE 'INACTIVO' END))
     OR NOT (d.comision_pct <=> s.comision)
      );

-- 2.2 Insertar version nueva para empresas nuevas o que cambiaron
INSERT INTO datahouse.dim_empresa
    (id_empresa_origen, razon_social, nit, mes_cierre, actividad,
     comision_pct, estado, fecha_inicio_scd, fecha_fin_scd, es_version_actual)
SELECT s.idempresa, s.razonSocial, s.nit, s.mesCierre, s.actividad,
       s.comision,
       CASE WHEN s.estado = 1 THEN 'ACTIVO' ELSE 'INACTIVO' END,
       CURRENT_DATE(), NULL, TRUE
FROM dyjdb.empresa s
LEFT JOIN datahouse.dim_empresa d
       ON d.id_empresa_origen = s.idempresa AND d.es_version_actual = TRUE
WHERE d.sk_empresa IS NULL;

-- ============================================================================
-- 3. DIM_TERCERO (deduplicado por NIT desde la tabla `nit`)
-- ============================================================================
INSERT INTO datahouse.dim_tercero (nit, razon_social, tipo_tercero, estado)
SELECT DISTINCT s.nit, s.razonsocial, 'AMBOS',
       CASE WHEN s.estado = 1 THEN 'ACTIVO' ELSE 'INACTIVO' END
FROM dyjdb.nit s
WHERE s.nit IS NOT NULL
ON DUPLICATE KEY UPDATE
    razon_social = VALUES(razon_social),
    estado       = VALUES(estado);

-- ============================================================================
-- 4. DIM_CUENTA_CONTABLE
-- ============================================================================
INSERT INTO datahouse.dim_cuenta_contable
    (id_cuenta_origen, codigo, nombre, nivel, tipo, id_cuenta_padre)
SELECT idcuenta, cod, nombre, nivel, tipo, pertenece
FROM dyjdb.cuenta
ON DUPLICATE KEY UPDATE
    codigo = VALUES(codigo),
    nombre = VALUES(nombre),
    nivel  = VALUES(nivel),
    tipo   = VALUES(tipo);

-- ============================================================================
-- 5. DIM_RESPONSABLE
-- ============================================================================
INSERT INTO datahouse.dim_responsable (id_persona_origen, nombre_completo, estado)
SELECT idpersona,
       COALESCE(fullname, CONCAT(nombre, ' ', paterno, ' ', IFNULL(materno, ''))),
       CASE WHEN estado = 1 THEN 'ACTIVO' ELSE 'INACTIVO' END
FROM dyjdb.persona
ON DUPLICATE KEY UPDATE
    nombre_completo = VALUES(nombre_completo),
    estado          = VALUES(estado);

-- ============================================================================
-- 6. DIM_PUNTO_VENTA  (faltaba en el ETL original: fact_ventas/fact_compras
--    la usaban por JOIN pero nunca se cargaba)
-- ============================================================================
INSERT INTO datahouse.dim_punto_venta (id_punto_venta_origen, nombre, id_empresa_origen)
SELECT idPuntoVenta, nombre, idEmpresa
FROM dyjdb.puntoventa
ON DUPLICATE KEY UPDATE
    nombre            = VALUES(nombre),
    id_empresa_origen = VALUES(id_empresa_origen);

-- ============================================================================
-- 7. DIM_TIPO_DOCUMENTO (faltaba; fuente = tipofactura)
-- ============================================================================
INSERT INTO datahouse.dim_tipo_documento (id_tipo_origen, descripcion)
SELECT idtipo, nombre
FROM dyjdb.tipofactura
ON DUPLICATE KEY UPDATE descripcion = VALUES(descripcion);

-- ============================================================================
-- 8. DIM_PERIODO_CONTROL (faltaba; fuente = control_periodos)
-- ============================================================================
INSERT INTO datahouse.dim_periodo_control
    (id_periodo_origen, gestion, mes, nombre_mes, fecha_inicio, fecha_fin, estado_periodo)
SELECT idperiodo, gestion, mes, nombre_mes, fecha_inicio, fecha_fin, estado
FROM dyjdb.control_periodos
ON DUPLICATE KEY UPDATE
    estado_periodo = VALUES(estado_periodo),
    fecha_fin      = VALUES(fecha_fin);

-- ============================================================================
-- 9. DIM_ACTIVO (faltaba; fuente = activos)
-- ============================================================================
INSERT INTO datahouse.dim_activo
    (id_activo_origen, clase, descripcion, codigo, bien_depreciable)
SELECT idactivos, clase, descripcion, codigo, bienDepresiable
FROM dyjdb.activos
ON DUPLICATE KEY UPDATE
    descripcion      = VALUES(descripcion),
    bien_depreciable = VALUES(bien_depreciable);

-- ============================================================================
-- 10. FACT_VENTAS (incremental: solo filas con fecha >= ultima carga)
--     Fuente: ventaestandar (grueso del volumen).
--     Pendiente (no incluido, igual que en el original): tabla `venta`
--     (la que trae IUE) todavia no se integra a este hecho.
-- ============================================================================
INSERT INTO datahouse.fact_ventas
    (id_venta_origen, id_tiempo, sk_empresa, sk_tercero,
     sk_punto_venta, sk_cuenta, sk_tipo_doc, sk_responsable,
     numero_factura, importe_total, subtotal, descuento,
     importe_debito, debito_fiscal, importe_ice, origen_tabla)
SELECT
    v.idventa,
    CAST(DATE_FORMAT(v.fechaCliente, '%Y%m%d') AS UNSIGNED),
    de.sk_empresa,
    dt.sk_tercero,
    dp.sk_punto_venta,
    dc.sk_cuenta,
    dtd.sk_tipo_doc,
    dr.sk_responsable,
    v.numFact,
    v.importeTotal,
    v.subtotal,
    v.descuento,
    v.importedebito,
    v.debitofiscal,
    v.importeICETasa,
    'ventaestandar'
FROM dyjdb.ventaestandar v
LEFT JOIN dyjdb.puntoventa pv           ON pv.idPuntoVenta = v.idpuntoVenta
LEFT JOIN datahouse.dim_empresa de      ON de.id_empresa_origen = pv.idEmpresa AND de.es_version_actual = TRUE
LEFT JOIN datahouse.dim_tercero dt      ON dt.nit = v.nitCliente
LEFT JOIN datahouse.dim_punto_venta dp  ON dp.id_punto_venta_origen = v.idpuntoVenta
LEFT JOIN datahouse.dim_cuenta_contable dc ON dc.id_cuenta_origen = v.idcuenta
LEFT JOIN datahouse.dim_tipo_documento dtd ON dtd.id_tipo_origen = v.tipoestado
LEFT JOIN datahouse.dim_responsable dr  ON dr.id_persona_origen = v.idresponsable
WHERE v.fecha >= (SELECT COALESCE(MAX(fecha), '1900-01-01') FROM datahouse.etl_ultima_carga WHERE tabla = 'ventaestandar')
  AND NOT EXISTS (
        SELECT 1 FROM datahouse.fact_ventas fv
        WHERE fv.id_venta_origen = v.idventa AND fv.origen_tabla = 'ventaestandar'
      );

-- ============================================================================
-- 11. FACT_COMPRAS (incremental, desde compraestandar)
--     BUG corregido: la fuente no tiene columna `fecha`, es `fechaProv`.
-- ============================================================================
INSERT INTO datahouse.fact_compras
    (id_compra_origen, id_tiempo, sk_empresa, sk_tercero,
     sk_punto_venta, sk_cuenta, sk_tipo_doc, sk_responsable,
     numero_factura, importe_total, importe_neto,
     credito_fiscal, descuentos, origen_tabla)
SELECT
    c.idcompra,
    CAST(DATE_FORMAT(c.fechaProv, '%Y%m%d') AS UNSIGNED),
    de.sk_empresa,
    dt.sk_tercero,
    dp.sk_punto_venta,
    dc.sk_cuenta,
    dtd.sk_tipo_doc,
    dr.sk_responsable,
    c.numfact,
    c.importetotal,
    c.subtotal,
    c.creditoFiscal,
    c.descuentos,
    'compraestandar'
FROM dyjdb.compraestandar c
LEFT JOIN dyjdb.puntoventa pv           ON pv.idPuntoVenta = c.idPuntoVenta
LEFT JOIN datahouse.dim_empresa de      ON de.id_empresa_origen = pv.idEmpresa AND de.es_version_actual = TRUE
LEFT JOIN datahouse.dim_tercero dt      ON dt.nit = CAST(c.nitProv AS CHAR)
LEFT JOIN datahouse.dim_punto_venta dp  ON dp.id_punto_venta_origen = c.idPuntoVenta
LEFT JOIN datahouse.dim_cuenta_contable dc ON dc.id_cuenta_origen = c.idcuenta
LEFT JOIN datahouse.dim_tipo_documento dtd ON dtd.id_tipo_origen = c.tipo
LEFT JOIN datahouse.dim_responsable dr  ON dr.id_persona_origen = c.responsable
WHERE c.fechaProv >= (SELECT COALESCE(MAX(fecha), '1900-01-01') FROM datahouse.etl_ultima_carga WHERE tabla = 'compraestandar')
  AND NOT EXISTS (
        SELECT 1 FROM datahouse.fact_compras fc
        WHERE fc.id_compra_origen = c.idcompra AND fc.origen_tabla = 'compraestandar'
      );

-- ============================================================================
-- 12. FACT_LIQUIDACION_IMPUESTOS (desde kardex_registro, 1 fila x empresa-mes)
-- ============================================================================
INSERT INTO datahouse.fact_liquidacion_impuestos
    (id_kardex_origen, id_tiempo, sk_empresa, gestion, mes,
     total_ventas, total_compras, iva, it,
     saldo_iva, saldo_it, saldo_iue, comision, saldo_mes_anterior)
SELECT
    k.idkardex,
    CAST(DATE_FORMAT(
        LAST_DAY(STR_TO_DATE(CONCAT(k.gestion, '-', k.mes, '-01'), '%Y-%m-%d')),
        '%Y%m%d') AS UNSIGNED),
    de.sk_empresa,
    k.gestion, k.mes, k.ventas, k.compras, k.ivas, k.it,
    NULL, k.saldo_it, NULL, k.comision, k.saldo_mes_anterior
FROM dyjdb.kardex_registro k
LEFT JOIN datahouse.dim_empresa de ON de.id_empresa_origen = k.idempresa AND de.es_version_actual = TRUE
WHERE NOT EXISTS (
        SELECT 1 FROM datahouse.fact_liquidacion_impuestos f
        WHERE f.id_kardex_origen = k.idkardex
      );

-- ============================================================================
-- 13. FACT_CONTROL_CIERRE (desde control_registros, con metrica de SLA)
--     Ahora con upsert real: el estado (borrador/enviado/aprobado/rechazado)
--     cambia con el tiempo para el mismo registro, asi que conviene
--     actualizar en vez de solo "ignorar si ya existe".
-- ============================================================================
INSERT INTO datahouse.fact_control_cierre
    (id_registro_origen, sk_empresa, sk_periodo, sk_responsable,
     id_tiempo_envio, id_tiempo_aprobacion, estado,
     ventas, compras, total, dias_para_aprobacion, fue_rechazado_alguna_vez)
SELECT
    r.idregistro,
    de.sk_empresa,
    dpc.sk_periodo,
    dr.sk_responsable,
    CASE WHEN r.fecha_envio IS NOT NULL THEN CAST(DATE_FORMAT(r.fecha_envio, '%Y%m%d') AS UNSIGNED) END,
    CASE WHEN r.fecha_aprobacion IS NOT NULL THEN CAST(DATE_FORMAT(r.fecha_aprobacion, '%Y%m%d') AS UNSIGNED) END,
    r.estado,
    r.ventas, r.compras, r.total,
    CASE WHEN r.fecha_aprobacion IS NOT NULL AND r.fecha_envio IS NOT NULL
         THEN DATEDIFF(r.fecha_aprobacion, r.fecha_envio) END,
    EXISTS (
        SELECT 1 FROM dyjdb.control_aprobaciones a
        WHERE a.idregistro = r.idregistro AND a.accion = 'rechazado'
    )
FROM dyjdb.control_registros r
LEFT JOIN datahouse.dim_empresa de         ON de.id_empresa_origen = r.idempresa AND de.es_version_actual = TRUE
LEFT JOIN datahouse.dim_periodo_control dpc ON dpc.id_periodo_origen = r.idperiodo
LEFT JOIN datahouse.dim_responsable dr     ON dr.id_persona_origen = r.idresponsable
ON DUPLICATE KEY UPDATE
    estado                   = VALUES(estado),
    ventas                   = VALUES(ventas),
    compras                  = VALUES(compras),
    total                    = VALUES(total),
    id_tiempo_aprobacion     = VALUES(id_tiempo_aprobacion),
    dias_para_aprobacion     = VALUES(dias_para_aprobacion),
    fue_rechazado_alguna_vez = VALUES(fue_rechazado_alguna_vez);

-- ============================================================================
-- 14. FACT_ACTIVOS_FIJOS (faltaba por completo; snapshot mensual desde `activos`)
-- ============================================================================
INSERT INTO datahouse.fact_activos_fijos
    (sk_activo, sk_empresa, id_tiempo_snapshot, costo_total, costo_neto, depreciacion_acum, cantidad)
SELECT
    da.sk_activo,
    de.sk_empresa,
    CAST(DATE_FORMAT(CURRENT_DATE(), '%Y%m%d') AS UNSIGNED),
    s.costoTotal,
    s.costoNeto,
    (s.costoTotal - s.costoNeto),
    s.cantidad
FROM dyjdb.activos s
JOIN datahouse.dim_activo da       ON da.id_activo_origen = s.idactivos
LEFT JOIN datahouse.dim_empresa de ON de.id_empresa_origen = s.idempresa AND de.es_version_actual = TRUE
WHERE NOT EXISTS (
        SELECT 1 FROM datahouse.fact_activos_fijos f
        WHERE f.sk_activo = da.sk_activo
          AND f.id_tiempo_snapshot = CAST(DATE_FORMAT(CURRENT_DATE(), '%Y%m%d') AS UNSIGNED)
      );

-- ============================================================================
-- 15. Registrar checkpoint de la corrida (usado para el siguiente delta)
-- ============================================================================
INSERT INTO datahouse.etl_ultima_carga (tabla, fecha)
VALUES ('ventaestandar', NOW()), ('compraestandar', NOW()), ('kardex_registro', NOW())
ON DUPLICATE KEY UPDATE fecha = VALUES(fecha);
