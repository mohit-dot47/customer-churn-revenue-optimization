/*Business Goal:
Reduce customer churn and increase revenue retention

Key Questions:
1. What % of customers are churning?
2. Which customers are churning?
3. Why are they churning?
4. How much revenue is lost?
5. What actions can reduce churn?*/

select count(*) from churn_data;
select * from churn_data limit 10;

-- data cleaning
select count(*) from churn_data 
where Totalcharges is null or Totalcharges =" "; -- get missing values now fix them 

SET SQL_SAFE_UPDATES = 0;

update churn_data
set Totalcharges = 0 
where (Totalcharges is null or Totalcharges = " ")
and TenureMonths = 0; -- if total charges is blank might be the chances of new customer so there tenure must be 0

ALTER TABLE churn_data
MODIFY TotalCharges FLOAT; -- as there were blank or spaces so the data type can be str so we modify it 

-- we see the tenure in months convert it to years 
select 
	case 
		when tenureMonths <=12 then "0-1 Years"
        when tenureMonths <=24 then "1-2 Years"
        when tenureMonths <=48 then "2-3 Years"
        else "4+ Years"
	end as tenure_groups,
count(*)
from churn_data
group by tenure_groups;

-- churn Rate
select count(*) as Total_customer,
sum(case when churnLabel ="Yes" then 1 else 0 end) as churned,
round(sum(case when churnLabel ="Yes" then 1 else 0 end)*100.0/count(*),2) as churn_rate
from churn_data; 

-- Revenue Lost
select 
round(sum(MonthlyCharges),2) as Total_revenue,
round(sum(case when churnLabel = "Yes" then MonthlyCharges else 0 end),2) as Lost_revenue
from churn_data;

-- CLTV loss(cusomer lifetime value)
select
sum(CLTV) AS TOTAL_CLTV,
SUM(CASE WHEN ChurnLabel = "Yes" then CLTV else 0 end) as Lost_CLTV
from churn_data;

-- Churn location Analysis
select 
City,
round(sum(case when ChurnLabel= "Yes" then 1 else 0 end)*100.0/count(*),2) as Churn_rate
from churn_data
group by city
order by Churn_rate desc; -- Some cities have higher churn concentration ( we should target those cities with offers,better service,local campaigns

-- Churn by contract
select 
Contract,
count(*) as Total_customer,
sum(case when ChurnLabel = "Yes" then 1 else 0 end) as Churned,
round(sum(case when ChurnLabel = "Yes" then 1 else 0 end)*100.0/count(*),2) as Churn_rate
from churn_data
group by Contract
order by churn_rate desc;

-- Which contract type losing most revenue?
SELECT Contract,
  round(SUM(CASE WHEN ChurnLabel='Yes' THEN MonthlyCharges ELSE 0 END),2) as lost_revenue,
  COUNT(CASE WHEN ChurnLabel='Yes' THEN 1 END) as churned_customers
FROM churn_data GROUP BY Contract
order by churned_customers desc;  /*Customers with short-term commitment are more likely to leave. 
											we should push users to annuals plans or Discounts for long-term contracts*/

-- Churn by Tenure
select 
	case 
		when tenureMonths <=12 then "0-1 Years"
        when tenureMonths <=24 then "1-2 Years"
        when tenureMonths <=48 then "2-3 Years"
        else "4+ Years"
	end as tenure_groups,
COUNT(*) AS total_customers,
ROUND(100 * SUM(CASE WHEN ChurnLabel='Yes' THEN 1 ELSE 0 END)/COUNT(*),2) AS churn_rate
FROM churn_data
GROUP BY tenure_groups
ORDER BY churn_rate DESC; /* New customers churn the most (First 12 months = danger zone) 
							we should improve onboarding experience,customer experience and ealry engagement*/

-- HIGH VALUE CUSTOMER CHURN
SELECT 
CASE 
    WHEN CLTV > 5000 THEN 'High Value'
    WHEN CLTV > 2000 THEN 'Medium Value'
    ELSE 'Low Value'
END AS customer_segment,
COUNT(*) AS total_customers,
ROUND(100 * SUM(CASE WHEN ChurnLabel='Yes' THEN 1 ELSE 0 END)/COUNT(*),2) AS churn_rate
FROM churn_data
GROUP BY customer_segment
ORDER BY churn_rate DESC; -- most of the user falls in medium and high value we should both user with loyalty rewards and dedicated support

-- CHURN DRIVER ANALYSIS
SELECT 
InternetService,
TechSupport,
ROUND(100 * SUM(CASE WHEN ChurnLabel='Yes' THEN 1 ELSE 0 END)/COUNT(*),2) AS churn_rate
FROM churn_data
GROUP BY InternetService, TechSupport
ORDER BY churn_rate DESC; -- Poor service = churn driver (offering bundle plans which can include techsupport and better plans/benefits)

-- Payment method analysis
SELECT 
PaymentMethod,
ROUND(100 * SUM(CASE WHEN ChurnLabel='Yes' THEN 1 ELSE 0 END)/COUNT(*),2) AS churn_rate
FROM churn_data
GROUP BY PaymentMethod
ORDER BY churn_rate DESC; /*Manual payments = higher churn,Auto-pay = lower churn	
							should focus on auto-pay or subscription billing*/

-- Churn Reason Analysis
select 
ChurnReason,
count(*) as Total_customers
from churn_data
where ChurnLabel = "Yes"
group by ChurnReason
order by Total_customers desc; -- solid feedback to work on 
