create database if not exists churn_projetc;
use churn_project;
drop table churn_full_data;
CREATE TABLE IF NOT EXISTS churn_data (
    CustomerID VARCHAR(50),
    Count INT,
    Country VARCHAR(50),
    State VARCHAR(50),
    City VARCHAR(50),
    ZipCode INT,
    LatLong VARCHAR(50),
    Latitude FLOAT,
    Longitude FLOAT,
    Gender VARCHAR(10),
    SeniorCitizen VARCHAR(10),
    Partner VARCHAR(10),
    Dependents VARCHAR(10),
    TenureMonths INT,
    PhoneService VARCHAR(10),
    MultipleLines VARCHAR(20),
    InternetService VARCHAR(20),
    OnlineSecurity VARCHAR(20),
    OnlineBackup VARCHAR(20),
    DeviceProtection VARCHAR(20),
    TechSupport VARCHAR(20),
    StreamingTV VARCHAR(20),
    StreamingMovies VARCHAR(20),
    Contract VARCHAR(20),
    PaperlessBilling VARCHAR(10),
    PaymentMethod VARCHAR(50),
    MonthlyCharges FLOAT,
    TotalCharges FLOAT,
    ChurnLabel VARCHAR(10),
    ChurnValue INT,
    ChurnScore INT,
    CLTV INT,
    ChurnReason VARCHAR(255)
);

LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/Telco_customer_churn.csv'
INTO TABLE churn_data
FIELDS TERMINATED BY ','
OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(
    CustomerID,
    Count,
    Country,
    State,
    City,
    ZipCode,
    LatLong,
    Latitude,
    Longitude,
    Gender,
    SeniorCitizen,
    Partner,
    Dependents,
    TenureMonths,
    PhoneService,
    MultipleLines,
    InternetService,
    OnlineSecurity,
    OnlineBackup,
    DeviceProtection,
    TechSupport,
    StreamingTV,
    StreamingMovies,
    Contract,
    PaperlessBilling,
    PaymentMethod,
    MonthlyCharges,
    @TotalCharges,
    ChurnLabel,
    ChurnValue,
    ChurnScore,
    CLTV,
    ChurnReason
)
SET 
    TotalCharges = NULLIF(TRIM(@TotalCharges), '');
    
select * from churn_data;