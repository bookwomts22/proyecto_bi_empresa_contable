"""
Productor de eventos de negocio derivados (topic: dyjdb.alertas.cierre_atrasado).
Se ejecuta periodicamente (via n8n, cron cada hora) y publica en Kafka una
alerta por cada `control_registros` que supera el SLA de aprobacion, para
que un consumer (o el propio n8n via Kafka Trigger) notifique al equipo.
 
CAMBIOS respecto a la version original:
  - Deduplicacion: se guarda en una tabla de control cuando se envio la
    ultima alerta por registro, y solo se vuelve a enviar si paso mas de
    REENVIO_HORAS desde la ultima vez (antes se reenviaba TODO cada hora,
    generando alertas repetidas para un mismo registro pendiente).
  - Manejo de errores: try/except alrededor de la conexion a MySQL y del
    flush de Kafka, con logging en vez de dejar que explote el traceback.
  - Productor con acks='all' + enable.idempotence=True para no perder
    mensajes si el broker lider falla justo despues de aceptar el envio.
  - Password de MySQL tomada de variable de entorno, no hardcodeada.
  - DOS conexiones separadas:
      * engine_oltp  -> dyjdb (la base pesada de produccion). Solo se
        usa para SELECT del query de pendientes, nunca se le escribe nada.
      * engine_dw    -> datahouse (la base liviana/optimizada). Ahi vive
        la tabla alertas_enviadas_control, tanto la lectura como el
        INSERT/UPDATE de control quedan en esta base, no en dyjdb.
"""
import json
import logging
import os
import datetime as dt
 
import sqlalchemy as sa
from confluent_kafka import Producer
 
logging.basicConfig(
    level=logging.INFO,
    format="%(asctime)s [%(levelname)s] %(message)s",
)
log = logging.getLogger("productor_alertas_negocio")
 
# --- Conexion a dyjdb (OLTP pesado, SOLO LECTURA) ---
OLTP_USER = os.environ["MYSQL_READONLY_USER"]
# .get() con default "" en vez de os.environ["..."] obligatorio: en cmd de
# Windows, "set MYSQL_READONLY_PASSWORD=" sin nada despues BORRA la variable
# en vez de dejarla vacia, asi que forzar que exista rompe con root sin password.
OLTP_PASSWORD = os.environ.get("MYSQL_READONLY_PASSWORD", "")
OLTP_HOST = os.environ.get("MYSQL_HOST", "host-oltp")
OLTP_PORT = os.environ.get("MYSQL_PORT", "3306")
OLTP_DB = os.environ.get("MYSQL_DB", "dyjdb")
OLTP_URI = f"mysql+pymysql://{OLTP_USER}:{OLTP_PASSWORD}@{OLTP_HOST}:{OLTP_PORT}/{OLTP_DB}"
 
# --- Conexion a datahouse (DW liviano, aca vive la tabla de dedup) ---
# Por defecto usa el mismo host/usuario/password que dyjdb, pero se puede
# apuntar a un servidor MySQL distinto seteando las variables DW_*.
DW_USER = os.environ.get("MYSQL_DW_USER", OLTP_USER)
DW_PASSWORD = os.environ.get("MYSQL_DW_PASSWORD", OLTP_PASSWORD)
DW_HOST = os.environ.get("MYSQL_DW_HOST", OLTP_HOST)
DW_PORT = os.environ.get("MYSQL_DW_PORT", OLTP_PORT)
DW_DB = os.environ.get("MYSQL_DW_DB", "datahouse")
DW_URI = f"mysql+pymysql://{DW_USER}:{DW_PASSWORD}@{DW_HOST}:{DW_PORT}/{DW_DB}"
 
TOPIC = "dyjdb.alertas.cierre_atrasado"
SLA_DIAS = 5
REENVIO_HORAS = 24  # no volver a alertar el mismo registro antes de este tiempo
 
producer = Producer({
    "bootstrap.servers": os.environ.get("KAFKA_BOOTSTRAP_SERVERS", "kafka:9092"),
    "acks": "all",
    "enable.idempotence": True,
})
engine_oltp = sa.create_engine(OLTP_URI, pool_pre_ping=True)
engine_dw = sa.create_engine(DW_URI, pool_pre_ping=True)
 
QUERY_PENDIENTES = f"""
SELECT r.idregistro, e.razonSocial, p.nombre_mes, p.gestion,
       r.fecha_envio, DATEDIFF(NOW(), r.fecha_envio) AS dias_pendiente
FROM control_registros r
JOIN empresa e ON e.idempresa = r.idempresa
JOIN control_periodos p ON p.idperiodo = r.idperiodo
WHERE r.estado = 'enviado'
  AND DATEDIFF(NOW(), r.fecha_envio) > {SLA_DIAS}
"""
 
# Tabla de control para deduplicar alertas ya enviadas.
# Vive en `datahouse` (DW liviano), NO en `dyjdb` (OLTP pesado).
# Correr una sola vez en datahouse antes de usar este script:
#
# USE datahouse;
# CREATE TABLE IF NOT EXISTS alertas_enviadas_control (
#     idregistro       BIGINT PRIMARY KEY,
#     ultima_alerta_en DATETIME NOT NULL
# );
 
QUERY_YA_ALERTADOS = f"""
SELECT idregistro
FROM alertas_enviadas_control
WHERE ultima_alerta_en >= NOW() - INTERVAL {REENVIO_HORAS} HOUR
"""
 
UPSERT_ALERTA_ENVIADA = """
INSERT INTO alertas_enviadas_control (idregistro, ultima_alerta_en)
VALUES (:idregistro, NOW())
ON DUPLICATE KEY UPDATE ultima_alerta_en = NOW()
"""
 
 
def delivery_report(err, msg):
    if err is not None:
        log.error("Error entregando mensaje a Kafka (idregistro=%s): %s",
                   msg.key().decode() if msg and msg.key() else "?", err)
 
 
def main():
    try:
        with engine_oltp.connect() as conn:
            pendientes = conn.execute(sa.text(QUERY_PENDIENTES)).mappings().all()
    except sa.exc.SQLAlchemyError:
        log.exception("No se pudo consultar dyjdb (OLTP), se aborta esta corrida")
        return
 
    try:
        with engine_dw.connect() as conn:
            ya_alertados = {
                row["idregistro"]
                for row in conn.execute(sa.text(QUERY_YA_ALERTADOS)).mappings().all()
            }
    except sa.exc.SQLAlchemyError:
        log.exception("No se pudo consultar datahouse (tabla de dedup), se aborta esta corrida")
        return
 
    nuevos_a_alertar = [f for f in pendientes if f["idregistro"] not in ya_alertados]
 
    if not nuevos_a_alertar:
        log.info("Sin alertas nuevas que enviar (%d pendientes, todas ya notificadas "
                  "en las ultimas %d horas)", len(pendientes), REENVIO_HORAS)
        return
 
    enviados_ok = []
    for fila in nuevos_a_alertar:
        evento = {
            "idregistro": fila["idregistro"],
            "empresa": fila["razonSocial"],
            "periodo": f"{fila['nombre_mes']} {fila['gestion']}",
            "dias_pendiente": fila["dias_pendiente"],
            "sla_dias": SLA_DIAS,
            "generado_en": dt.datetime.now(dt.timezone.utc).isoformat(),
            "severidad": "ALTA" if fila["dias_pendiente"] > 10 else "MEDIA",
        }
        try:
            producer.produce(
                TOPIC,
                key=str(fila["idregistro"]),
                value=json.dumps(evento),
                callback=delivery_report,
            )
            enviados_ok.append(fila["idregistro"])
        except BufferError:
            log.warning("Cola de producer llena, se reintentara en la proxima corrida "
                        "(idregistro=%s)", fila["idregistro"])
 
    try:
        producer.flush(timeout=10)
    except Exception:
        log.exception("Error al hacer flush del producer")
        return
 
    # Solo marcar como "ya alertados" los que efectivamente se encolaron
    if enviados_ok:
        try:
            with engine_dw.begin() as conn:
                conn.execute(
                    sa.text(UPSERT_ALERTA_ENVIADA),
                    [{"idregistro": idr} for idr in enviados_ok],
                )
        except sa.exc.SQLAlchemyError:
            log.exception("No se pudo actualizar alertas_enviadas_control en datahouse; "
                          "posible reenvio en la proxima corrida")
 
    log.info("%d alertas nuevas publicadas en %s (de %d pendientes totales)",
              len(enviados_ok), TOPIC, len(pendientes))
 
 
if __name__ == "__main__":
    main()