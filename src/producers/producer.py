import boto3
import csv
import json
import time
import random

# --- Configuration ---
FIREHOSE_STREAM_NAME = "nyc-taxi-firehose"
CSV_FILE = "yellow_tripdata_2016-01-sample.csv"

# Initialize Firehose client
firehose = boto3.client('firehose', region_name='us-east-1')

def send_to_firehose(record):
    response = firehose.put_record(
        DeliveryStreamName=FIREHOSE_STREAM_NAME,
        Record={'Data': (json.dumps(record) + "\n").encode('utf-8')}
    )
    return response

def simulate_streaming():
    with open(CSV_FILE, mode='r') as f:
        reader = csv.DictReader(f)
        for row in reader:
            # Clean up and prepare the message
            record = {
                "vendor_id": row.get("VendorID"),
                "pickup_datetime": row.get("tpep_pickup_datetime"),
                "dropoff_datetime": row.get("tpep_dropoff_datetime"),
                "passenger_count": int(row.get("passenger_count") or 0),
                "trip_distance": float(row.get("trip_distance") or 0),
                "fare_amount": float(row.get("fare_amount") or 0),
                "payment_type": row.get("payment_type")
            }
            # Send the record
            send_to_firehose(record)

            print(f"Sent record: {record['pickup_datetime']}")
            # simulate real-time by pausing a bit
            time.sleep(random.uniform(0.2, 0.8))

if __name__ == "__main__":
    print(f"Starting Kinesis producer for stream: {FIREHOSE_STREAM_NAME}")
    simulate_streaming()
