"""
Consumer Kafka -> BRONZE (streaming).
Escucha los topics generados por Debezium (CDC sobre MySQL dyjdb) y
micro-batchea los eventos a Parquet en Bronze cada N segundos / M mensajes.
Con esto las ventas y compras del dia quedan visibles en el lakehouse casi
en tiempo real, sin esperar al batch nocturno.

Topics consumidos (uno por tabla, convencion Debezium):
    dyjdb.dyjdb.ventaestandar
    dyjdb.dyjdb.compraestandar
    dyjdb.dyjdb.control_registros
"""
import json
import time
import duckdb
import pandas as pd
from confluent_kafka import Consumer

KAFKA_CONF = {
    "bootstrap.servers": "kafka:9092",
    "group.id": "lakehouse-bronze-writer",
    "auto.offset.reset": "earliest",
}

TOPICS = [
    "dyjdb.dyjdb.ventaestandar",
    "dyjdb.dyjdb.compraestandar",
    "dyjdb.dyjdb.control_registros",
]

LAKE_ROOT = "s3://lakehouse/bronze_streaming"
BATCH_SIZE = 500
BATCH_TIMEOUT_SEG = 30


def parse_debezium_event(msg_value: bytes) -> dict | None:
    """Debezium envia {'payload': {'before':..., 'after':..., 'op': 'c'/'u'/'d', ...}}"""
    envelope = json.loads(msg_value)
    payload = envelope.get("payload", envelope)
    op = payload.get("op")
    if op in ("c", "u", "r"):          # create, update, snapshot-read
        row = payload["after"]
    elif op == "d":                    # delete -> se conserva el estado previo + marca
        row = payload["before"]
        row["_operacion"] = "DELETE"
    else:
        return None
    row.setdefault("_operacion", {"c": "INSERT", "u": "UPDATE", "r": "SNAPSHOT"}.get(op, op))
    row["_ts_evento_ms"] = payload.get("ts_ms")
    return row


def flush_batch(tabla: str, filas: list[dict]):
    if not filas:
        return
    df = pd.DataFrame(filas)
    ts = int(time.time())
    ruta = f"{LAKE_ROOT}/{tabla}/batch_{ts}.parquet"
    con = duckdb.connect()
    con.register("df_view", df)
    con.execute(f"COPY df_view TO '{ruta}' (FORMAT PARQUET)")
    print(f"[kafka->bronze] {tabla}: {len(filas)} eventos -> {ruta}")


def main():
    consumer = Consumer(KAFKA_CONF)
    consumer.subscribe(TOPICS)
    buffers: dict[str, list] = {t: [] for t in TOPICS}
    ultimo_flush = time.time()

    try:
        while True:
            msg = consumer.poll(1.0)
            if msg is not None and not msg.error():
                tabla = msg.topic().split(".")[-1]
                fila = parse_debezium_event(msg.value())
                if fila:
                    buffers[msg.topic()].append(fila)

            if time.time() - ultimo_flush > BATCH_TIMEOUT_SEG or \
               any(len(b) >= BATCH_SIZE for b in buffers.values()):
                for topic, filas in buffers.items():
                    flush_batch(topic.split(".")[-1], filas)
                    filas.clear()
                consumer.commit(asynchronous=False)
                ultimo_flush = time.time()
    finally:
        consumer.close()


if __name__ == "__main__":
    main()
