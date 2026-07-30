#!/usr/bin/env python3
# -*- coding: utf-8 -*-

"""
Separa un dump SQL grande en:
    - estructura.sql
    - datos.sql

Además corrige automáticamente colaciones incompatibles
de MariaDB 11/12 para MariaDB 10.4 (XAMPP).

Autor: ChatGPT
"""

import os
import sys
import time


def format_size(size):
    unidades = ["B", "KB", "MB", "GB", "TB"]

    for u in unidades:
        if size < 1024:
            return f"{size:.2f} {u}"
        size /= 1024

    return f"{size:.2f} PB"


def corregir_linea(line):

    reemplazos = {
        "utf8mb4_uca1400_ai_ci": "utf8mb4_general_ci",
        "utf8mb4_uca1400_as_ci": "utf8mb4_general_ci",
        "utf8mb4_uca1400_as_cs": "utf8mb4_general_ci",
        "utf8mb4_uca1400_nopad_ai_ci": "utf8mb4_general_ci",
        "utf8mb4_uca1400_nopad_as_ci": "utf8mb4_general_ci",
        "utf8mb4_uca1400_nopad_as_cs": "utf8mb4_general_ci",
        "utf8mb3_uca1400_ai_ci": "utf8_general_ci",
        "utf8_uca1400_ai_ci": "utf8_general_ci",
    }

    for viejo, nuevo in reemplazos.items():
        line = line.replace(viejo, nuevo)

    return line


def main():

    archivo = "contable.sql"

    estructura = "estructura.sql"
    datos = "datos.sql"

    if not os.path.exists(archivo):
        print("No existe:", archivo)
        sys.exit(1)

    tam = os.path.getsize(archivo)

    print("=" * 60)
    print("SEPARADOR DE DUMP MYSQL / MARIADB")
    print("=" * 60)

    print("Archivo :", archivo)
    print("Tamaño  :", format_size(tam))
    print()

    inicio = time.time()

    bytes_leidos = 0

    lineas = 0
    lineas_estructura = 0
    lineas_datos = 0

    modo = "estructura"

    ultimo = time.time()

    try:

        with open(
            archivo,
            "r",
            encoding="utf-8",
            errors="replace"
        ) as entrada, \
             open(
                estructura,
                "w",
                encoding="utf-8"
             ) as out_estructura, \
             open(
                datos,
                "w",
                encoding="utf-8"
             ) as out_datos:

            for line in entrada:

                lineas += 1

                bytes_leidos += len(
                    line.encode(
                        "utf-8",
                        errors="replace"
                    )
                )

                line = corregir_linea(line)

                # -------------------------
                # Cambios de modo
                # -------------------------

                if "/*Table structure for table" in line:
                    modo = "estructura"

                elif "/*View structure for view" in line:
                    modo = "estructura"

                elif "/*Data for the table" in line:
                    modo = "datos"

                # -------------------------

                if modo == "estructura":
                    out_estructura.write(line)
                    lineas_estructura += 1
                else:
                    out_datos.write(line)
                    lineas_datos += 1

                ahora = time.time()

                if ahora - ultimo >= 5:

                    porcentaje = (bytes_leidos / tam) * 100

                    velocidad = bytes_leidos / (ahora - inicio)

                    restante = tam - bytes_leidos

                    if velocidad > 0:
                        eta = restante / velocidad
                    else:
                        eta = 0

                    print(
                        f"\r{porcentaje:6.2f}% | "
                        f"Líneas: {lineas:,} | "
                        f"Velocidad: {format_size(velocidad)}/s | "
                        f"ETA: {eta:.0f} s",
                        end=""
                    )

                    ultimo = ahora

        print()

        tiempo = time.time() - inicio

        print("=" * 60)
        print("PROCESO TERMINADO")
        print("=" * 60)

        print()

        print("Tiempo:", round(tiempo, 1), "segundos")

        print()

        print("Líneas totales      :", f"{lineas:,}")
        print("Líneas estructura   :", f"{lineas_estructura:,}")
        print("Líneas datos        :", f"{lineas_datos:,}")

        print()

        if os.path.exists(estructura):
            print(
                estructura,
                format_size(
                    os.path.getsize(estructura)
                )
            )

        if os.path.exists(datos):
            print(
                datos,
                format_size(
                    os.path.getsize(datos)
                )
            )

        print()
        print("Archivos creados correctamente.")

    except KeyboardInterrupt:
        print("\nCancelado por el usuario.")
        sys.exit(1)

    except Exception as e:
        print("\nERROR:")
        print(e)
        sys.exit(1)


if __name__ == "__main__":
    main()