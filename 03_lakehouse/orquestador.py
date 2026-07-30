"""
ORQUESTADOR - Ejecuta el pipeline Lakehouse completo en secuencia:
    Bronze (Datahouse MySQL -> Parquet crudo)
    -> Silver (Limpieza, tipado, dedup)
    -> Gold (Star schema dim_*/fact_* + vistas)

Antes de correr cada capa, hace un backup de la version actual de esa
carpeta (si existe) en ./lakehouse/_backups/<capa>/<timestamp>/, y
mantiene solo las ultimas 3 copias por capa (rotacion automatica).

Uso:
    python orquestador.py --modo full        # Carga completa
    python orquestador.py --modo incremental # Solo nuevos registros
    python orquestador.py --sin-backup       # Salta el paso de backup
"""
import argparse
import shutil
import subprocess
import sys
import time
from pathlib import Path

LAKE_ROOT = Path("./lakehouse")
BACKUP_ROOT = LAKE_ROOT / "_backups"
MAX_BACKUPS_POR_CAPA = 3

CAPAS = {
    "bronze": LAKE_ROOT / "bronze",
    "silver": LAKE_ROOT / "silver",
    "gold":   LAKE_ROOT / "gold",
}


def hacer_backup(capa: str) -> None:
    """
    Copia la carpeta actual de la capa a _backups/<capa>/<timestamp>/,
    y si ya hay 3 o mas backups de esa capa, borra el mas viejo antes
    de agregar el nuevo (rotacion: siempre quedan como maximo 3).
    """
    ruta_capa = CAPAS[capa]
    if not ruta_capa.exists() or not any(ruta_capa.iterdir()):
        print(f"[backup] {capa}: no hay datos previos, se omite backup")
        return

    destino_capa = BACKUP_ROOT / capa
    destino_capa.mkdir(parents=True, exist_ok=True)

    timestamp = time.strftime("%Y%m%d_%H%M%S")
    destino = destino_capa / timestamp

    print(f"[backup] {capa}: copiando {ruta_capa} -> {destino} ...")
    shutil.copytree(ruta_capa, destino)

    # Rotacion: dejar solo los MAX_BACKUPS_POR_CAPA mas recientes
    backups_existentes = sorted(
        [p for p in destino_capa.iterdir() if p.is_dir()],
        key=lambda p: p.name,   # el timestamp ordena cronologicamente como string
    )
    while len(backups_existentes) > MAX_BACKUPS_POR_CAPA:
        mas_viejo = backups_existentes.pop(0)
        print(f"[backup] {capa}: eliminando backup viejo {mas_viejo.name} (rotacion)")
        shutil.rmtree(mas_viejo, ignore_errors=True)

    print(f"[backup] {capa}: OK ({len(backups_existentes)} backups conservados)")


def ejecutar_pipeline(nombre: str, comando: list) -> bool:
    """Ejecuta un paso del pipeline y retorna True si fue exitoso."""
    print("\n" + "=" * 70)
    print(f"  INICIANDO: {nombre}")
    print(f"  Comando: {' '.join(comando)}")
    print("=" * 70 + "\n")

    inicio = time.time()
    try:
        subprocess.run(comando, capture_output=False, text=True, check=True)
        duracion = time.time() - inicio
        print(f"\n✓ {nombre} completado en {duracion:.2f} segundos")
        return True
    except subprocess.CalledProcessError as e:
        print(f"\n✗ {nombre} FALLÓ con código {e.returncode}")
        return False
    except FileNotFoundError as e:
        print(f"\n✗ {nombre} FALLÓ - archivo no encontrado: {e}")
        return False


def main():
    parser = argparse.ArgumentParser(description="Orquestador del Lakehouse (Datahouse -> Bronze -> Silver -> Gold)")
    parser.add_argument("--modo", choices=["full", "incremental"], default="incremental",
                        help="full: recarga completa | incremental: solo cambios")
    parser.add_argument("--pipelines", nargs="*",
                        choices=["bronze", "silver", "gold", "all"],
                        default=["all"],
                        help="Pipelines a ejecutar (default: all)")
    parser.add_argument("--sin-backup", action="store_true",
                        help="Salta el backup previo de cada capa (no recomendado)")
    args = parser.parse_args()

    modo = args.modo
    pipelines = ["bronze", "silver", "gold"] if "all" in args.pipelines else args.pipelines

    print("=" * 70)
    print(f"  ORQUESTADOR LAKEHOUSE (desde DATAHOUSE)")
    print(f"  Modo: {modo.upper()}")
    print(f"  Pipelines: {', '.join(pipelines)}")
    print(f"  Backup previo: {'DESACTIVADO' if args.sin_backup else f'activado (max {MAX_BACKUPS_POR_CAPA} por capa)'}")
    print(f"  Inicio: {time.strftime('%Y-%m-%d %H:%M:%S')}")
    print("=" * 70 + "\n")

    pipeline_map = {
        "bronze": ("Bronze (Datahouse -> Parquet)", ["python", "pipeline_bronze.py", "--modo", modo]),
        "silver": ("Silver (Limpieza y dedup)", ["python", "pipeline_silver.py"]),
        "gold":   ("Gold (Star Schema + vistas)", ["python", "pipeline_gold.py"]),
    }

    exitos = 0
    fallos = 0

    for key in pipelines:
        nombre, comando = pipeline_map[key]

        if not args.sin_backup:
            hacer_backup(key)

        if ejecutar_pipeline(nombre, comando):
            exitos += 1
        else:
            fallos += 1
            print(f"[orquestador] DETENIDO por fallo en {key}")
            break

    print("\n" + "=" * 70)
    print(f"  RESUMEN: {exitos} exitosos, {fallos} fallos")
    print(f"  Fin: {time.strftime('%Y-%m-%d %H:%M:%S')}")
    print("=" * 70)

    return 0 if fallos == 0 else 1


if __name__ == "__main__":
    sys.exit(main())