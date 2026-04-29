INSTALL ducklake;
INSTALL azure;
INSTALL mysql;

LOAD ducklake;
LOAD azure;
LOAD mysql;


CREATE OR REPLACE SECRET catalog_secret (
    TYPE mysql,
    HOST '80.211.209.74',
    PORT 3306,
    DATABASE ducklake1,
    USER 'duckster',
    PASSWORD ''
);

CREATE OR REPLACE SECRET storage_secret (
    TYPE azure,
    PROVIDER config, -- the default
    CONNECTION_STRING ''  -- this is the storage account access key
);

CREATE OR REPLACE SECRET ducklake_secret (
    TYPE ducklake,
    METADATA_PATH '',
    DATA_PATH 'az://ducklake1/' ,
    METADATA_PARAMETERS MAP {'TYPE': 'duckdb'}
);

ATTACH 'ducklake:ducklake_secret' AS my_ducklake (DATA_INLINING_ROW_LIMIT 10000);

USE my_ducklake;

CREATE OR REPLACE TABLE services AS
    FROM 'https://blobs.duckdb.org/nl-railway/services-2024-01.csv.gz';

CHECKPOINT;

FROM my_ducklake.services
SELECT count(*) cnt  
group by all
limit 10;

USE duck;
DETACH my_ducklake;