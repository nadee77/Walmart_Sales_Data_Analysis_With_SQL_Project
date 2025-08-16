-------------------------- Create database ---------------------------

CREATE DATABASE IF NOT EXISTS walmartSales;
SHOW DATABASES;

------------------------ Create table ----------------------------------

CREATE TABLE IF NOT EXISTS sales(
	invoice_id VARCHAR(30) NOT NULL PRIMARY KEY,
    branch VARCHAR(5) NOT NULL,
    city VARCHAR(30) NOT NULL,
    customer_type VARCHAR(30) NOT NULL,
    gender VARCHAR(30) NOT NULL,
    product_line VARCHAR(100) NOT NULL,
    unit_price DECIMAL(10,2) NOT NULL,
    quantity INT NOT NULL,
    tax_pct FLOAT(6,4) NOT NULL,
    total DECIMAL(12, 4) NOT NULL,
    date DATETIME NOT NULL,
    time TIME NOT NULL,
    payment VARCHAR(15) NOT NULL,
    cogs DECIMAL(10,2) NOT NULL,
    gross_margin_pct FLOAT(11,9),
    gross_income DECIMAL(12, 4),
    rating FLOAT(2, 1)
);

-------------------------------- Data cleaning -----------------------------

SELECT * FROM salesdatawalmart.sales;

SELECT time FROM salesdatawalmart.sales;

SELECT time,
(CASE 
	WHEN 'time' BETWEEN "00:00:00" AND "12:00:00" THEN "Morning"
    WHEN 'time' BETWEEN "12:01:00" AND "16:00:00" THEN "Afternoon"
    ELSE "Evening"
END
) AS time_of_day
FROM salesdatawalmart.sales;

-- ---ADD new column ------------------------------------------

ALTER TABLE salesdatawalmart.sales
ADD COLUMN time_of_day VARCHAR(20);

UPDATE salesdatawalmart.sales
SET time_of_day = (
	CASE 
		WHEN 'time' BETWEEN "00:00:00" AND "12:00:00" THEN "Morning"
		WHEN 'time' BETWEEN "12:01:00" AND "16:00:00" THEN "Afternoon"
        ELSE "Evening"
	END 
    );
 
 SELECT 
	date,
	dayname(date)
FROM salesdatawalmart.sales;

ALTER TABLE sales
ADD COLUMN day_name VARCHAR(20);

UPDATE  sales
SET day_name = DAYNAME(date);

SELECT date,
	monthname(date)
FROM salesdatawalmart.sales;

ALTER TABLE sales
	ADD COLUMN month_name VARCHAR(20);
    
UPDATE sales
	SET month_name = monthname(date);
    
    ---- ---------------------------------------------------------------------------------------------------------------------------------------
   
   ---------------------------  Exploratory Data Analysis (EDA) ---------------------------------------------------
   
 #  1.	How many unique cities does the data have?
    
    SELECT 
		DISTINCT city 
	FROM sales;
    
#2.	In which city is each branch?

SELECT distinct
	branch FROM sales;
    
SELECT 
	DISTINCT city,
    branch FROM
sales;

-- Product --
#1.	How many unique product lines does the data have?

SELECT 
	COUNT(DISTINCT 
    product_line)  AS Number_of_unique_product_lines
FROM sales;

#2.	What is the most common payment method?
#01.
 SELECT payment
FROM sales;

#02.
SELECT COUNT(
	payment) FROM sales;
    
SELECT 
	payment,
    COUNT(payment) AS count
FROM sales
GROUP BY payment
ORDER BY count DESC;

#3.	What is the most selling product line?

SELECT product_line,
		COUNT(product_line) AS count
		FROM sales
        GROUP BY product_line
        ORDER BY count DESC;
        
#04. What is the total revenue by month?

SELECT month_name , 
	   SUM(total) AS total_revenue
FROM sales
GROUP BY month_name
ORDER BY total_revenue DESC;

#05. What month had the largest COGS?

SELECT month_name,
	SUM(cogs) AS cogs
FROM sales
GROUP BY month_name
ORDER BY cogs DESC;

#06. What product line had the largest revenue?

SELECT product_line,
		SUM(total) AS revenue
FROM sales
GROUP BY product_line
ORDER BY revenue DESC;

#07. What is the city with the largest revenue?

SELECT  city,
	SUM(total) AS revenue
FROM sales
GROUP BY city
ORDER BY revenue DESC;

#08. What product line had the largest VAT?

SELECT product_line,
	AVG(tax_pct) AS VAT 
FROM sales
GROUP BY product_line
ORDER BY  VAT DESC;

#09. Fetch each product line and add a column to those product line showing "Good", "Bad". Good if its greater than average sales

ALTER TABLE sales
ADD COLUMN pl_good_or_bad VARCHAR(20);

ALTER TABLE salesdatawalmart.sales
DROP COLUMN   pl_good_or_bad;

SELECT 
		AVG(quantity)  AS AVG_sales FROM sales;
        
SELECT
	product_line,
	CASE
		WHEN AVG(quantity) > 6 THEN "Good"
        ELSE "Bad"
    END AS remark
FROM sales
GROUP BY product_line;

#10. Which branch sold more products than average product sold?

SELECT
	branch,
    SUM(quantity) AS Qnt
FROM sales
GROUP BY branch
HAVING SUM(quantity) > (SELECT AVG(quantity) FROM sales);

#11. What is the most common product line by gender?

SELECT  product_line ,
		gender,
        COUNT(gender) AS total_act
FROM sales
GROUP BY gender, product_line 
ORDER BY total_act DESC;


#12. What is the average rating of each product line
SELECT
	ROUND(AVG(rating), 2) as avg_rating,
    product_line
FROM sales
GROUP BY product_line
ORDER BY avg_rating DESC;

---------------------------------------  Sales  -------------------------------------------------------

#01. Which of the customer types brings the most revenue?
SELECT
	customer_type,
	SUM(total) AS total_revenue
FROM sales
GROUP BY customer_type
ORDER BY total_revenue;

#02. Which city has the largest tax/VAT percent?
SELECT
	city,
    ROUND(AVG(tax_pct), 2) AS avg_tax_pct
FROM sales
GROUP BY city 
ORDER BY avg_tax_pct DESC;

#03. Which customer type pays the most in VAT?
SELECT
	customer_type,
	AVG(tax_pct) AS total_tax
FROM sales
GROUP BY customer_type
ORDER BY total_tax;
	
------------------------------- Customer ----------------------

#1.	How many unique customer types does the data have?

SELECT
	DISTINCT customer_type
    FROM sales;
    
    
#2.	How many unique payment methods does the data have?

SELECT 
	DISTINCT payment
FROM sales;


#3.	What is the most common customer type?

SELECT customer_type,
COUNT(*) AS cnt
FROM sales
GROUP BY customer_type
ORDER BY  cnt DESC;


#4.	Which customer type buys the most?

SELECT
	customer_type,
    COUNT(*)
FROM sales
GROUP BY customer_type;

#5.	What is the gender of most of the customers?

SELECT gender,
COUNT(*) AS gender_cnt
FROM sales
GROUP BY gender
ORDER BY gender_cnt DESC;


#6.	What is the gender distribution per branch?

SELECT
	gender,
	COUNT(*) as gender_cnt
FROM sales
WHERE branch = "C"
GROUP BY gender
ORDER BY gender_cnt DESC;


#07. Which time of the day do customers give most ratings?
SELECT
	time_of_day,
	AVG(rating) AS avg_rating
FROM sales
GROUP BY time_of_day
ORDER BY avg_rating DESC;



#08. Which time of the day do customers give most ratings per branch?
SELECT
	time_of_day,
	AVG(rating) AS avg_rating
FROM sales
WHERE branch = "A"
GROUP BY time_of_day
ORDER BY avg_rating DESC;


#09. Which day fo the week has the best avg ratings?
SELECT
	day_name,
	AVG(rating) AS avg_rating
FROM sales
GROUP BY day_name 
ORDER BY avg_rating DESC;




#10. Which day of the week has the best average ratings per branch?
SELECT 
	day_name,
	COUNT(day_name) total_sales
FROM sales
WHERE branch = "C"
GROUP BY day_name
ORDER BY total_sales DESC;







