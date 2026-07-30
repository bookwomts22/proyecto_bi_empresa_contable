"""
BRONZE LAYER - Ingesta cruda desde el DATAHOUSE (MySQL) hacia el Lakehouse.
Copia exacta de todas las tablas dim_*, fact_*, etl_ultima_carga
y vistas materializadas en Parquet, append-only.

Uso:
    python pipeline_bronze.py --modo full
    python pipeline_bronze.py --modo incremental
"""
import argparse
import datetime as dt
import os
import duckdb
import pandas as pd
import sqlalchemy as sa

MYSQL_URI = "mysql+pymysql://root:@localhost:3306/datahouse"
LAKE_ROOT = "./lakehouse/bronze"

TABLAS_DATAHOUSE = {
    "dim_activo":             "sk_activo",
    "dim_cuenta_contable":    "sk_cuenta",
    "dim_empresa":            "sk_empresa",
    "dim_periodo_control":    "sk_periodo",
    "dim_punto_venta":        "sk_punto_venta",
    "dim_responsable":        "sk_responsable",
    "dim_tercero":            "sk_tercero",
    "dim_tiempo":             "id_tiempo",
    "dim_tipo_documento":     "sk_tipo_doc",
    "fact_activos_fijos":               "sk_activo_fijo",
    "fact_compras":                     "sk_compra",
    "fact_control_cierre":               "sk_control",
    "fact_liquidacion_impuestos":        "sk_liquidacion",
    "fact_ventas":                       "sk_venta",
    "etl_ultima_carga":                  None,
}

VISTAS_DATAHOUSE = {
    "vw_ss_compras_mensuales":     None,
    "vw_ss_empresa_movimiento":    None,
    "vw_ss_empresas_estado":       None,
    "vw_ss_liquidacion_fiscal":    None,
    "vw_ss_resumen_ejecutivo":     None,
    "vw_ss_top_clientes":          None,
    "vw_ss_ventas_mensuales":      None,
}


def obtener_engine():
    return sa.create_engine(MYSQL_URI)


def leer_checkpoint(tabla: str):
    con = duckdb.connect("bronze_checkpoints.duckdb")
    con.execute("""CREATE TABLE IF NOT EXISTS checkpoints
                   (tabla VARCHAR PRIMARY KEY, ultimo_valor VARCHAR)""")
    row = con.execute("SELECT ultimo_valor FROM checkpoints WHERE tabla = ?", [tabla]).fetchone()
    con.close()
    return row[0] if row else None


def guardar_checkpoint(tabla: str, valor: str):
    con = duckdb.connect("bronze_checkpoints.duckdb")
    con.execute("""CREATE TABLE IF NOT EXISTS checkpoints
                   (tabla VARCHAR PRIMARY KEY, ultimo_valor VARCHAR)""")
    con.execute("""INSERT INTO checkpoints VALUES (?, ?)
                   ON CONFLICT (tabla) DO UPDATE SET ultimo_valor = excluded.ultimo_valor""",
                [tabla, valor])
    con.close()


def extraer_tabla(engine, tabla: str, col_incremental, modo: str) -> pd.DataFrame:
    if modo == "full" or col_incremental is None:
        query = f"SELECT * FROM {tabla}"
    else:
        checkpoint = leer_checkpoint(tabla) or "0"
        try:
            int(checkpoint)
            query = f"SELECT * FROM {tabla} WHERE {col_incremental} > {checkpoint}"
        except ValueError:
            query = f"SELECT * FROM {tabla} WHERE {col_incremental} > '{checkpoint}'"
    print(f"[bronze] Extrayendo {tabla}...")
    return pd.read_sql(query, engine)


def escribir_bronze(df: pd.DataFrame, tabla: str):
    if df.empty:
        print(f"[bronze] {tabla}: sin filas nuevas")
        return

    fecha_ingesta = dt.date.today().isoformat()
    df["_fecha_ingesta"] = fecha_ingesta
    df["_origen"] = "datahouse_mysql"

    carpeta = f"{LAKE_ROOT}/{tabla}/fecha_ingesta={fecha_ingesta}"
    os.makedirs(carpeta, exist_ok=True)
    ruta = f"{carpeta}/{tabla}.parquet"
    con = duckdb.connect()
    con.register("df_view", df)
    con.execute(f"COPY df_view TO '{ruta}' (FORMAT PARQUET)")
    print(f"[bronze] {tabla}: {len(df)} filas -> {ruta}")


def main(modo: str):
    os.makedirs(LAKE_ROOT, exist_ok=True)
    engine = obtener_engine()

    for tabla, col_incremental in TABLAS_DATAHOUSE.items():
        df = extraer_tabla(engine, tabla, col_incremental, modo)
        escribir_bronze(df, tabla)
        if col_incremental and not df.empty:
            ultimo_valor = str(df[col_incremental].max())
            guardar_checkpoint(tabla, ultimo_valor)
            print(f"[bronze] Checkpoint {tabla}: {ultimo_valor}")

    for vista, _ in VISTAS_DATAHOUSE.items():
        df = pd.read_sql(f"SELECT * FROM {vista}", engine)
        escribir_bronze(df, vista)

    print(f"[bronze] ¡Carga completada! Tablas procesadas: {len(TABLAS_DATAHOUSE)} + {len(VISTAS_DATAHOUSE)} vistas")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description="Bronze Layer - Ingesta desde Datahouse")
    parser.add_argument("--modo", choices=["full", "incremental"], default="incremental")
    args = parser.parse_args()
    main(args.modo)