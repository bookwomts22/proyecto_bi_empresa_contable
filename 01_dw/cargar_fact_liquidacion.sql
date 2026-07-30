INSERT INTO datahouse.fact_liquidacion_impuestos
(
 id_kardex_origen,
 id_tiempo,
 sk_empresa,
 gestion,
 mes,
 total_ventas,
 total_compras,
 iva,
 it,
 saldo_iva,
 saldo_it,
 saldo_iue,
 comision,
 saldo_mes_anterior
)

SELECT
 k.idkardex,

 CAST(
 DATE_FORMAT(
   LAST_DAY(
     STR_TO_DATE(CONCAT(k.gestion,'-',k.mes,'-01'),'%Y-%m-%d')
   ),
 '%Y%m%d'
 ) AS UNSIGNED),

 de.sk_empresa,

 k.gestion,
 k.mes,
 k.ventas,
 k.compras,
 k.ivas,
 k.it,
 NULL,
 k.saldo_it,
 NULL,
 k.comision,
 k.saldo_mes_anterior

FROM dyjdb.kardex_registro k

LEFT JOIN datahouse.dim_empresa de
ON de.id_empresa_origen = k.idempresa
AND de.es_version_actual = TRUE;