USE datahouse;


-- ==========================================================
-- 1. VENTAS MENSUALES POR EMPRESA
-- ==========================================================

DROP VIEW IF EXISTS vw_ss_ventas_mensuales;

CREATE VIEW vw_ss_ventas_mensuales AS
SELECT
    t.anio,
    t.mes,
    t.nombre_mes,
    e.razon_social AS empresa,
    SUM(f.importe_total) AS venta_total,
    SUM(f.debito_fiscal) AS debito_fiscal_total,
    COUNT(*) AS num_facturas
FROM fact_ventas f
INNER JOIN dim_tiempo t
    ON t.id_tiempo = f.id_tiempo
INNER JOIN dim_empresa e
    ON e.sk_empresa = f.sk_empresa
GROUP BY
    t.anio,
    t.mes,
    t.nombre_mes,
    e.razon_social;



-- ==========================================================
-- 2. COMPRAS MENSUALES POR EMPRESA
-- ==========================================================

DROP VIEW IF EXISTS vw_ss_compras_mensuales;

CREATE VIEW vw_ss_compras_mensuales AS
SELECT
    t.anio,
    t.mes,
    t.nombre_mes,
    e.razon_social AS empresa,
    SUM(f.importe_total) AS compra_total,
    SUM(f.credito_fiscal) AS credito_fiscal_total,
    COUNT(*) AS num_compras
FROM fact_compras f
INNER JOIN dim_tiempo t
    ON t.id_tiempo = f.id_tiempo
INNER JOIN dim_empresa e
    ON e.sk_empresa = f.sk_empresa
GROUP BY
    t.anio,
    t.mes,
    t.nombre_mes,
    e.razon_social;



-- ==========================================================
-- 3. LIQUIDACION FISCAL
-- ==========================================================

DROP VIEW IF EXISTS vw_ss_liquidacion_fiscal;

CREATE VIEW vw_ss_liquidacion_fiscal AS
SELECT
    e.razon_social AS empresa,
    l.gestion,
    l.mes,
    l.total_ventas,
    l.total_compras,
    l.iva,
    l.it,
    l.saldo_it,
    l.saldo_iue,
    l.comision,
    (l.total_ventas - l.total_compras) AS margen_bruto
FROM fact_liquidacion_impuestos l
LEFT JOIN dim_empresa e
    ON e.sk_empresa = l.sk_empresa;



-- ==========================================================
-- 4. TOP CLIENTES
-- ==========================================================

DROP VIEW IF EXISTS vw_ss_top_clientes;

CREATE VIEW vw_ss_top_clientes AS
SELECT
    tercero.razon_social AS cliente,
    SUM(v.importe_total) AS total_facturado,
    COUNT(*) AS cantidad_facturas
FROM fact_ventas v
LEFT JOIN dim_tercero tercero
    ON tercero.sk_tercero = v.sk_tercero
GROUP BY
    tercero.razon_social;



-- ==========================================================
-- 5. RESUMEN GENERAL PARA DASHBOARD EJECUTIVO
-- ==========================================================

DROP VIEW IF EXISTS vw_ss_resumen_ejecutivo;

CREATE VIEW vw_ss_resumen_ejecutivo AS
SELECT
    'VENTAS' AS tipo,
    COUNT(*) AS cantidad_registros,
    SUM(importe_total) AS monto_total
FROM fact_ventas

UNION ALL

SELECT
    'COMPRAS' AS tipo,
    COUNT(*) AS cantidad_registros,
    SUM(importe_total) AS monto_total
FROM fact_compras;



-- ==========================================================
-- 6. EMPRESAS CON MAYOR MOVIMIENTO
-- ==========================================================

DROP VIEW IF EXISTS vw_ss_empresa_movimiento;

CREATE VIEW vw_ss_empresa_movimiento AS
SELECT
    e.razon_social AS empresa,
    COUNT(f.sk_venta) AS cantidad_facturas,
    SUM(f.importe_total) AS total_facturado
FROM fact_ventas f
INNER JOIN dim_empresa e
    ON e.sk_empresa=f.sk_empresa
GROUP BY
    e.razon_social;

    USE datahouse;

-- ==========================================================
-- 1. VENTAS MENSUALES POR EMPRESA (500 registros)
-- ==========================================================

DROP VIEW IF EXISTS vw_ss_ventas_mensuales;

CREATE VIEW vw_ss_ventas_mensuales AS
SELECT
    t.anio,
    t.mes,
    t.nombre_mes,
    e.razon_social AS empresa,
    SUM(f.importe_total) AS venta_total,
    SUM(f.debito_fiscal) AS debito_fiscal_total,
    COUNT(*) AS num_facturas
FROM (
    SELECT * FROM fact_ventas
    ORDER BY sk_venta
    LIMIT 1000
) f
INNER JOIN dim_tiempo t
    ON t.id_tiempo = f.id_tiempo
INNER JOIN dim_empresa e
    ON e.sk_empresa = f.sk_empresa
GROUP BY
    t.anio, t.mes, t.nombre_mes, e.razon_social;


-- ==========================================================
-- 2. COMPRAS MENSUALES POR EMPRESA (500 registros)
-- ==========================================================

DROP VIEW IF EXISTS vw_ss_compras_mensuales;

CREATE VIEW vw_ss_compras_mensuales AS
SELECT
    t.anio,
    t.mes,
    t.nombre_mes,
    e.razon_social AS empresa,
    SUM(f.importe_total) AS compra_total,
    SUM(f.credito_fiscal) AS credito_fiscal_total,
    COUNT(*) AS num_compras
FROM (
    SELECT * FROM fact_compras
    ORDER BY sk_compra
    LIMIT 1000
) f
INNER JOIN dim_tiempo t
    ON t.id_tiempo = f.id_tiempo
INNER JOIN dim_empresa e
    ON e.sk_empresa = f.sk_empresa
GROUP BY
    t.anio, t.mes, t.nombre_mes, e.razon_social;


-- ==========================================================
-- 3. LIQUIDACIÓN FISCAL
-- ==========================================================

DROP VIEW IF EXISTS vw_ss_liquidacion_fiscal;

CREATE VIEW vw_ss_liquidacion_fiscal AS
SELECT
    e.razon_social AS empresa,
    l.gestion,
    l.mes,
    l.total_ventas,
    l.total_compras,
    l.iva,
    l.it,
    l.saldo_it,
    l.saldo_iue,
    l.comision,
    (l.total_ventas - l.total_compras) AS margen_bruto
FROM fact_liquidacion_impuestos l
LEFT JOIN dim_empresa e
    ON e.sk_empresa = l.sk_empresa;


-- ==========================================================
-- 4. TOP CLIENTES (500 registros)
-- ==========================================================

DROP VIEW IF EXISTS vw_ss_top_clientes;

CREATE VIEW vw_ss_top_clientes AS
SELECT
    tercero.razon_social AS cliente,
    SUM(v.importe_total) AS total_facturado,
    COUNT(*) AS cantidad_facturas
FROM (
    SELECT * FROM fact_ventas
    ORDER BY sk_venta
    LIMIT 1000
) v
LEFT JOIN dim_tercero tercero
    ON tercero.sk_tercero = v.sk_tercero
GROUP BY
    tercero.razon_social
ORDER BY
    total_facturado DESC;


-- ==========================================================
-- 5. RESUMEN EJECUTIVO (500 registros)
-- ==========================================================

DROP VIEW IF EXISTS vw_ss_resumen_ejecutivo;

CREATE VIEW vw_ss_resumen_ejecutivo AS
SELECT
    'VENTAS' AS tipo,
    COUNT(*) AS cantidad_registros,
    SUM(importe_total) AS monto_total
FROM (
    SELECT * FROM fact_ventas
    ORDER BY sk_venta
    LIMIT 1000
) v

UNION ALL

SELECT
    'COMPRAS' AS tipo,
    COUNT(*) AS cantidad_registros,
    SUM(importe_total) AS monto_total
FROM (
    SELECT * FROM fact_compras
    ORDER BY sk_compra
    LIMIT 1000
) c;


-- ==========================================================
-- 6. EMPRESAS CON MAYOR MOVIMIENTO (500 registros)
-- ==========================================================

DROP VIEW IF EXISTS vw_ss_empresa_movimiento;

CREATE VIEW vw_ss_empresa_movimiento AS
SELECT
    e.razon_social AS empresa,
    COUNT(f.sk_venta) AS cantidad_facturas,
    SUM(f.importe_total) AS total_facturado
FROM (
    SELECT * FROM fact_ventas
    ORDER BY sk_venta
    LIMIT 1000
) f
INNER JOIN dim_empresa e
    ON e.sk_empresa = f.sk_empresa
GROUP BY
    e.razon_social
ORDER BY
    total_facturado DESC;
    
    USE datahouse;

SHOW TABLES;

DESCRIBE fact_ventas;
DESCRIBE fact_compras;
DESCRIBE fact_liquidacion_impuestos;
DESCRIBE dim_empresa;
DESCRIBE dim_tercero;
DESCRIBE dim_responsable;
DESCRIBE dim_punto_venta;
DESCRIBE dim_tipo_documento;
   USE datahouse;

-- ==========================================================
-- DATASETS PARA APACHE SUPERSET
-- PARTE 1 - DASHBOARD EJECUTIVO
-- ==========================================================

-- ==========================================================
-- 1. RESUMEN EJECUTIVO
-- ==========================================================

DROP VIEW IF EXISTS vw_ss_resumen_ejecutivo;

CREATE VIEW vw_ss_resumen_ejecutivo AS

SELECT
'VENTAS' AS indicador,
COUNT(*) AS cantidad,
SUM(importe_total) AS monto
FROM fact_ventas

UNION ALL

SELECT
'COMPRAS',
COUNT(*),
SUM(importe_total)
FROM fact_compras

UNION ALL

SELECT
'EMPRESAS',
COUNT(*),
NULL
FROM dim_empresa

UNION ALL

SELECT
'CLIENTES',
COUNT(*),
NULL
FROM dim_tercero;





-- ==========================================================
-- 2. VENTAS MENSUALES
-- ==========================================================

DROP VIEW IF EXISTS vw_ss_ventas_mensuales;

CREATE VIEW vw_ss_ventas_mensuales AS

SELECT

t.anio,
t.mes,
t.nombre_mes,

e.razon_social empresa,

SUM(f.importe_total) ventas,

SUM(f.debito_fiscal) debito,

COUNT(*) facturas

FROM fact_ventas f

INNER JOIN dim_tiempo t
ON t.id_tiempo=f.id_tiempo

INNER JOIN dim_empresa e
ON e.sk_empresa=f.sk_empresa

GROUP BY

t.anio,
t.mes,
t.nombre_mes,
e.razon_social;





-- ==========================================================
-- 3. COMPRAS MENSUALES
-- ==========================================================

DROP VIEW IF EXISTS vw_ss_compras_mensuales;

CREATE VIEW vw_ss_compras_mensuales AS

SELECT

t.anio,
t.mes,
t.nombre_mes,

e.razon_social empresa,

SUM(f.importe_total) compras,

SUM(f.credito_fiscal) credito,

COUNT(*) facturas

FROM fact_compras f

INNER JOIN dim_tiempo t
ON t.id_tiempo=f.id_tiempo

INNER JOIN dim_empresa e
ON e.sk_empresa=f.sk_empresa

GROUP BY

t.anio,
t.mes,
t.nombre_mes,
e.razon_social;





-- ==========================================================
-- 4. VENTAS VS COMPRAS
-- ==========================================================

DROP VIEW IF EXISTS vw_ss_ventas_vs_compras;

CREATE VIEW vw_ss_ventas_vs_compras AS

SELECT

e.razon_social empresa,

SUM(v.importe_total) total_ventas,

(

SELECT
SUM(c.importe_total)

FROM fact_compras c

WHERE c.sk_empresa=v.sk_empresa

) total_compras

FROM fact_ventas v

INNER JOIN dim_empresa e

ON e.sk_empresa=v.sk_empresa

GROUP BY

e.razon_social,
v.sk_empresa;






-- ==========================================================
-- 5. RANKING DE EMPRESAS
-- ==========================================================

DROP VIEW IF EXISTS vw_ss_ranking_empresas;

CREATE VIEW vw_ss_ranking_empresas AS

SELECT

e.razon_social empresa,

COUNT(*) cantidad_facturas,

SUM(f.importe_total) total_facturado,

AVG(f.importe_total) promedio

FROM fact_ventas f

INNER JOIN dim_empresa e

ON e.sk_empresa=f.sk_empresa

GROUP BY

e.razon_social

ORDER BY

total_facturado DESC;







-- ==========================================================
-- 6. TOP EMPRESAS
-- ==========================================================

DROP VIEW IF EXISTS vw_ss_top_empresas;

CREATE VIEW vw_ss_top_empresas AS

SELECT

e.razon_social empresa,

SUM(f.importe_total) ventas,

SUM(f.debito_fiscal) debito,

COUNT(*) facturas

FROM fact_ventas f

INNER JOIN dim_empresa e

ON e.sk_empresa=f.sk_empresa

GROUP BY

e.razon_social

ORDER BY

ventas DESC

LIMIT 10;
