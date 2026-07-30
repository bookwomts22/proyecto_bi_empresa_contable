INSERT INTO datahouse.fact_compras
(
 id_compra_origen,
 id_tiempo,
 sk_empresa,
 sk_tercero,
 sk_punto_venta,
 sk_cuenta,
 sk_tipo_doc,
 sk_responsable,
 numero_factura,
 importe_total,
 importe_neto,
 credito_fiscal,
 descuentos,
 origen_tabla
)

SELECT
 c.idcompra,
 CAST(DATE_FORMAT(c.fechaProv,'%Y%m%d') AS UNSIGNED),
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

LEFT JOIN dyjdb.puntoventa pv
ON pv.idPuntoVenta = c.idPuntoVenta

LEFT JOIN datahouse.dim_empresa de
ON de.id_empresa_origen = pv.idEmpresa
AND de.es_version_actual = TRUE

LEFT JOIN datahouse.dim_tercero dt
ON dt.nit = CAST(c.nitProv AS CHAR)

LEFT JOIN datahouse.dim_punto_venta dp
ON dp.id_punto_venta_origen = c.idPuntoVenta

LEFT JOIN datahouse.dim_cuenta_contable dc
ON dc.id_cuenta_origen = c.idcuenta

LEFT JOIN datahouse.dim_tipo_documento dtd
ON dtd.id_tipo_origen = c.tipo

LEFT JOIN datahouse.dim_responsable dr
ON dr.id_persona_origen = c.responsable;