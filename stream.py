from pyspark.sql import SparkSession
from pyspark.sql.functions import explode, split

# 1. Crear la sesión de Spark
spark = SparkSession.builder \
    .appName("SocketStreamingEjemplo") \
    .master("local[*]") \
    .getOrCreate()

spark.sparkContext.setLogLevel("WARN")

# 2. Leer datos en tiempo real desde el socket (localhost:9999)
lines = spark.readStream \
    .format("socket") \
    .option("host", "localhost") \
    .option("port", 9999) \
    .load()

# 3. Transformar los datos (separar líneas en palabras)
words = lines.select(
    explode(split(lines.value, " ")).alias("word")
)

# 4. Agrupar y contar las palabras
wordCounts = words.groupBy("word").count()

# 5. Escribir el resultado en la consola
query = wordCounts.writeStream \
    .outputMode("complete") \
    .format("console") \
    .start()

query.awaitTermination()
