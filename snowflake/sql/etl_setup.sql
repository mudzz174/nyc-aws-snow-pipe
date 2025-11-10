CREATE OR REPLACE DATABASE nyc_taxi_demo;
USE DATABASE nyc_taxi_demo;
CREATE OR REPLACE SCHEMA raw;
CREATE OR REPLACE SCHEMA silver;
CREATE OR REPLACE SCHEMA gold;

USE ROLE ACCOUNTADMIN;

CREATE OR REPLACE STORAGE INTEGRATION my_s3_integration
  TYPE = EXTERNAL_STAGE
  STORAGE_PROVIDER = S3
  ENABLED = TRUE
  STORAGE_AWS_ROLE_ARN = 'arn:aws:iam::384308066472:role/snowflake-s3-access-role'
  STORAGE_ALLOWED_LOCATIONS = ('s3://etl-nyc-pipe-bronze/');

DESC INTEGRATION my_s3_integration;

CREATE OR REPLACE STAGE s3_bronze
  URL='s3://etl-nyc-pipe-bronze/'
  STORAGE_INTEGRATION = my_s3_integration
  FILE_FORMAT = (TYPE = 'CSV' FIELD_OPTIONALLY_ENCLOSED_BY='"' SKIP_HEADER=1);

LIST @s3_bronze;

CREATE OR REPLACE TABLE raw.bronze_yellow_raw (
  VendorID STRING,
  tpep_pickup_datetime TIMESTAMP_NTZ,
  tpep_dropoff_datetime TIMESTAMP_NTZ,
  passenger_count NUMBER,
  trip_distance FLOAT,
  pickup_longitude STRING,
  pickup_latitude STRING,
  RatecodeID STRING,
  store_and_fwd_flag STRING,
  dropoff_longitude STRING,
  dropoff_latitude STRING,
  payment_type STRING,
  fare_amount FLOAT,
  extra FLOAT,
  mta_tax FLOAT,
  tip_amount FLOAT,
  tolls_amount FLOAT,
  improvement_surcharge FLOAT,
  total_amount FLOAT
);

COPY INTO raw.bronze_yellow_raw
FROM @s3_bronze
FILE_FORMAT = (TYPE='CSV' FIELD_OPTIONALLY_ENCLOSED_BY='"' SKIP_HEADER=1)
PATTERN='.*yellow_tripdata_2016-01-sample.csv';

SELECT COUNT(*) FROM raw.bronze_yellow_raw;
SELECT * FROM raw.bronze_yellow_raw LIMIT 5;

USE ROLE USERADMIN;

SELECT * FROM RAW.BRONZE_YELLOW_RAW limit 100;

CREATE DATABASE tasty_bytes_dbt_db;
CREATE SCHEMA tasty_bytes_dbt_db.integrations;
CREATE SCHEMA tasty_bytes_dbt_db.dev;
CREATE SCHEMA tasty_bytes_dbt_db.prod;

CREATE OR REPLACE API INTEGRATION tb_dbt_git_api_integration
  API_PROVIDER = git_https_api
  API_ALLOWED_PREFIXES = ('https://github.com/mudzz174')
  -- Comment out the following line if your forked repository is public
  -- ALLOWED_AUTHENTICATION_SECRETS = (tasty_bytes_dbt_db.integrations.tb_dbt_git_secret)
  ENABLED = TRUE;

-- Create NETWORK RULE for external access integration

CREATE OR REPLACE NETWORK RULE dbt_network_rule
  MODE = EGRESS
  TYPE = HOST_PORT
  -- Minimal URL allowlist that is required for dbt deps
  VALUE_LIST = (
    'hub.getdbt.com',
    'codeload.github.com'
    );

-- Create EXTERNAL ACCESS INTEGRATION for dbt access to external dbt package locations

CREATE OR REPLACE EXTERNAL ACCESS INTEGRATION dbt_ext_access
  ALLOWED_NETWORK_RULES = (dbt_network_rule)
  ENABLED = TRUE;

GRANT USAGE ON DATABASE NYC_TAXI_DEMO TO ROLE ACCOUNTADMIN;
GRANT USAGE ON SCHEMA NYC_TAXI_DEMO.SILVER TO ROLE ACCOUNTADMIN;
GRANT USAGE ON SCHEMA NYC_TAXI_DEMO.GOLD TO ROLE ACCOUNTADMIN;
GRANT SELECT ON ALL TABLES IN SCHEMA NYC_TAXI_DEMO.SILVER TO ROLE ACCOUNTADMIN;

SHOW GRANTS ON DATABASE NYC_TAXI_DEMO;

DROP SCHEMA SILVER_SILVER;

SELECT * FROM SILVER_CLEANED LIMIT 100;