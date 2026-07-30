USE datahouse;

-- =====================================================
-- ELIMINAR PROCEDIMIENTOS SI EXISTEN
-- =====================================================

DROP PROCEDURE IF EXISTS sp_dw_listar_estado;
DROP PROCEDURE IF EXISTS sp_dw_resumen_ventas;
DROP PROCEDURE IF EXISTS sp_dw_resumen_compras;
DROP PROCEDURE IF EXISTS sp_dw_top_empresas;
DROP PROCEDURE IF EXISTS sp_dw_top_clientes;
DROP PROCEDURE IF EXISTS sp_dw_liquidacion;
DROP PROCEDURE IF EXISTS sp_dw_dashboard;
DROP PROCEDURE IF EXISTS sp_dw_resumen_general;

DELIMITER $$

-- =====================================================
-- ESTADO GENERAL DEL DATA WAREHOUSE
-- =====================================================

CREATE PROCEDURE sp_dw_listar_estado()
BEGIN

SELECT 'fact_ventas' tabla, COUNT(*) registros FROM fact_ventas
UNION ALL
SELECT 'fact_compras', COUNT(*) FROM fact_compras
UNION ALL
SELECT 'fact_liquidacion_impuestos', COUNT(*) FROM fact_liquidacion_impuestos
UNION ALL
SELECT 'dim_empresa', COUNT(*) FROM dim_empresa
UNION ALL
SELECT 'dim_tercero', COUNT(*) FROM dim_tercero
UNION ALL
SELECT 'dim_responsable', COUNT(*) FROM dim_responsable
UNION ALL
SELECT 'dim_tiempo', COUNT(*) FROM dim_tiempo;

END$$

-- =====================================================
-- RESUMEN DE VENTAS
-- =====================================================

CREATE PROCEDURE sp_dw_resumen_ventas()
BEGIN

SELECT
e.razon_social empresa,
COUNT(*) facturas,
SUM(f.importe_total) ventas,
SUM(f.debito_fiscal) debito_fiscal
FROM fact_ventas f
INNER JOIN dim_empresa e
ON e.sk_empresa=f.sk_empresa
GROUP BY e.razon_social
ORDER BY ventas DESC
LIMIT 20;

END$$

-- =====================================================
-- RESUMEN DE COMPRAS
-- =====================================================

CREATE PROCEDURE sp_dw_resumen_compras()
BEGIN

SELECT
e.razon_social empresa,
COUNT(*) compras,
SUM(f.importe_total) total_compras,
SUM(f.credito_fiscal) credito_fiscal
FROM fact_compras f
INNER JOIN dim_empresa e
ON e.sk_empresa=f.sk_empresa
GROUP BY e.razon_social
ORDER BY total_compras DESC
LIMIT 20;

END$$

-- =====================================================
-- TOP EMPRESAS
-- =====================================================

CREATE PROCEDURE sp_dw_top_empresas()
BEGIN

SELECT
e.razon_social,
SUM(f.importe_total) ventas,
COUNT(*) cantidad_facturas
FROM fact_ventas f
INNER JOIN dim_empresa e
ON e.sk_empresa=f.sk_empresa
GROUP BY e.razon_social
ORDER BY ventas DESC
LIMIT 10;

END$$

-- =====================================================
-- TOP CLIENTES
-- =====================================================

CREATE PROCEDURE sp_dw_top_clientes()
BEGIN

SELECT
t.razon_social cliente,
SUM(f.importe_total) total_facturado,
COUNT(*) facturas
FROM fact_ventas f
INNER JOIN dim_tercero t
ON t.sk_tercero=f.sk_tercero
GROUP BY t.razon_social
ORDER BY total_facturado DESC
LIMIT 20;

END$$

-- =====================================================
-- LIQUIDACIÓN DE IMPUESTOS
-- =====================================================

CREATE PROCEDURE sp_dw_liquidacion()
BEGIN

SELECT
e.razon_social,
gestion,
mes,
total_ventas,
total_compras,
iva,
it,
saldo_iva,
saldo_it,
saldo_iue,
comision
FROM fact_liquidacion_impuestos l
INNER JOIN dim_empresa e
ON e.sk_empresa=l.sk_empresa
ORDER BY gestion DESC,mes DESC;

END$$

-- =====================================================
-- DASHBOARD EJECUTIVO
-- =====================================================

CREATE PROCEDURE sp_dw_dashboard()
BEGIN

SELECT
COUNT(*) empresas,
(SELECT COUNT(*) FROM fact_ventas) ventas,
(SELECT COUNT(*) FROM fact_compras) compras,
(SELECT SUM(importe_total) FROM fact_ventas) monto_ventas,
(SELECT SUM(importe_total) FROM fact_compras) monto_compras;

END$$

-- =====================================================
-- RESUMEN GENERAL
-- =====================================================

CREATE PROCEDURE sp_dw_resumen_general()
BEGIN

SELECT 'EMPRESAS' indicador,COUNT(*) valor FROM dim_empresa
UNION ALL
SELECT 'CLIENTES',COUNT(*) FROM dim_tercero
UNION ALL
SELECT 'RESPONSABLES',COUNT(*) FROM dim_responsable
UNION ALL
SELECT 'VENTAS',COUNT(*) FROM fact_ventas
UNION ALL
SELECT 'COMPRAS',COUNT(*) FROM fact_compras
UNION ALL
SELECT 'LIQUIDACIONES',COUNT(*) FROM fact_liquidacion_impuestos;

END$$

DELIMITER ;

CALL sp_dw_listar_estado();

CALL sp_dw_dashboard();

CALL sp_dw_resumen_general();

CALL sp_dw_resumen_ventas();

CALL sp_dw_resumen_compras();

CALL sp_dw_top_empresas();

CALL sp_dw_top_clientes();

CALL sp_dw_liquidacion();
`datahouse`