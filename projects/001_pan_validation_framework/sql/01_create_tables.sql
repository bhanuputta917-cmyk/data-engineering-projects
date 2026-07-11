-- =====================================================
-- Project : PAN Validation Framework
-- Story   : PAN-101
-- File    : 01_create_tables.sql
-- Author  : Bhanu
-- =====================================================

CREATE SCHEMA IF NOT EXISTS pan_validation;

CREATE SEQUENCE IF NOT EXISTS pan_validation.batch_id_seq
START WITH 1001
INCREMENT BY 1;

CREATE TABLE IF NOT EXISTS pan_validation.bronze_customer
(
	bronze_id BIGSERIAL PRIMARY KEY,
	batch_id BIGINT,
	customer_id BIGINT,
	customer_name VARCHAR(100),
	date_of_birth DATE,
	gender VARCHAR(10),
	pan_number VARCHAR(20),
	email VARCHAR(255),
	mobile_number VARCHAR(20),
	address VARCHAR(255),
	city VARCHAR(100),
	state VARCHAR(100),
	pincode VARCHAR (10),
	source_system VARCHAR(50),
	source_file_name VARCHAR(255),
	load_timestamp TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP

	);
	
	COMMENT ON TABLE pan_validation.bronze_customer
IS 'Stores raw customer data ingested from source CSV files.'; 



CREATE TABLE IF NOT EXISTS pan_validation.silver_customer
(
    silver_id BIGSERIAL PRIMARY KEY,
    bronze_id BIGINT,
    batch_id BIGINT,
    customer_id BIGINT,
    customer_name VARCHAR(100),
    date_of_birth DATE,
    gender VARCHAR(10),
    pan_number VARCHAR(20),
    email VARCHAR(255),
    mobile_number VARCHAR(20),
    address VARCHAR(255),
    city VARCHAR(100),
    state VARCHAR(100),
    pincode VARCHAR(10),
    source_system VARCHAR(50),
    source_file_name VARCHAR(255),
    load_timestamp TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
	CONSTRAINT fk_silver_bronze
        FOREIGN KEY (bronze_id)
        REFERENCES pan_validation.bronze_customer(bronze_id)
);


COMMENT ON TABLE pan_validation.silver_customer
IS 'Stores validated and standardized customer records.';


CREATE TABLE IF NOT exists pan_validation.error_customer
(
error_id BIGSERIAL PRIMARY KEY,
	bronze_id BIGINT,
	batch_id BIGINT,
	customer_id BIGINT,
	customer_name VARCHAR(100),
	date_of_birth DATE,
	gender VARCHAR(10),
	pan_number VARCHAR(20),
	email VARCHAR(255),
	mobile_number VARCHAR(20),
	address VARCHAR(255),
	city VARCHAR(100),
	state VARCHAR(100),
	pincode VARCHAR (10),
	source_system VARCHAR(50),
	source_file_name VARCHAR(255),
	error_code VARCHAR(100),
	error_message VARCHAR(500),
	rejected_timestamp TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
CONSTRAINT fk_error_bronze
        FOREIGN KEY (bronze_id)
        REFERENCES pan_validation.bronze_customer(bronze_id)

);

COMMENT ON TABLE pan_validation.error_customer
IS 'Stores rejected customer records along with validation errors.';


create table if not exists pan_validation.audit_log
(
	audit_id BIGSERIAL primary key,
	batch_id bigint,
	job_name VARCHAR(100),
	source_file_name VARCHAR(255),
	target_table VARCHAR(100),
	records_read INTEGER,
	records_loaded INTEGER,
	records_rejected INTEGER,
	job_start_time TIMESTAMPTZ,
	job_end_time TIMESTAMPTZ,
	job_status VARCHAR(20),
	error_message VARCHAR(500),
	created_timestamp TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
	CONSTRAINT uq_batch_job unique(batch_id,job_name),
	constraint chk_job_status check (job_status in ('SUCCESS', 'FAILED', 'PARTIAL_SUCCESS'))
	
)


COMMENT ON TABLE pan_validation.audit_log
IS 'Stores audit information for each ETL job execution.';




