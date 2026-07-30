-- ============================================================================
-- 01_ddl_datawarehouse.sql
-- DATA WAREHOUSE - FIRMA CONTABLE (origen: dyjdb)
-- Modelo dimensional en Esquema Estrella (Kimball - Bus Matrix)
-- Motor: MariaDB / MySQL
-- Base de datos destino: datahouse
-- ============================================================================
-- Procesos de negocio modelados (cada uno = 1 tabla de hechos):
--   1) Ventas (venta / ventaestandar)               -> fact_ventas
--   2) Compras (compra / compraestandar)             -> fact_compras
--   3) Liquidacion de impuestos mensual (kardex)      -> fact_liquidacion_impuestos
--   4) Cierre y control de entregables (control_*)    -> fact_control_cierre
--   5) Activos fijos (activos / af_*)                 -> fact_activos_fijos
--
-- Nota: MariaDB/MySQL no soporta "schemas" dentro de una base como Postgres
-- (en MySQL, "schema" y "database" son sinonimos). Por eso las tablas se
-- crean directamente en la base "datahouse", usando el prefijo dim_/fact_
-- para distinguir dimensiones de hechos.
-- ============================================================================

CREATE DATABASE IF NOT EXISTS datahouse
  DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;

USE datahouse;

-- ============================================================================
-- DIMENSIONES CONFORMADAS (compartidas entre varios hechos - Bus Matrix)
-- ============================================================================

CREATE TABLE dim_tiempo (
    id_tiempo        INT PRIMARY KEY,
    fecha            DATE NOT NULL,
    anio             SMALLINT NOT NULL,
    mes              SMALLINT NOT NULL,
    nombre_mes       VARCHAR(20) NOT NULL,
    trimestre        SMALLINT NOT NULL,
    dia              SMALLINT NOT NULL,
    dia_semana       VARCHAR(15) NOT NULL,
    es_fin_mes       BOOLEAN NOT NULL,
    gestion_fiscal   SMALLINT NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE dim_empresa (
    sk_empresa        BIGINT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    id_empresa_origen INT NOT NULL,
    razon_social      VARCHAR(200) NOT NULL,
    nit               BIGINT NOT NULL,
    mes_cierre        VARCHAR(45),
    actividad         VARCHAR(500),
    comision_pct      DECIMAL(18,3),
    estado            VARCHAR(20),
    fecha_inicio_scd  DATE NOT NULL,
    fecha_fin_scd     DATE,
    es_version_actual BOOLEAN NOT NULL DEFAULT TRUE,
    KEY ix_dim_empresa_origen (id_empresa_origen)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE dim_tercero (
    sk_tercero        BIGINT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    nit               VARCHAR(20) NOT NULL,
    razon_social      VARCHAR(255),
    tipo_tercero      VARCHAR(10),
    estado            VARCHAR(20),
    UNIQUE KEY ux_dim_tercero_nit (nit)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE dim_cuenta_contable (
    sk_cuenta         BIGINT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    id_cuenta_origen  INT NOT NULL,
    codigo            VARCHAR(30),
    nombre            VARCHAR(60),
    nivel             INT,
    tipo              VARCHAR(2),
    id_cuenta_padre   INT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE dim_responsable (
    sk_responsable    BIGINT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    id_persona_origen INT NOT NULL,
    nombre_completo   VARCHAR(200),
    cargo             VARCHAR(50),
    estado            VARCHAR(20)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE dim_punto_venta (
    sk_punto_venta        BIGINT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    id_punto_venta_origen INT NOT NULL,
    nombre                VARCHAR(150),
    id_empresa_origen     INT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE dim_tipo_documento (
    sk_tipo_doc       BIGINT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    id_tipo_origen    INT NOT NULL,
    descripcion       VARCHAR(100)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE dim_periodo_control (
    sk_periodo        BIGINT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    id_periodo_origen INT NOT NULL,
    gestion           INT,
    mes               INT,
    nombre_mes        VARCHAR(20),
    fecha_inicio      DATE,
    fecha_fin         DATE,
    estado_periodo    VARCHAR(20)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE dim_activo (
    sk_activo         BIGINT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    id_activo_origen  INT NOT NULL,
    clase             VARCHAR(45),
    descripcion       VARCHAR(45),
    codigo            VARCHAR(45),
    bien_depreciable  VARCHAR(10)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================================================
-- HECHOS
-- ============================================================================

-- 1) FACT VENTAS (grano: 1 fila por factura de venta)
CREATE TABLE fact_ventas (
    sk_venta          BIGINT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    id_venta_origen   BIGINT NOT NULL,
    id_tiempo         INT,
    sk_empresa        BIGINT,
    sk_tercero        BIGINT,
    sk_punto_venta    BIGINT,
    sk_cuenta         BIGINT,
    sk_tipo_doc       BIGINT,
    sk_responsable    BIGINT,
    numero_factura    BIGINT,
    importe_total     DECIMAL(18,5),
    subtotal          DECIMAL(18,5),
    descuento         DECIMAL(18,5),
    importe_debito    DECIMAL(18,5),
    debito_fiscal     DECIMAL(18,5),
    importe_ice       DECIMAL(18,5),
    origen_tabla      VARCHAR(20),
    KEY ix_fact_ventas_tiempo (id_tiempo),
    KEY ix_fact_ventas_empresa (sk_empresa),
    KEY ix_fact_ventas_tercero (sk_tercero),
    KEY ix_fact_ventas_puntoventa (sk_punto_venta),
    KEY ix_fact_ventas_cuenta (sk_cuenta),
    KEY ix_fact_ventas_tipodoc (sk_tipo_doc),
    KEY ix_fact_ventas_responsable (sk_responsable),
    CONSTRAINT fk_fv_tiempo      FOREIGN KEY (id_tiempo)      REFERENCES dim_tiempo(id_tiempo),
    CONSTRAINT fk_fv_empresa     FOREIGN KEY (sk_empresa)     REFERENCES dim_empresa(sk_empresa),
    CONSTRAINT fk_fv_tercero     FOREIGN KEY (sk_tercero)     REFERENCES dim_tercero(sk_tercero),
    CONSTRAINT fk_fv_puntoventa  FOREIGN KEY (sk_punto_venta) REFERENCES dim_punto_venta(sk_punto_venta),
    CONSTRAINT fk_fv_cuenta      FOREIGN KEY (sk_cuenta)      REFERENCES dim_cuenta_contable(sk_cuenta),
    CONSTRAINT fk_fv_tipodoc     FOREIGN KEY (sk_tipo_doc)    REFERENCES dim_tipo_documento(sk_tipo_doc),
    CONSTRAINT fk_fv_responsable FOREIGN KEY (sk_responsable) REFERENCES dim_responsable(sk_responsable)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 2) FACT COMPRAS (grano: 1 fila por factura de compra)
CREATE TABLE fact_compras (
    sk_compra         BIGINT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    id_compra_origen  INT NOT NULL,
    id_tiempo         INT,
    sk_empresa        BIGINT,
    sk_tercero        BIGINT,
    sk_punto_venta    BIGINT,
    sk_cuenta         BIGINT,
    sk_tipo_doc       BIGINT,
    sk_responsable    BIGINT,
    numero_factura    BIGINT,
    importe_total     DECIMAL(18,5),
    importe_neto      DECIMAL(18,5),
    credito_fiscal    DECIMAL(18,5),
    descuentos        DECIMAL(18,5),
    origen_tabla      VARCHAR(20),
    KEY ix_fact_compras_tiempo (id_tiempo),
    KEY ix_fact_compras_empresa (sk_empresa),
    KEY ix_fact_compras_tercero (sk_tercero),
    CONSTRAINT fk_fc_tiempo      FOREIGN KEY (id_tiempo)      REFERENCES dim_tiempo(id_tiempo),
    CONSTRAINT fk_fc_empresa     FOREIGN KEY (sk_empresa)     REFERENCES dim_empresa(sk_empresa),
    CONSTRAINT fk_fc_tercero     FOREIGN KEY (sk_tercero)     REFERENCES dim_tercero(sk_tercero),
    CONSTRAINT fk_fc_puntoventa  FOREIGN KEY (sk_punto_venta) REFERENCES dim_punto_venta(sk_punto_venta),
    CONSTRAINT fk_fc_cuenta      FOREIGN KEY (sk_cuenta)      REFERENCES dim_cuenta_contable(sk_cuenta),
    CONSTRAINT fk_fc_tipodoc     FOREIGN KEY (sk_tipo_doc)    REFERENCES dim_tipo_documento(sk_tipo_doc),
    CONSTRAINT fk_fc_responsable FOREIGN KEY (sk_responsable) REFERENCES dim_responsable(sk_responsable)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 3) FACT LIQUIDACION DE IMPUESTOS (grano: 1 fila por empresa-mes, desde kardex)
CREATE TABLE fact_liquidacion_impuestos (
    sk_liquidacion       BIGINT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    id_kardex_origen     INT NOT NULL,
    id_tiempo            INT,
    sk_empresa           BIGINT,
    gestion              INT,
    mes                  INT,
    total_ventas         DECIMAL(18,5),
    total_compras        DECIMAL(18,5),
    iva                  DECIMAL(18,5),
    it                   DECIMAL(18,5),
    saldo_iva            DECIMAL(18,5),
    saldo_it             DECIMAL(18,5),
    saldo_iue            DECIMAL(18,5),
    comision             DECIMAL(18,5),
    saldo_mes_anterior   DECIMAL(18,5),
    KEY ix_fact_liq_tiempo (id_tiempo),
    KEY ix_fact_liq_empresa (sk_empresa),
    CONSTRAINT fk_fli_tiempo  FOREIGN KEY (id_tiempo)  REFERENCES dim_tiempo(id_tiempo),
    CONSTRAINT fk_fli_empresa FOREIGN KEY (sk_empresa) REFERENCES dim_empresa(sk_empresa)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 4) FACT CONTROL DE CIERRE (grano: 1 fila por registro de control mensual)
CREATE TABLE fact_control_cierre (
    sk_control               BIGINT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    id_registro_origen       BIGINT NOT NULL,
    sk_empresa               BIGINT,
    sk_periodo               BIGINT,
    sk_responsable           BIGINT,
    id_tiempo_envio          INT,
    id_tiempo_aprobacion     INT,
    estado                   VARCHAR(20),
    ventas                   DECIMAL(18,5),
    compras                  DECIMAL(18,5),
    total                    DECIMAL(18,5),
    dias_para_aprobacion     INT,
    fue_rechazado_alguna_vez BOOLEAN,
    KEY ix_fact_ctrl_empresa (sk_empresa),
    KEY ix_fact_ctrl_periodo (sk_periodo),
    CONSTRAINT fk_fcc_empresa     FOREIGN KEY (sk_empresa)     REFERENCES dim_empresa(sk_empresa),
    CONSTRAINT fk_fcc_periodo     FOREIGN KEY (sk_periodo)     REFERENCES dim_periodo_control(sk_periodo),
    CONSTRAINT fk_fcc_responsable FOREIGN KEY (sk_responsable) REFERENCES dim_responsable(sk_responsable),
    CONSTRAINT fk_fcc_tiempoenvio FOREIGN KEY (id_tiempo_envio) REFERENCES dim_tiempo(id_tiempo),
    CONSTRAINT fk_fcc_tiempoaprob FOREIGN KEY (id_tiempo_aprobacion) REFERENCES dim_tiempo(id_tiempo)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 5) FACT ACTIVOS FIJOS (grano: 1 fila por activo por mes, snapshot periodico)
CREATE TABLE fact_activos_fijos (
    sk_activo_fijo     BIGINT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    sk_activo          BIGINT,
    sk_empresa         BIGINT,
    id_tiempo_snapshot INT,
    costo_total        DECIMAL(18,3),
    costo_neto         DECIMAL(18,3),
    depreciacion_acum  DECIMAL(18,3),
    cantidad           INT,
    KEY ix_fact_activos_empresa (sk_empresa),
    CONSTRAINT fk_faf_activo  FOREIGN KEY (sk_activo)  REFERENCES dim_activo(sk_activo),
    CONSTRAINT fk_faf_empresa FOREIGN KEY (sk_empresa) REFERENCES dim_empresa(sk_empresa),
    CONSTRAINT fk_faf_tiempo  FOREIGN KEY (id_tiempo_snapshot) REFERENCES dim_tiempo(id_tiempo)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
