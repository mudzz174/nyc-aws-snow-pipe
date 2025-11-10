import sys
from pyspark.context import SparkContext
from awsglue.context import GlueContext
from awsglue.job import Job
from awsglue.utils import getResolvedOptions
from pyspark.sql.functions import col, unix_timestamp, round
from pyspark.sql.types import DoubleType, IntegerType, StringType, TimestampType

# Parameters
args = getResolvedOptions(sys.argv, ['JOB_NAME'])
sc = SparkContext()
glueContext = GlueContext(sc)
spark = glueContext.spark_session
job = Job(glueContext)
job.init(args['JOB_NAME'], args)

# --- S3 paths ---
bronze_path = "s3://nyc-taxi-bronze-stream/"
silver_path = "s3://nyc-taxi-silver/"

# --- Read raw JSON data from Bronze layer ---
df_raw = spark.read.json(bronze_path)

# --- Data cleaning and type casting ---
df_clean = (
    df_raw
    .withColumn("vendor_id", col("vendor_id").cast(StringType()))
    .withColumn("pickup_datetime", col("pickup_datetime").cast(TimestampType()))
    .withColumn("dropoff_datetime", col("dropoff_datetime").cast(TimestampType()))
    .withColumn("passenger_count", col("passenger_count").cast(IntegerType()))
    .withColumn("trip_distance", col("trip_distance").cast(DoubleType()))
    .withColumn("fare_amount", col("fare_amount").cast(DoubleType()))
    .withColumn("payment_type", col("payment_type").cast(StringType()))
)

# --- Derived metrics ---
df_transformed = df_clean.withColumn(
    "trip_duration_minutes",
    round((unix_timestamp(col("dropoff_datetime")) - unix_timestamp(col("pickup_datetime"))) / 60, 2)
)

# --- Drop invalid trips ---
df_final = df_transformed.filter(
    (col("trip_distance") > 0) &
    (col("fare_amount") > 0) &
    (col("trip_duration_minutes") > 0)
)

# --- Write to Silver layer in Parquet format ---
df_final.write.mode("overwrite").parquet(silver_path)

job.commit()
