# Some things to try

Run 
 * `make docker-images`
 * `make credentials` - select `dev` and `infrastructure`
 * `make run`
 * In a new terminal `make sql-client`

Look at the flink admin dashboard
`http://localhost:8082`


### Useful configs in SQL - feel free to play
```
    SET 'execution.runtime-mode' = 'streaming'; -- execution mode either 'batch' or 'streaming'
    SET 'sql-client.execution.result-mode' = 'table'; -- available values: 'table', 'changelog' and 'tableau'
    SET 'sql-client.execution.max-table-result.rows' = '10000'; -- optional: maximum number of maintained rows
    SET 'parallelism.default' = '2'; -- optional: Flink's parallelism (1 by default)
    SET 'pipeline.auto-watermark-interval' = '200'; --optional: interval for periodic watermarks
    SET 'pipeline.max-parallelism' = '10'; -- optional: Flink's maximum parallelism
    SET 'table.exec.state.ttl' = '1000'; -- optional: table program's idle state time
    SET 'restart-strategy.type' = 'fixed-delay';
```

### Read a kafka stream
```
-- Set up a 
CREATE TABLE `SpSqsPayouts` (
       `data` STRING,
       schema ROW(`type` STRING, optional BOOLEAN),
       payload STRING,
       `ts` TIMESTAMP_LTZ(3) METADATA FROM 'timestamp'
) WITH (
    'connector' = 'kafka',
    'topic' = 'sp-sqs-payouts',
    'properties.bootstrap.servers' = 'b-2.agoramskdev.afv0ib.c1.kafka.eu-west-1.amazonaws.com:9098,b-1.agoramskdev.afv0ib.c1.kafka.eu-west-1.amazonaws.com:9098,b-3.agoramskdev.afv0ib.c1.kafka.eu-west-1.amazonaws.com:9098',
    'properties.security.protocol' = 'SASL_SSL',
    'properties.sasl.mechanism' = 'AWS_MSK_IAM',
    'properties.sasl.jaas.config' = 'software.amazon.msk.auth.iam.IAMLoginModule required;',
    'properties.sasl.client.callback.handler.class' = 'software.amazon.msk.auth.iam.IAMClientCallbackHandler',
    'properties.group.id' = 'testGroup11',
    'scan.startup.mode' = 'earliest-offset',
    'format' = 'json'
);

-- Unpack the payout string to get something useable

CREATE VIEW `SpSqsPayoutsUnpacked`  AS
SELECT `ts` as `ts`,
       JSON_VALUE(payload, '$.payout_id') as payout_id,
       JSON_VALUE(payload, '$.payout_initiated_at') as payout_initiated_at,
       JSON_VALUE(payload, '$.payout_type') as payout_type,
       JSON_VALUE(payload, '$.sender.entity_id') as sender_entity_id,
       JSON_VALUE(payload, '$.occurred_at') as occurred_at
FROM `SpSqsPayouts`;

-- Run a streaming query

SELECT count(1) as payouts, payout_type from `SpSqsPayoutsUnpacked` group by payout_type;
```

### Read from S3

```
CREATE TABLE DatahubLogs (
     log STRING,
     `file.path` STRING NOT NULL METADATA
) WITH (
      'connector' = 'filesystem',
      'path' = 's3a://cko-dp-datahub-access-logs/frontend/AWSLogs/851429951072/elasticloadbalancing/eu-west-1/2023/',
      'format' = 'raw'
);
```

### Generate data and write it to kafka

```
CREATE TABLE Records (
     order_number BIGINT,
     price        DECIMAL(32,2),
     buyer        ROW<first_name STRING, last_name STRING>,
     `ts` TIMESTAMP_LTZ(3) METADATA FROM 'timestamp',
     `source` STRING,
     event_time   TIMESTAMP_LTZ(3)
) WITH (
      'connector' = 'kafka',
      'topic' = 'test-topic-proxy-load',
      'properties.bootstrap.servers' = 'b-2.agoramskdev.afv0ib.c1.kafka.eu-west-1.amazonaws.com:9098,b-1.agoramskdev.afv0ib.c1.kafka.eu-west-1.amazonaws.com:9098,b-3.agoramskdev.afv0ib.c1.kafka.eu-west-1.amazonaws.com:9098',
      'properties.security.protocol' = 'SASL_SSL',
      'properties.sasl.mechanism' = 'AWS_MSK_IAM',
      'properties.sasl.jaas.config' = 'software.amazon.msk.auth.iam.IAMLoginModule required;',
      'properties.sasl.client.callback.handler.class' = 'software.amazon.msk.auth.iam.IAMClientCallbackHandler',
      'properties.group.id' = 'testGroup1',
      'scan.startup.mode' = 'earliest-offset',
      'format' = 'json'
);

-- create a bounded mock table
CREATE TEMPORARY TABLE GenerateRecords (
    order_number BIGINT,
    price        DECIMAL(32,2),
    buyer        ROW<first_name STRING, last_name STRING>,
    event_time   TIMESTAMP_LTZ(3)
)
WITH (
    'connector' = 'datagen',
    'number-of-rows' = '800000'
);

INSERT INTO Records (order_number, price, buyer, event_time, `source`) SELECT order_number, price, buyer, event_time, 'direct' as `source` from GenerateRecords;


```

### Create an Iceberg Catalog

```
CREATE CATALOG cdp_landing 
WITH ('type'='iceberg',  
    'warehouse'='s3://cdp-landing-dev/data/',  
    'catalog-impl'='org.apache.iceberg.aws.glue.GlueCatalog',  
    'io-impl'='org.apache.iceberg.aws.s3.S3FileIO',   
    'http-client.type'='apache'  
    );

use catalog cdp_landing;
```

### Create an Iceberg table

```
CREATE TABLE IF NOT EXISTS cdp_landing.iceberg.fx_rates_snapshot ( 
                    provider STRING,
                    rate_type STRING,
                    bid_rate DOUBLE,
                    ask_rate DOUBLE,
                    base_currency STRING,
                    quote_currency STRING,
                    rate_precision INT,
                    currency_pair STRING,
                    received_at TIMESTAMP_LTZ,
                    valid_from TIMESTAMP_LTZ,
                    valid_to TIMESTAMP_LTZ,
                    partition_date STRING,
                    PRIMARY KEY(partition_date, provider, rate_type, base_currency, quote_currency) NOT ENFORCED
                ) PARTITIONED BY (partition_date, base_currency) 
                WITH ('format-version'='2', 'write.upsert.enabled'='true');
```