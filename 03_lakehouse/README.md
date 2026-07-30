# Lakehouse — Firma Contable

## Arquitectura Medallion (Bronce → Plata → Oro)

```
+------------------+       +------------------+       +------------------+
|   DATAHOUSE      |       |                  |       |                  |
|   (MySQL)        | ----> |   LAKEHOUSE       | ----> |   GOLD           |
|                  |       |                  |       |   (Parquet)      |
| dim_*            |       | Bronze  Silver   |       | dim_* / fact_*   |
| fact_*           |       | (Parquet crudo)  |       | + vw_ss_* vistas |
| vw_ss_*          |       |                  |       |                  |
+------------------+       +------------------+       +------------------+
                                  |                          |
                                  v                          v
                           Apache Superset (BI / dashboards)
```

## Origen de datos

**Datahouse** es una base MySQL local (`root@localhost:3306/datahouse`) que contiene:
- **9 dimensiones**: `dim_activo`, `dim_cuenta_contable`, `dim_empresa`, `dim_periodo_control`, `dim_punto_venta`, `dim_responsable`, `dim_tercero`, `dim_tiempo`, `dim_tipo_documento`
- **5 tablas de hechos**: `fact_activos_fijos`, `fact_compras`, `fact_control_cierre`, `fact_liquidacion_impuestos`, `fact_ventas`
- **7 vistas ejecutivas**: `vw_ss_compras_mensuales`, `vw_ss_empresa_movimiento`, `vw_ss_empresas_estado`, `vw_ss_liquidacion_fiscal`, `vw_ss_resumen_ejecutivo`, `vw_ss_top_clientes`, `vw_ss_ventas_mensuales`
- **1 tabla de control**: `etl_ultima_carga`

## Stack

| Capa | Formato | Directorio |
|---|---|---|
| **Bronze** (crudo) | Parquet append-only | `./lakehouse/bronze/` |
| **Silver** (curado) | Parquet deduplicado | `./lakehouse/silver/` |
| **Gold** (negocio) | Parquet + vistas DuckDB | `./lakehouse/gold/` |

Motor de ejecucion: **DuckDB** (Python local, sin cluster).

## Pipelines

```bash
# Ejecutar todo el pipeline completo
python orquestador.py --modo full

# Solo bronze (extraer desde Datahouse)
python pipeline_bronze.py --modo full

# Solo silver (limpiar Bronze -> Silver)
python pipeline_silver.py

# Solo gold (modelo dimensional -> Gold)
python pipeline_gold.py
```

### pipeline_bronze.py
- Conecta a MySQL `datahouse`
- Extrae todas las `dim_*`, `fact_*`, vistas `vw_ss_*` y `etl_ultima_carga`
- Escribe Parquet particionado por `fecha_ingesta`
- Soporta modo **full** (todo) e **incremental** (solo nuevos IDs)

### pipeline_silver.py
- Lee todas las particiones de Bronze
- Deduplica cada tabla por su Primary Key (se queda con el registro mas reciente)
- Escribe tablas limpias en Silver

### pipeline_gold.py
- Genera `dim_tiempo` calendario (2020-2030)
- Copia dimensiones y hechos desde Silver a Gold
- Crea las 7 vistas `vw_ss_*` ejecutivas
- Particiona hechos por `anio/mes`

### orquestador.py
- Ejecuta Bronze → Silver → Gold en secuencia
- Si un paso falla, se detiene

