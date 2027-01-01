SHOW VARIABLES LIKE 'local_infile';
SHOW VARIABLES LIKE 'secure_file_priv';
SELECT @@secure_file_priv;
CREATE DATABASE dunnhumby;
USE dunnhumby;

CREATE TABLE campaign_desc (
  description VARCHAR(10), campaign INT PRIMARY KEY,
  start_day SMALLINT, end_day SMALLINT);

CREATE TABLE campaign_table (
  description VARCHAR(10), household_key INT, campaign INT);

CREATE TABLE coupon (
  coupon_upc BIGINT, product_id INT, campaign INT);

CREATE TABLE coupon_redempt (
  household_key INT, day SMALLINT, coupon_upc BIGINT, campaign INT);

CREATE TABLE hh_demographic (
  age_desc VARCHAR(10), marital_status_code CHAR(1), income_desc VARCHAR(20),
  homeowner_desc VARCHAR(30), hh_comp_desc VARCHAR(40),
  household_size_desc VARCHAR(10), kid_category_desc VARCHAR(20),
  household_key INT PRIMARY KEY);

CREATE TABLE product (
  product_id INT PRIMARY KEY, manufacturer INT, department VARCHAR(50),
  brand VARCHAR(20), commodity_desc VARCHAR(100),
  sub_commodity_desc VARCHAR(100), curr_size_of_product VARCHAR(30));

CREATE TABLE transaction_data (
  household_key INT, basket_id BIGINT, day SMALLINT, product_id INT,
  quantity INT, sales_value DECIMAL(10,2), store_id INT,
  retail_disc DECIMAL(10,2), trans_time SMALLINT, week_no SMALLINT,
  coupon_disc DECIMAL(10,2), coupon_match_disc DECIMAL(10,2));
  LOAD DATA INFILE 'C:\Users\syedu\OneDrive\Desktop\raw sql - Copy\campaign_desc.csv'
INTO TABLE campaign_desc
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES;

SELECT * FROM campaign_desc;
SELECT @@secure_file_priv;
LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/campaign_desc.csv'
INTO TABLE campaign_desc
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES;

SELECT * FROM campaign_desc;
LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/campaign_desc.csv'
INTO TABLE campaign_desc
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES;

SELECT * FROM campaign_desc;
SELECT COUNT(*) FROM campaign_desc;
LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/campaign_table.csv'
INTO TABLE campaign_table
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n' IGNORE 1 LINES;

LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/coupon.csv'
INTO TABLE coupon
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n' IGNORE 1 LINES;

LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/coupon_redempt.csv'
INTO TABLE coupon_redempt
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n' IGNORE 1 LINES;

LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/hh_demographic.csv'
INTO TABLE hh_demographic
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n' IGNORE 1 LINES;

LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/product.csv'
INTO TABLE product
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n' IGNORE 1 LINES;
SELECT COUNT(*) FROM product WHERE curr_size_of_product LIKE '%\r%';
SELECT 'campaign_desc', COUNT(*) FROM campaign_desc
UNION ALL SELECT 'campaign_table', COUNT(*) FROM campaign_table
UNION ALL SELECT 'coupon', COUNT(*) FROM coupon
UNION ALL SELECT 'coupon_redempt', COUNT(*) FROM coupon_redempt
UNION ALL SELECT 'hh_demographic', COUNT(*) FROM hh_demographic
UNION ALL SELECT 'product', COUNT(*) FROM product;
USE dunnhumby;

LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/campaign_table.csv'
INTO TABLE campaign_table
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n' IGNORE 1 LINES;

SELECT COUNT(*) FROM campaign_table;
USE dunnhumby;

LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/campaign_table.csv'
INTO TABLE campaign_table
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n' IGNORE 1 LINES;
select * from campaign_table;
SELECT COUNT(*) AS total_rows,
       MIN(day) AS first_day, MAX(day) AS last_day,
       COUNT(DISTINCT household_key) AS households,
       COUNT(DISTINCT product_id) AS products,
       ROUND(SUM(sales_value),2) AS total_sales
FROM transaction_data;
select * from transaction_data;
TRUNCATE TABLE transaction_data;
USE dunnhumby;
SELECT COUNT(*) FROM transaction_data;
LOAD DATA INFILE 'C:/ProgramData/MySQL/MySQL Server 8.0/Uploads/transaction_data.csv'
INTO TABLE transaction_data
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n' IGNORE 1 LINES;
select * from transaction_data;
USE dunnhumby;
SELECT COUNT(*) FROM transaction_data;
SELECT COUNT(*) AS total_rows,
       MIN(day) AS first_day, MAX(day) AS last_day,
       COUNT(DISTINCT household_key) AS households,
       COUNT(DISTINCT product_id) AS products,
       ROUND(SUM(sales_value),2) AS total_sales
FROM transaction_data;
CREATE INDEX idx_household ON transaction_data (household_key);
SELECT * FROM transaction_data WHERE household_key = 1;
SELECT week_no,
       ROUND(SUM(sales_value), 2)      AS total_sales,
       COUNT(DISTINCT basket_id)       AS total_bills,
       COUNT(DISTINCT household_key)   AS families_shopped
FROM transaction_data
GROUP BY week_no
ORDER BY week_no;
-- Q2: Top departments
SELECT p.department,
       ROUND(SUM(t.sales_value), 2) AS total_sales
FROM transaction_data t
JOIN product p ON t.product_id = p.product_id
GROUP BY p.department
ORDER BY total_sales DESC
LIMIT 10;
-- Q3: Top 10 families
SELECT household_key,
       ROUND(SUM(sales_value), 2) AS total_spent,
       COUNT(DISTINCT basket_id)  AS total_bills,
       ROUND(SUM(sales_value) / COUNT(DISTINCT basket_id), 2) AS avg_bill
FROM transaction_data
GROUP BY household_key
ORDER BY total_spent DESC
LIMIT 10;
CREATE INDEX idx_q3 ON transaction_data (household_key, basket_id, sales_value);
-- Q4: Shopping frequency groups
WITH family AS (
    SELECT household_key,
           COUNT(DISTINCT basket_id) AS bills,
           SUM(sales_value) AS spent
    FROM transaction_data
    GROUP BY household_key
)
SELECT CASE
           WHEN bills >= 200 THEN 'Frequent'
           WHEN bills >= 50 THEN 'Regular'
           ELSE 'Occasional'
       END AS shopper_type,
       COUNT(*) AS families,
       ROUND(AVG(bills), 1) AS avg_bills,
       ROUND(SUM(spent) / SUM(bills), 2) AS avg_bill_value,
       ROUND(SUM(spent), 2) AS total_sales
FROM family
GROUP BY shopper_type
ORDER BY total_sales DESC;
-- Q5: Slowing or stopped families
WITH last_day AS (
    SELECT MAX(day) AS d FROM transaction_data
),
family AS (
    SELECT t.household_key,
           SUM(CASE WHEN t.day > l.d - 84
                    THEN t.sales_value ELSE 0 END) AS recent,
           SUM(CASE WHEN t.day > l.d - 168 AND t.day <= l.d - 84
                    THEN t.sales_value ELSE 0 END) AS earlier
    FROM transaction_data t
    CROSS JOIN last_day l
    GROUP BY t.household_key
)
SELECT CASE
           WHEN recent = 0 AND earlier = 0 THEN 'Inactive 24+ weeks'
           WHEN recent = 0 THEN 'Stopped'
           WHEN recent < earlier * 0.5 THEN 'Slowing'
           ELSE 'Active'
       END AS status,
       COUNT(*) AS families,
       ROUND(SUM(earlier), 2) AS earlier_sales,
       ROUND(SUM(recent), 2) AS recent_sales
FROM family
GROUP BY status
ORDER BY families DESC;
-- Q6: Campaign coupon use
SELECT ct.campaign,
       COUNT(DISTINCT ct.household_key) AS families_sent,
       COUNT(DISTINCT cr.household_key) AS families_used,
       ROUND(100 * COUNT(DISTINCT cr.household_key)
             / COUNT(DISTINCT ct.household_key), 1) AS use_percent
FROM campaign_table ct
LEFT JOIN coupon_redempt cr
       ON cr.household_key = ct.household_key
      AND cr.campaign = ct.campaign
GROUP BY ct.campaign
ORDER BY use_percent DESC;
CREATE INDEX idx_q7 ON transaction_data (household_key, day, sales_value);

CREATE TABLE daily_spend AS
SELECT household_key, day, SUM(sales_value) AS spent
FROM transaction_data
GROUP BY household_key, day;

CREATE INDEX idx_daily ON daily_spend (household_key, day, spent);

SELECT c.campaign,
       ROUND(SUM(CASE WHEN t.day < c.start_day THEN t.spent ELSE 0 END), 2) AS before_sales,
       ROUND(SUM(CASE WHEN t.day >= c.start_day THEN t.spent ELSE 0 END), 2) AS during_sales
FROM campaign_desc c
JOIN campaign_table ct ON ct.campaign = c.campaign
JOIN daily_spend t
  ON t.household_key = ct.household_key
 AND t.day BETWEEN c.start_day - (c.end_day - c.start_day + 1) AND c.end_day
WHERE c.end_day <= (SELECT MAX(day) FROM daily_spend)
GROUP BY c.campaign
ORDER BY c.campaign;
CREATE TABLE daily_spend AS
SELECT household_key, day, SUM(sales_value) AS spent
FROM transaction_data
GROUP BY household_key, day;
CREATE INDEX idx_daily ON daily_spend (household_key, day, spent);
CREATE TABLE daily_spend AS
SELECT household_key, day, SUM(sales_value) AS spent
FROM transaction_data
GROUP BY household_key, day;

CREATE INDEX idx_daily ON daily_spend (household_key, day, spent);

SELECT c.campaign,
       ROUND(SUM(CASE WHEN t.day < c.start_day THEN t.spent ELSE 0 END), 2) AS before_sales,
       ROUND(SUM(CASE WHEN t.day >= c.start_day THEN t.spent ELSE 0 END), 2) AS during_sales
FROM campaign_desc c
JOIN campaign_table ct ON ct.campaign = c.campaign
JOIN daily_spend t
  ON t.household_key = ct.household_key
 AND t.day BETWEEN c.start_day - (c.end_day - c.start_day + 1) AND c.end_day
WHERE c.end_day <= (SELECT MAX(day) FROM daily_spend)
GROUP BY c.campaign
ORDER BY c.campaign;
-- Q8: Spending by age group
SELECT d.age_desc,
       COUNT(*) AS families,
       ROUND(AVG(f.spent), 2) AS avg_spent,
       ROUND(AVG(f.bills), 1) AS avg_bills
FROM hh_demographic d
JOIN (SELECT household_key,
             SUM(sales_value) AS spent,
             COUNT(DISTINCT basket_id) AS bills
      FROM transaction_data
      GROUP BY household_key) f
  ON f.household_key = d.household_key
GROUP BY d.age_desc
ORDER BY d.age_desc;
SELECT -SUM(retail_disc), -SUM(coupon_disc), -SUM(coupon_match_disc)
FROM dunnhumby.transaction_data;
SELECT d.description, COUNT(*) AS redemptions
FROM dunnhumby.coupon_redempt r
JOIN dunnhumby.campaign_desc d ON r.campaign = d.campaign
GROUP BY d.description;

