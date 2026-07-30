USE datahouse;

SET FOREIGN_KEY_CHECKS = 0;

-- ============================================
-- ELIMINAR VISTAS
-- ============================================

DROP VIEW IF EXISTS vw_ss_resumen_ejecutivo;
DROP VIEW IF EXISTS vw_ss_ventas_mensuales;
DROP VIEW IF EXISTS vw_ss_compras_mensuales;
DROP VIEW IF EXISTS vw_ss_liquidacion_fiscal;
DROP VIEW IF EXISTS vw_ss_top_clientes;
DROP VIEW IF EXISTS vw_ss_top_empresas;
DROP VIEW IF EXISTS vw_ss_ranking_empresas;
DROP VIEW IF EXISTS vw_ss_empresa_movimiento;
DROP VIEW IF EXISTS vw_ss_ventas_vs_compras;
DROP VIEW IF EXISTS vw_ss_empresas_estado;

-- ============================================
-- LIMPIAR TABLAS DE HECHOS
-- ============================================

TRUNCATE TABLE fact_ventas;
TRUNCATE TABLE fact_compras;
TRUNCATE TABLE fact_liquidacion_impuestos;
TRUNCATE TABLE fact_control_cierre;
TRUNCATE TABLE fact_activos_fijos;

-- ============================================
-- LIMPIAR DIMENSIONES
-- ============================================

TRUNCATE TABLE dim_empresa;
TRUNCATE TABLE dim_tiempo;
TRUNCATE TABLE dim_tercero;
TRUNCATE TABLE dim_responsable;
TRUNCATE TABLE dim_punto_venta;
TRUNCATE TABLE dim_tipo_doc;
TRUNCATE TABLE dim_cuenta;
TRUNCATE TABLE dim_periodo_control;
TRUNCATE TABLE dim_activo;

SET FOREIGN_KEY_CHECKS = 1;

SELECT 'Data Warehouse limpiado correctamente.' AS Mensaje;