"""
GOLD LAYER - Modelo de negocio (star schema) listo para Superset/Trino.
Construye las tablas dim_* y fact_* exactamente como en el Datahouse,
materializadas como Parquet en el Lakehouse.

Tambien construye las vistas vw_ss_* para reportes ejecutivos.

CORREGIDO:
  - dim_tiempo ya NO se regenera desde cero (quedaba en ingles y con un
    rango 2020-2030 distinto al real 2015-2032 de datahouse). Ahora se
    copia tal cual desde Silver, igual que el resto de las dimensiones.
  - Las vistas ejecutivas usaban columnas id_empresa/id_venta/id_compra/
    nit_cliente/razon_social_cliente que no existen en el modelo real.
    Se reescribieron con sk_empresa/sk_venta/sk_compra/sk_tercero y el
    JOIN a dim_tercero que faltaba para el top de clientes.
  - Los joins con "anio"/"mes" ahora pasan por dim_tiempo via id_tiempo,
    ya que fact_ventas/fact_compras no traen esas columnas denormalizadas.
"""
import duckdb
import os

# ============================================================================
# CONFIGURACION
# ============================================================================
LAKE_SILVER = "./lakehouse/silver"
LAKE_GOLD   = "./lakehouse/gold"


def copiar_dim_tiempo(con):
    """
    Copia dim_tiempo tal cual viene de Silver (que a su vez viene del
    datahouse real: 2015-2032, nombres en espanol). No se regenera.
    """
    print("[gold] Copiando dim_tiempo desde Silver...")
    ruta_silver = f"{LAKE_SILVER}/dim_tiempo.parquet"
    con.execute(f"""
        CREATE OR REPLACE TABLE gold_dim_tiempo AS
        SELECT * FROM '{ruta_silver}'
    """)
    n = con.execute("SELECT COUNT(*) FROM gold_dim_tiempo").fetchone()[0]
    print(f"[gold] dim_tiempo: {n} registros copiados")


def copiar_dimensiones(con):
    """Copia todas las dimensiones (excepto tiempo) desde Silver a Gold."""
    dimensiones = [
        "dim_activo",
        "dim_cuenta_contable",
        "dim_empresa",
        "dim_periodo_control",
        "dim_punto_venta",
        "dim_responsable",
        "dim_tercero",
        "dim_tipo_documento",
    ]

    dimensiones_ok = []
    for dim in dimensiones:
        ruta_silver = f"{LAKE_SILVER}/{dim}.parquet"
        ruta_alt    = f"{LAKE_SILVER}/{dim}/*.parquet"

        if not os.path.exists(ruta_silver):
            print(f"[gold] {dim}: buscando en {ruta_alt}...")
            try:
                con.execute(f"""
                    CREATE OR REPLACE TABLE gold_{dim} AS
                    SELECT * FROM read_parquet('{ruta_alt}', union_by_name=True)
                """)
            except Exception as e:
                print(f"[gold] {dim}: no encontrado en Silver ({e}), se omite")
                continue
        else:
            con.execute(f"""
                CREATE OR REPLACE TABLE gold_{dim} AS
                SELECT * FROM '{ruta_silver}'
            """)

        filas = con.execute(f"SELECT COUNT(*) FROM gold_{dim}").fetchone()[0]
        print(f"[gold] {dim}: {filas} filas")
        dimensiones_ok.append(dim)

    return dimensiones_ok


def copiar_hechos(con):
    """Copia todas las tablas de hechos desde Silver a Gold."""
    hechos = [
        "fact_activos_fijos",
        "fact_compras",
        "fact_control_cierre",
        "fact_liquidacion_impuestos",
        "fact_ventas",
    ]

    hechos_ok = []
    for hecho in hechos:
        ruta_silver = f"{LAKE_SILVER}/{hecho}"

        try:
            if os.path.exists(f"{LAKE_SILVER}/{hecho}.parquet"):
                con.execute(f"""
                    CREATE OR REPLACE TABLE gold_{hecho} AS
                    SELECT * FROM '{LAKE_SILVER}/{hecho}.parquet'
                """)
            else:
                con.execute(f"""
                    CREATE OR REPLACE TABLE gold_{hecho} AS
                    SELECT *
                    FROM read_parquet('{ruta_silver}/*/*.parquet', union_by_name=True)
                """)
        except Exception as e:
            print(f"[gold] {hecho}: error leyendo Silver ({e}), se omite")
            continue

        filas = con.execute(f"SELECT COUNT(*) FROM gold_{hecho}").fetchone()[0]
        print(f"[gold] {hecho}: {filas} filas")
        hechos_ok.append(hecho)

    return hechos_ok


def generar_vistas_ejecutivas(con):
    """
    Genera las vistas vw_ss_* en Gold, con las mismas definiciones que
    las vistas MySQL del datahouse (03_vistas_ejecutivas_datahouse.sql),
    pero leyendo desde las tablas gold_* del Lakehouse.
    """
    vistas = {
        "vw_ss_compras_mensuales": """
            SELECT
                e.razon_social,
                t.anio, t.mes,
                COUNT(DISTINCT c.sk_compra) AS total_compras,
                SUM(c.importe_total) AS importe_total,
                SUM(c.credito_fiscal) AS credito_fiscal_total
            FROM gold_fact_compras c
            LEFT JOIN gold_dim_empresa e ON e.sk_empresa = c.sk_empresa
            LEFT JOIN gold_dim_tiempo t  ON t.id_tiempo = c.id_tiempo
            GROUP BY e.razon_social, t.anio, t.mes
        """,
        "vw_ss_ventas_mensuales": """
            SELECT
                e.razon_social,
                t.anio, t.mes,
                COUNT(DISTINCT v.sk_venta) AS total_ventas,
                SUM(v.importe_total) AS importe_total,
                SUM(v.debito_fiscal) AS debito_fiscal_total,
                SUM(v.subtotal) AS subtotal_total,
                SUM(v.descuento) AS descuento_total
            FROM gold_fact_ventas v
            LEFT JOIN gold_dim_empresa e ON e.sk_empresa = v.sk_empresa
            LEFT JOIN gold_dim_tiempo t  ON t.id_tiempo = v.id_tiempo
            GROUP BY e.razon_social, t.anio, t.mes
        """,
        "vw_ss_empresas_estado": """
            SELECT
                sk_empresa, id_empresa_origen, razon_social, nit, estado,
                actividad, mes_cierre, comision_pct
            FROM gold_dim_empresa
            WHERE es_version_actual = TRUE
        """,
        "vw_ss_empresa_movimiento": """
            SELECT
                e.razon_social,
                t.anio, t.mes,
                COALESCE(SUM(v.importe_total), 0) AS ventas,
                COALESCE(SUM(c.importe_total), 0) AS compras,
                COALESCE(SUM(v.importe_total), 0) - COALESCE(SUM(c.importe_total), 0) AS saldo
            FROM gold_dim_empresa e
            LEFT JOIN gold_fact_ventas v  ON v.sk_empresa = e.sk_empresa
            LEFT JOIN gold_dim_tiempo t   ON t.id_tiempo = v.id_tiempo
            LEFT JOIN gold_fact_compras c ON c.sk_empresa = e.sk_empresa
                                          AND c.id_tiempo = v.id_tiempo
            WHERE e.es_version_actual = TRUE
            GROUP BY e.razon_social, t.anio, t.mes
        """,
        "vw_ss_liquidacion_fiscal": """
            SELECT
                e.razon_social,
                l.gestion, l.mes,
                l.total_ventas AS ventas, l.total_compras AS compras,
                l.iva, l.it, l.saldo_it,
                l.comision,
                (l.total_ventas - l.total_compras) AS margen_bruto
            FROM gold_fact_liquidacion_impuestos l
            LEFT JOIN gold_dim_empresa e ON e.sk_empresa = l.sk_empresa
        """,
        "vw_ss_resumen_ejecutivo": """
            SELECT
                e.razon_social,
                t.anio, t.mes,
                COUNT(DISTINCT v.sk_venta) AS num_ventas,
                COALESCE(SUM(v.importe_total), 0) AS total_ventas,
                COUNT(DISTINCT c.sk_compra) AS num_compras,
                COALESCE(SUM(c.importe_total), 0) AS total_compras,
                COALESCE(SUM(v.importe_total), 0) - COALESCE(SUM(c.importe_total), 0) AS resultado
            FROM gold_dim_empresa e
            LEFT JOIN gold_fact_ventas v  ON v.sk_empresa = e.sk_empresa
            LEFT JOIN gold_dim_tiempo t   ON t.id_tiempo = v.id_tiempo
            LEFT JOIN gold_fact_compras c ON c.sk_empresa = e.sk_empresa
                                          AND c.id_tiempo = v.id_tiempo
            WHERE e.es_version_actual = TRUE
            GROUP BY e.razon_social, t.anio, t.mes
        """,
        "vw_ss_top_clientes": """
            SELECT
                ter.nit AS nit_cliente,
                ter.razon_social AS razon_social_cliente,
                COUNT(DISTINCT v.sk_venta) AS num_compras,
                SUM(v.importe_total) AS total_gastado,
                AVG(v.importe_total) AS ticket_promedio,
                MAX(v.importe_total) AS ticket_maximo
            FROM gold_fact_ventas v
            LEFT JOIN gold_dim_tercero ter ON ter.sk_tercero = v.sk_tercero
            GROUP BY ter.nit, ter.razon_social
            ORDER BY total_gastado DESC
            LIMIT 20
        """,
    }

    for nombre_vista, query in vistas.items():
        try:
            con.execute(f"CREATE OR REPLACE VIEW gold_{nombre_vista} AS {query}")
            filas = con.execute(f"SELECT COUNT(*) FROM gold_{nombre_vista}").fetchone()[0]
            print(f"[gold] {nombre_vista}: vista creada ({filas} filas)")
        except Exception as e:
            print(f"[gold] {nombre_vista}: error creando vista ({e})")


def escribir_gold(con, tablas: list):
    """Escribe tablas Gold a Parquet."""
    for tabla in tablas:
        ruta = f"{LAKE_GOLD}/{tabla}"

        if tabla.startswith("fact_"):
            try:
                cols = [row[0] for row in con.execute(f"DESCRIBE gold_{tabla}").fetchall()]
                if "anio" in cols and "mes" in cols:
                    con.execute(f"""
                        COPY gold_{tabla} TO '{ruta}'
                        (FORMAT PARQUET, PARTITION_BY (anio, mes))
                    """)
                    print(f"[gold] {tabla} -> {ruta}/ (particionado por anio/mes)")
                    continue
            except Exception:
                pass

        con.execute(f"""
            COPY gold_{tabla} TO '{ruta}.parquet'
            (FORMAT PARQUET)
        """)
        print(f"[gold] {tabla} -> {ruta}.parquet")


def limpiar_tablas_temporales(con, tablas: list):
    """Limpia tablas temporales en DuckDB."""
    for tabla in tablas:
        con.execute(f"DROP TABLE IF EXISTS gold_{tabla}")
    print("[gold] Tablas temporales limpiadas")


def main():
    os.makedirs(LAKE_GOLD, exist_ok=True)
    con = duckdb.connect()

    print("[gold] Iniciando construccion de capa Gold...")
    print("=" * 60)

    # 1. Copiar dimension tiempo real (no se regenera)
    copiar_dim_tiempo(con)
    con.execute(f"COPY gold_dim_tiempo TO '{LAKE_GOLD}/dim_tiempo.parquet' (FORMAT PARQUET)")

    # 2. Copiar dimensiones desde Silver
    print("\n[1/4] Copiando dimensiones...")
    dimensiones = copiar_dimensiones(con)

    # 3. Copiar hechos desde Silver
    print("\n[2/4] Copiando hechos...")
    hechos = copiar_hechos(con)

    # 4. Generar vistas ejecutivas
    print("\n[3/4] Generando vistas ejecutivas...")
    generar_vistas_ejecutivas(con)

    # 5. Escribir a Parquet
    print("\n[4/4] Escribiendo a Parquet...")
    escribir_gold(con, dimensiones + hechos)

    # 6. Limpiar
    limpiar_tablas_temporales(con, dimensiones + hechos + ["dim_tiempo"])

    print("\n" + "=" * 60)
    print("[gold] ¡Capa Gold generada correctamente!")
    print(f"[gold] Tablas: {len(dimensiones)} dimensiones + dim_tiempo + {len(hechos)} hechos")
    print("[gold] Vistas ejecutivas: 7 views")


if __name__ == "__main__":
    main()