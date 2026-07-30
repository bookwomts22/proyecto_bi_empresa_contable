INSERT INTO datahouse.fact_ventas
(
 id_venta_origen,
 id_tiempo,
 sk_empresa,
 sk_tercero,
 sk_punto_venta,
 sk_cuenta,
 sk_tipo_doc,
 sk_responsable,
 numero_factura,
 importe_total,
 subtotal,
 descuento,
 importe_debito,
 debito_fiscal,
 importe_ice,
 origen_tabla
)

SELECT
 v.idventa,
 CAST(DATE_FORMAT(v.fechaCliente,'%Y%m%d') AS UNSIGNED),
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

LEFT JOIN dyjdb.puntoventa pv
ON pv.idPuntoVenta = v.idpuntoVenta

LEFT JOIN datahouse.dim_empresa de
ON de.id_empresa_origen = pv.idEmpresa
AND de.es_version_actual = TRUE

LEFT JOIN datahouse.dim_tercero dt
ON dt.nit = v.nitCliente

LEFT JOIN datahouse.dim_punto_venta dp
ON dp.id_punto_venta_origen = v.idpuntoVenta

LEFT JOIN datahouse.dim_cuenta_contable dc
ON dc.id_cuenta_origen = v.idcuenta

LEFT JOIN datahouse.dim_tipo_documento dtd
ON dtd.id_tipo_origen = v.tipoestado

LEFT JOIN datahouse.dim_responsable dr
ON dr.id_persona_origen = v.idresponsable;