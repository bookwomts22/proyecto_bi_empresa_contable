"""
SILVER LAYER - Limpieza, tipado y deduplicacion sobre los datos crudos de Bronze.
Lee todas las particiones de fecha_ingesta en Bronze, se queda con el
ultimo estado por llave primaria y escribe tablas limpias en Silver.

CORREGIDO: las PK de deduplicacion ahora son las reales del DDL (sk_*),
y etl_ultima_carga usa `tabla` (su PK real, varchar) en vez de id_carga.

Procesa: dim_*, fact_*, etl_ultima_carga, vw_ss_*
"""
import duckdb
import os

# ============================================================================
# CONFIGURACION
# ============================================================================
LAKE_BRONZE = "./lakehouse/bronze"
LAKE_SILVER = "./lakehouse/silver"

# Mapeo: tabla -> columna de deduplicacion (PK real del DDL)
# Si no se especifica (None), se usa el DataFrame completo (vistas agregadas)
TABLAS_PK = {
    "dim_activo":              "sk_activo",
    "dim_cuenta_contable":     "sk_cuenta",
    "dim_empresa":             "sk_empresa",
    "dim_periodo_control":     "sk_periodo",
    "dim_punto_venta":         "sk_punto_venta",
    "dim_responsable":         "sk_responsable",
    "dim_tercero":             "sk_tercero",
    "dim_tiempo":              "id_tiempo",
    "dim_tipo_documento":      "sk_tipo_doc",
    "fact_activos_fijos":      "sk_activo_fijo",
    "fact_compras":            "sk_compra",
    "fact_control_cierre":     "sk_control",
    "fact_liquidacion_impuestos": "sk_liquidacion",
    "fact_ventas":             "sk_venta",
    "etl_ultima_carga":        "tabla",     # PK real: nombre de tabla origen (varchar)
    "vw_ss_compras_mensuales": None,        # vistas agregadas, sin PK unico
    "vw_ss_empresa_movimiento": None,
    "vw_ss_empresas_estado":   None,
    "vw_ss_liquidacion_fiscal": None,
    "vw_ss_resumen_ejecutivo": None,
    "vw_ss_top_clientes":      None,
    "vw_ss_ventas_mensuales":  None,
}


def procesar_tabla(con, tabla: str, col_pk: str | None) -> bool:
    """
    Lee todas las particiones Bronze de una tabla, deduplica (si tiene PK)
    y escribe la version limpia en Silver. Devuelve True si se creo la
    tabla silver_<tabla>, False si se omitio (sin datos / sin archivos).
    """
    ruta_bronze = f"{LAKE_BRONZE}/{tabla}/*/*.parquet"

    try:
        sample = con.execute(f"""
            SELECT COUNT(*) as cnt
            FROM read_parquet('{ruta_bronze}', union_by_name=True)
            LIMIT 1
        """).fetchone()
        if sample[0] == 0:
            print(f"[silver] {tabla}: sin datos en Bronze, se omite")
            return False
    except Exception as e:
        print(f"[silver] {tabla}: error leyendo Bronze ({e}), se omite")
        return False

    if col_pk:
        query = f"""
            CREATE OR REPLACE TABLE silver_{tabla} AS
            WITH dedup AS (
                SELECT *,
                       ROW_NUMBER() OVER (
                           PARTITION BY "{col_pk}"
                           ORDER BY _fecha_ingesta DESC
                       ) AS rn
                FROM read_parquet('{ruta_bronze}', union_by_name=True)
            )
            SELECT * EXCLUDE (rn)
            FROM dedup
            WHERE rn = 1
        """
    else:
        query = f"""
            CREATE OR REPLACE TABLE silver_{tabla} AS
            SELECT * FROM read_parquet('{ruta_bronze}', union_by_name=True)
        """

    con.execute(query)
    filas = con.execute(f"SELECT COUNT(*) FROM silver_{tabla}").fetchone()[0]
    print(f"[silver] {tabla}: {filas} filas limpias")
    return True


def escribir_silver(con, tabla: str, particion_por: str | None = None):
    """Escribe tabla Silver a Parquet, opcionalmente particionada."""
    ruta_salida = f"{LAKE_SILVER}/{tabla}"

    if particion_por:
        con.execute(f"""
            COPY silver_{tabla} TO '{ruta_salida}'
            (FORMAT PARQUET, PARTITION_BY ({particion_por}))
        """)
    else:
        con.execute(f"""
            COPY silver_{tabla} TO '{ruta_salida}.parquet'
            (FORMAT PARQUET)
        """)

    print(f"[silver] {tabla} -> {ruta_salida}")


def main():
    os.makedirs(LAKE_SILVER, exist_ok=True)
    con = duckdb.connect()

    print("[silver] Iniciando proceso Silver desde Bronze...")
    print("=" * 60)

    for tabla, col_pk in TABLAS_PK.items():
        print(f"\n[->] Procesando {tabla}...")
        creada = procesar_tabla(con, tabla, col_pk)

        if not creada:
            continue   # sin datos en Bronze (ej. dim_activo vacia) -> no hay nada que escribir

        # Silver siempre escribe parquet plano (sin particionar). El particionado
        # por anio/mes, si hace falta, se hace en Gold -- particionar aca generaba
        # un desajuste de profundidad de carpetas entre Silver y Gold.
        escribir_silver(con, tabla)

    for tabla in TABLAS_PK:
        con.execute(f"DROP TABLE IF EXISTS silver_{tabla}")

    print("\n" + "=" * 60)
    print(f"[silver] ¡Capa Silver generada correctamente!")
    print(f"[silver] Tablas procesadas: {len(TABLAS_PK)}")


if __name__ == "__main__":
    main()