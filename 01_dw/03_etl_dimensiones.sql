-- ==========================================
-- ETL DIMENSIONES DATA WAREHOUSE
-- ORIGEN: dyjdb
-- DESTINO: datahouse
-- ==========================================


-- ==========================================
-- 1. DIMENSION TIEMPO
-- ==========================================

SET SESSION max_recursive_iterations = 10000;

INSERT INTO datahouse.dim_tiempo
(
 id_tiempo,
 fecha,
 anio,
 mes,
 nombre_mes,
 trimestre,
 dia,
 dia_semana,
 es_fin_mes,
 gestion_fiscal
)
WITH RECURSIVE fechas AS
(
 SELECT DATE('2015-01-01') fecha

 UNION ALL

 SELECT DATE_ADD(fecha, INTERVAL 1 DAY)
 FROM fechas
 WHERE fecha < '2032-12-31'
)
SELECT
 CAST(DATE_FORMAT(fecha,'%Y%m%d') AS UNSIGNED),
 fecha,
 YEAR(fecha),
 MONTH(fecha),
 ELT(MONTH(fecha),
 'Enero','Febrero','Marzo','Abril',
 'Mayo','Junio','Julio','Agosto',
 'Septiembre','Octubre','Noviembre','Diciembre'),
 QUARTER(fecha),
 DAY(fecha),
 DAYNAME(fecha),
 fecha = LAST_DAY(fecha),
 YEAR(fecha)
FROM fechas
ON DUPLICATE KEY UPDATE fecha=VALUES(fecha);



-- ==========================================
-- 2. DIM_EMPRESA
-- ==========================================

INSERT INTO datahouse.dim_empresa
(
 id_empresa_origen,
 razon_social,
 nit,
 mes_cierre,
 actividad,
 comision_pct,
 estado,
 fecha_inicio_scd,
 es_version_actual
)
SELECT
 idempresa,
 razonSocial,
 nit,
 mesCierre,
 actividad,
 comision,
 CASE 
   WHEN estado=1 THEN 'ACTIVO'
   ELSE 'INACTIVO'
 END,
 CURRENT_DATE(),
 TRUE
FROM dyjdb.empresa
ON DUPLICATE KEY UPDATE
 razon_social=VALUES(razon_social),
 estado=VALUES(estado);



-- ==========================================
-- 3. DIM_TERCERO
-- ==========================================

INSERT INTO datahouse.dim_tercero
(
 nit,
 razon_social,
 tipo_tercero,
 estado
)
SELECT DISTINCT
 nit,
 razonsocial,
 'AMBOS',
 CASE 
   WHEN estado=1 THEN 'ACTIVO'
   ELSE 'INACTIVO'
 END
FROM dyjdb.nit
WHERE nit IS NOT NULL
ON DUPLICATE KEY UPDATE
 razon_social=VALUES(razon_social),
 estado=VALUES(estado);



-- ==========================================
-- 4. DIM_CUENTA_CONTABLE
-- ==========================================

INSERT INTO datahouse.dim_cuenta_contable
(
 id_cuenta_origen,
 codigo,
 nombre,
 nivel,
 tipo,
 id_cuenta_padre
)
SELECT
 idcuenta,
 cod,
 nombre,
 nivel,
 tipo,
 pertenece
FROM dyjdb.cuenta
ON DUPLICATE KEY UPDATE
 codigo=VALUES(codigo),
 nombre=VALUES(nombre);



-- ==========================================
-- 5. DIM_RESPONSABLE
-- ==========================================

INSERT INTO datahouse.dim_responsable
(
 id_persona_origen,
 nombre_completo,
 estado
)
SELECT
 idpersona,
 COALESCE(
 fullname,
 CONCAT(nombre,' ',paterno,' ',IFNULL(materno,''))
 ),
 CASE 
   WHEN estado=1 THEN 'ACTIVO'
   ELSE 'INACTIVO'
 END
FROM dyjdb.persona
ON DUPLICATE KEY UPDATE
 nombre_completo=VALUES(nombre_completo),
 estado=VALUES(estado);



-- ==========================================
-- 6. DIM_PUNTO_VENTA
-- ==========================================

INSERT INTO datahouse.dim_punto_venta
(
 id_punto_venta_origen,
 nombre,
 id_empresa_origen
)
SELECT
 idPuntoVenta,
 nombre,
 idEmpresa
FROM dyjdb.puntoventa
ON DUPLICATE KEY UPDATE
 nombre=VALUES(nombre);



-- ==========================================
-- 7. DIM_TIPO_DOCUMENTO
-- ==========================================

INSERT INTO datahouse.dim_tipo_documento
(
 id_tipo_origen,
 descripcion
)
SELECT
 idtipo,
 nombre
FROM dyjdb.tipofactura
ON DUPLICATE KEY UPDATE
 descripcion=VALUES(descripcion);



-- ==========================================
-- 8. DIM_PERIODO_CONTROL
-- ==========================================

INSERT INTO datahouse.dim_periodo_control
(
 id_periodo_origen,
 gestion,
 mes,
 nombre_mes,
 fecha_inicio,
 fecha_fin,
 estado_periodo
)
SELECT
 idperiodo,
 gestion,
 mes,
 nombre_mes,
 fecha_inicio,
 fecha_fin,
 estado
FROM dyjdb.control_periodos
ON DUPLICATE KEY UPDATE
 estado_periodo=VALUES(estado_periodo);



-- ==========================================
-- 9. DIM_ACTIVO
-- ==========================================

INSERT INTO datahouse.dim_activo
(
 id_activo_origen,
 clase,
 descripcion,
 codigo,
 bien_depreciable
)
SELECT
 idactivos,
 clase,
 descripcion,
 codigo,
 bienDepresiable
FROM dyjdb.activos
ON DUPLICATE KEY UPDATE
 descripcion=VALUES(descripcion);



SELECT 'DIMENSIONES CARGADAS CORRECTAMENTE' AS resultado;