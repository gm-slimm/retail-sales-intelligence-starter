/*
PROJECT : Retail Sales Intelligence
DATABASE: retail_intelligence 
DATASET: UCI Online Retail (2010-2011)

DESCRIPTION:
Complete SQL analysis covering data validation, data quality,
sales performance, customer analysis, product analusis, and
markets basket analysis.

PURPOSE:
To transform raw retail transaction data into auctionable 
business insights using SQL.

NOTE:
This script contails the consolidated SQL work completed for
the project
*/


USE retail_intelligence;
SHOW COLUMNS FROM retail_staging LIKE 'Revenue';
SELECT COUNT(*) AS total_rows
 FROM retail_staging; 
 
 UPDATE retail_staging
 SET Revenue = Quantity * UnitPrice
 WHERE InvoiceNo IS NOT NULL;
 
 UPDATE retail_staging
 SET Revenue = Quantity * UnitPrice;
 
 SELECT 
       COUNT(*) AS total_records,
       SUM(Revenue IS NULL) AS missing_revenue
FROM retail_staging;       

SELECT 
     SUM(Revenue) AS total_revenue,
     MIN(Revenue) AS minimum_revenue,
     MAX(Revenue) AS maximum_revenue
FROM retail_staging;     

SELECT 
      InvoiceNo,
      Quantity,
      UnitPrice,
      Revenue
FROM retail_staging
LIMIT 10;      

SELECT 
      TransactionType,
      COUNT(*) AS total_records,
      SUM(Revenue) AS total_revenue
FROM retail_staging
GROUP BY TransactionType;      

DESCRIBE retail_staging;

DESCRIBE retail_transactions;
SELECT COUNT(*) AS total_records
FROM retail_transactions;

ALTER TABLE retail_transactions
MODIFY Revenue DECIMAL(20,2);

TRUNCATE TABLE retail_transactions;

SELECT COUNT(*) AS total_records
FROM retail_transactions;

INSERT INTO retail_transactions(
            InvoiceNo,
            StockCode,
            Description,
            Quantity,
            InvoiceDate,
            UnitPrice,
            CustomerID,
            Country,
            Revenue,
            InvoiceYear,
            InvoiceMonth,
            InvoiceDay,
            InvoiceHour,
            InvoiceDayName,
            IsCancellation,
            IsNegativeQuantity,
            TransactionType
)
SELECT
      InvoiceNo,
      StockCode,
      Description,
      Quantity,
      InvoiceDate,
      UnitPrice,
      CAST(NULLIF(CustomerID, '') AS UNSIGNED),
      Country,
      Revenue,
      InvoiceYear,
      InvoiceMonth,
      InvoiceDay,
      InvoiceHour,
      InvoiceDayName,
      IsCancellation,
      IsNegativeQuantity,
      TransactionType
FROM retail_staging;      
      

USE retail_intelligence;
SELECT COUNT(*) AS total_revenue
FROM retail_transactions;

SELECT COUNT(*) AS total_revenue
FROM retail_staging;

SELECT 
      TransactionType,
      COUNT(*) AS total_records,
      SUM(Revenue) AS total_revenue
FROM retail_transactions
GROUP BY TransactionType;      

SELECT 
      COUNT(*) AS total_records,
      COUNT(DISTINCT TransactionID) AS unique_ids,
      COUNT(CustomerID) AS records_with_customer_id,
      SUM(Revenue IS NULL) AS missing_revenue
FROM retail_transactions;      

select @@SQL_SAFE_UPDATES;

 ### UNDERSTANDING OUR BUSINESS DATA
 # How much revenue did the business generate from standard transactions?

USE  retail_intelligence;
 
 SELECT
       SUM(Revenue) AS total_sales_revenue
FROM retail_transactions
WHERE TransactionType = 'Standard Transaction';       
 
 #MONTHLY SALES PERFORMANCE
 # Which month generated the highest revenue
 
 SELECT
       InvoiceYear,
       InvoiceMonth,
       SUM(Revenue) AS monthly_revenue
FROM retail_transactions
WHERE TransactionType = 'Standard Transaction'
GROUP BY 
       InvoiceYear,
       InvoiceMonth
ORDER BY 
      monthly_revenue DESC
LIMIT 3;      
       
 ##INTRODUCING COUNT()
 # How many transactions occurred in each month?
 
 SELECT
      InvoiceYear,
      InvoiceMonth,
      COUNT(*) AS transaction_records
FROM retail_transactions
WHERE TransactionType = 'Standard Transaction'
GROUP BY 
	   InvoiceYear,
       InvoiceMonth
ORDER BY transaction_records DESC;       
 
 ##COUNT(DISTINCT)
 #BUSINESS QUESTION- Did November generate more revenue bcoz it had more orders or bcoz each order was worth more
SELECT
     InvoiceYear,
     InvoiceMonth,
     COUNT(*) AS transaction_records,
     COUNT(DISTINCT InvoiceNo) AS total_invoices,
     SUM(Revenue) AS monthly_revenue
FROM retail_transactions
WHERE TransactionType = 'Standard Transaction'
GROUP BY 
      InvoiceYear,
      InvoiceMonth
ORDER BY monthly_revenue DESC
LIMIT 5;      

##AVERAGE ORDER VALUE(AOV)
#TELLS US HOW MUCH REVENUE THE BUSINESS GENERATED PER INVOICE, ON AVERAGE

SELECT
      InvoiceYear,
      InvoiceMonth,
      SUM(Revenue) AS monthly_revenue,
      COUNT(DISTINCT InvoiceNo) total_invoices,
      ROUND(
           SUM(Revenue)/COUNT(DISTINCT InvoiceNo), 2
      ) AS average_order_value
FROM retail_transactions
WHERE TransactionType = 'Standard Transaction'
GROUP BY 
       InvoiceYear,
       InvoiceMonth
ORDER BY monthly_revenue DESC
LIMIT 5;       
 
##WHAT IS THE AVERAGE UNIT PRICE OF PRODUCTS IN STANDARD TRANSACTIONS
SELECT 
      ROUND(AVG(UnitPrice),2) AS average_unit_price
FROM retail_transactions
WHERE TransactionType = 'Standard Transaction';      
 
 ##MIN() and MAX()
 ##BUSINESS QUSTN- What is the cheapest and most expensive unit price in our standard transactions?
 
 SELECT 
       MIN(UnitPrice) AS lowest_unit_price,
       MAX(UnitPrice) AS highest_unit_price,
       AVG(UnitPrice) AS average_unite_price
FROM retail_transactions
WHERE TransactionType = 'Standard Transaction';       
 
 ##INVESTIGATING ANOMALOUS VALUES
 SELECT
       InvoiceNo,
       StockCode,
       Description,
       Quantity,
       UnitPrice,
       Revenue
FROM retail_transactions
WHERE UnitPrice < 0
     OR UnitPrice > 1000
ORDER BY UnitPrice;     
 
 SELECT 
       StockCode,
       Description,
       Count(*) AS total_records,
       SUM(Revenue) AS total_revenue
FROM retail_transactions
WHERE StockCode IN(
      'B', 'DOT', 'M', 'AMAZONFEE', 'POST', 'CRUK', 'BANK CHARGES'
)       
GROUP BY
       StockCode,
       Description
ORDER BY total_revenue DESC;       

## Distingushing ordinary merchandise sales from postage, fees and accounting adjustments without throwing away useful data 
SELECT
      InvoiceNo,
      StockCode,
      Description,
      Quantity,
      UnitPrice,
      Revenue,
      TransactionType
FROM retail_transactions
WHERE StockCode = 'M'
ORDER BY Revenue ASC
LIMIT 20;      

SELECT
      TransactionType,
      COUNT(*) AS total_records,
      SUM(Quantity) AS total_quantity,
      SUM(Revenue) AS total_revenue
FROM retail_transactions
WHERE StockCode = 'M'
GROUP BY TransactionType
ORDER BY total_records DESC;      

##Are the cancellations linked to original transactions??
SELECT
      InvoiceNo,
      COUNT(*) AS total_records,
      SUM(Revenue) AS invoice_revenue
FROM retail_transactions
WHERE StockCode = 'M'
GROUP BY InvoiceNo
HAVING COUNT(*) > 1
ORDER BY total_records DESC
LIMIT 15;      

SELECT
      InvoiceNo,
      StockCode,
      Description,
      Quantity,
      UnitPrice,
      Revenue
FROM retail_transactions
WHERE InvoiceNo IN ('548813', 'C548830' )
ORDER BY InvoiceNo, UnitPrice;    

## SQL SELF JOINS
#- Will be used to investigate whether original Manual invoices can be systematically matched with their cancellation invoices
#A Self-join is when you join a table to itself

SELECT 
       original.InvoiceNo AS original_invoice,
       cancellation.InvoiceNo AS cancellation_invoice,
       original.UnitPrice AS original_price,
       cancellation.UnitPrice AS cancellation_price,
       original.Quantity AS original_quantity,
       cancellation.Quantity AS cancellation_quantity
FROM retail_transactions AS original
JOIN retail_transactions AS cancellation
			ON original.StockCode = cancellation.StockCode
            AND original.UnitPrice = cancellation.UnitPrice
            AND original.Quantity = -cancellation.Quantity
WHERE original.InvoiceNo = '548813'
AND cancellation.InvoiceNo = 'C548830';            

##LEFT JOIN- Finding unmatched cancellations
#Our objective is to find Manual cancellation records that cannot find a corresponding manual transaction

SELECT 
      cancellation.InvoiceNo AS cancellation_invoice,
      cancellation.Quantity AS cancellation_quantity,
      cancellation.UnitPrice AS cancellation_price,
      cancellation.Revenue AS cancellation_revenue
FROM retail_transactions AS cancellation
LEFT JOIN retail_transactions AS original 
                               ON original.StockCode = cancellation.StockCode
                               AND original.UnitPrice = cancellation.UnitPrice
                               AND original.Quantity = -cancellation.Quantity
                               AND original.TransactionType = 'Standard Transaction'
WHERE cancellation.StockCode = 'M'
      AND cancellation.TransactionType = 'Cancellation'
      AND original.TransactionID IS NULL
LIMIT 20;      

SELECT 
      InvoiceNo,
      StockCode,
      Description,
      Quantity,
      UnitPrice,
      Revenue,
      TransactionType
FROM retail_transactions
WHERE StockCode = 'M'
      AND UnitPrice = 631.31
ORDER BY InvoiceNo;      

SELECT 
      InvoiceNo,
      StockCode,
      Description,
      Quantity,
      UnitPrice,
      Revenue,
      TransactionType
FROM retail_transactions
WHERE InvoiceNo = '537610' ;   

##Measuring matching vs unmatched cancellations
SELECT 
      COUNT(DISTINCT cancellation.TransactionID) AS total_cancellations,
      COUNT(DISTINCT CASE 
                         WHEN original.TransactionID IS NOT NULL
                                  THEN cancellation.TransactionID END) AS possible_matches,
       COUNT(DISTINCT CASE
                         WHEN original.TransactionID IS NULL
                                  THEN cancellation.TransactionID END) AS unmatched_cancellations                           
FROM retail_transactions AS cancellation
LEFT JOIN retail_transactions AS original
						      ON original.StockCode = cancellation.StockCode
								 AND original.UnitPrice = cancellation.UnitPrice
                                 AND original.Quantity = cancellation.Quantity
                                 AND original.TransactionType = 'Standard Transaction'
WHERE cancellation.StockCode = 'M'
      AND cancellation.TransactionType = 'Cancellation';
      
SELECT
      TransactionID,
      InvoiceNo,
      StockCode,
      Quantity,
      UnitPrice,
      TransactionType
FROM retail_transactions
WHERE InvoiceNo IN ('548813', 'C548830')
ORDER BY InvoiceNo, UnitPrice;      

SELECT 
     cancellation.TransactionID AS cancellation_id,
     original.TransactionID AS original_id,
     cancellation.InvoiceNo AS cancellation_invoice,
     original.InvoiceNo AS original_invoice,
     cancellation.UnitPrice, cancellation.Quantity, original.Quantity AS original_quantity
FROM retail_transactions AS cancellation 
LEFT JOIN retail_transactions AS original
         ON original.StockCode = cancellation.StockCode
         AND original.UnitPrice = cancellation.UnitPrice
         AND original.Quantity = -cancellation.Quantity
         AND original.TransactionType = 'Standard Transaction'
WHERE cancellation.InvoiceNo = 'C548830';         

SELECT
     COUNT(DISTINCT c.TransactionID) AS total_cancellations,
     COUNT(DISTINCT o.TransactionID) AS matched_original_lines,
     COUNT(DISTINCT CASE
                        WHEN o.TransactionID IS NOT NULL
                               THEN c.TransactionID END) AS matched_cancellation_lines
FROM retail_transactions AS c
LEFT JOIN retail_transactions AS o
        ON o.StockCode = c.StockCode
        AND o.UnitPrice = c.UnitPrice
        AND o.Quantity = -c.Quantity
        AND o.TransactionType = 'Standard Transaction'
WHERE c.StockCode = 'M'
     AND c.TransactionType = 'Cancellation';        

## FIND AMBIGUOUS MATCHES
SELECT 
     c.TransactionID AS cancellaton_id,
     c.InvoiceNo AS cancellation_invoice,
     c.UnitPrice,
     c.Quantity,
     COUNT(DISTINCT o.TransactionID) AS candidate_originals
     FROM retail_transactions AS c
     JOIN retail_transactions AS o
          ON o.StockCode = c.StockCode
          AND o.UnitPrice = c.UnitPrice
          AND o.TransactionType = 'Standard Transaction'
WHERE c.StockCode = 'M'
     AND c.TransactionType = 'Cancellation'
GROUP BY 
      c.TransactionID,
      c.InvoiceNo,
      c.UnitPrice,
      c.Quantity
HAVING COUNT(DISTINCT O.TransactionID) > 1
ORDER BY candidate_originals DESC
LIMIT 20;      
     
## Transaction Dates
SELECT 
      c.InvoiceNo AS cancellation_invoice,
      c.InvoiceDate AS cancellation_date,
      o.InvoiceNo AS possible_original_invoice,
      o.InvoiceDate AS original_date,
      o.Quantity AS original_quantity,
      o.UnitPrice AS unit_price
FROM retail_transactions AS c
JOIN retail_transactions AS o
      ON o.StockCode = c.StockCode
      AND o.UnitPrice = c.UnitPrice
      AND o.Quantity = c.Quantity
      AND o.TransactionType = 'Standard Transaction'
WHERE c.InvoiceNo = 'C580510'
ORDER BY o.InvoiceDate DESC;      

SELECT 
      TransactionID,
      InvoiceNo,
      InvoiceDate,
      StockCode,
      Quantity,
      UnitPrice,
      TransactionType
FROM retail_transactions
WHERE InvoiceNo = 'C580510';      

SELECT
      InvoiceNo,
      InvoiceDate,
      Quantity,
      UnitPrice,
      TransactionType
FROM retail_transactions
WHERE StockCode = 'M'
     AND Quantity = 1
     AND UnitPrice = 1.25
     AND TransactionType = 'Standard Transaction'
     AND InvoiceDate <= '2011-12-04 13:48:00'
ORDER BY InvoiceDate DESC;     

SELECT 
     InvoiceNo,
     InvoiceDate,
     StockCode,
     Description,
     Quantity,
     UnitPrice,
     Revenue
FROM retail_transactions
WHERE InvoiceNo = '579711';     


SELECT 
     InvoiceNo,
     InvoiceDate,
     StockCode,
     Description,
     Quantity,
     UnitPrice,
     Revenue
FROM retail_transactions
WHERE InvoiceNo = 'C580510';     

##comparing the invoice totals
SELECT
      InvoiceNo,
      COUNT(*) AS total_lines,
      SUM(Revenue) AS invoice_total
FROM retail_transactions 
WHERE InvoiceNo IN('579711', 'C580510')
GROUP BY InvoiceNo;      

##Classifying each cancellation line using the number of possible original lines that occurred on or before its cancellation date
SELECT
      CASE 
          WHEN candidate_count = 0 THEN 'No candidate'
          WHEN candidate_count = 1 THEN 'One candidate'
          ELSE 'Multiple candidates'
          END AS match_category,
      COUNT(*) AS cancellation_lines
FROM (
    SELECT
          c.TransactionID,
          COUNT(o.TransactionID) AS candidate_count
	 FROM retail_transactions AS c
     LEFT JOIN retail_transactions AS o
			ON o.StockCode = c.StockCode
            AND o.UnitPrice = c.UnitPrice
            AND o.Quantity = c.Quantity
            AND o.TransactionType = 'Standard Transaction'
            AND o.InvoiceDate <= c.InvoiceDate
	  WHERE c.StockCode = 'M'
            AND c.TransactionType = 'Cancellation'
	  GROUP BY c.TransactionID
      ) AS matches
      GROUP BY match_category
      ORDER BY cancellation_lines DESC;
          
SELECT 
     c.InvoiceNo AS cancellation_invoice,
     c.InvoiceDate AS cancellation_date,
     o.InvoiceNo AS original_invoice,
     o.InvoiceDate AS original_date,
     o.Quantity AS original_quantity,
     o.UnitPrice
FROM retail_transactions AS c
JOIN retail_transactions AS o
     ON o.StockCode = c.StockCode
     AND o.UnitPrice = c.UnitPrice
     AND o.TransactionType = 'Standard Transaction'
WHERE c.InvoiceNo = 'C548830'
     AND o.InvoiceDate <= c.InvoiceDate;     

 SELECT 
       COUNT(*) AS joined_rows,
       COUNT(DISTINCT c.TransactionID) AS cancellation_lines,
       COUNT(DISTINCT o.TransactionID) AS original_lines
FROM retail_transactions AS c
LEFT JOIN retail_transactions AS o
         ON o.StockCode = c.StockCode
         AND o.UnitPrice = c.UnitPrice
         AND o.Quantity = -c.Quantity
         AND o.TransactionType <= 'Standard Transaction'
         AND o.InvoiceDate <= c.InvoiceDate
WHERE c.StockCode = 'M'
      AND c.TransactionType = 'Cancellation';         
      
SELECT
      candidate_count,
      COUNT(*) AS cancellation_lines
FROM(
     SELECT
           c.TransactionID,
           COUNT(o.TransactionID) AS candidate_count
     FROM retail_transactions AS c
     LEFT JOIN retail_transactions AS o
              ON o.StockCode = c.StockCode
              AND o.UnitPrice = c.UnitPrice
              AND o.Quantity = -c.Quantity
              AND o.TransactionType = 'Standard Transaction'
              AND o.InvoiceDate <= c.InvoiceDate
      WHERE c.StockCode = 'M'
              AND c.TransactionType = 'Cancellation'
      GROUP BY c.TransactionID        
		) AS matches
GROUP BY candidate_count
ORDER BY candidate_count;        
 
 
 ## BUILD AN ANALYSIS READY DATASET
 ## Investigate high-impact StockCodes
 
 SELECT
       StockCode,
       Description,
       COUNT(*) AS total_records,
       SUM(Revenue) AS total_revenue
FROM retail_transactions
GROUP BY StockCode, Description
ORDER BY ABS(SUM(Revenue)) DESC
LIMIT 30;       


##Investigate the non-merchandise codes
SELECT
      StockCode,
      Description,
      TransactionType,
      COUNT(*) AS total_records,
      SUM(Revenue) AS total_revenue
FROM retail_transactions  
WHERE StockCode IN (
                'AMAZONFEE',
                'DOT',
                'M',
                'POST',
                'BANK CHARGES',
                'CRUK',
                'D',
                'C2',
                'PADS',
                'S'
)    
GROUP BY
        StockCode,
        Description,
        TransactionType
ORDER BY
	    StockCode,
        TransactionType;
       
SELECT 
     StockCode,
     Description,
     Quantity,
     UnitPrice,
     Revenue,
     InvoiceNo,
     InvoiceDate
FROM retail_transactions
WHERE StockCode IN ('B', 'PADS', 'D', 'S', 'C2')  
ORDER BY StockCode, InvoiceDate
LIMIT 40;

SELECT
      StockCode,
      Description,
      Quantity,
      UnitPrice,
      Revenue,
      InvoiceNo,
      InvoiceDate
FROM retail_transactions
WHERE StockCode IN ('D', 'S', 'PADS')
ORDER BY StockCode, InvoiceDate;      

#INSPECTING COMPLETE INVOICES CONTAINING THESE SPECIAL ENTRIES

SELECT
      InvoiceNo,
      StockCode,
      Description,
      Quantity,
      UnitPrice,
      Revenue
FROM retail_transactions
WHERE InvoiceNo IN (
                    '550193',
                    '561226',
                    '568158',
                    '568200',
                    '549684',
                    '572849'
)      
ORDER BY InvoiceNo, StockCode;

SELECT
      InvoiceNo,
      StockCode,
      Description,
      Quantity,
      UnitPrice,
      Revenue
FROM retail_transactions
WHERE InvoiceNo IN('549684', '572849')
ORDER BY InvoiceNo, StockCode;    

##Investigating whether there are other non-merchandise stock codes we haven't identifoed yet
SELECT
      StockCode,
      COUNT(*) AS total_records,
      SUM(Revenue) AS total_revenue
FROM retail_transactions
GROUP BY StockCode  
ORDER BY total_records DESC;    

SELECT
     StockCode,
     Description,
     COUNT(*) AS total_records,
     SUM(Revenue) AS total_revenue,
     MIN(UnitPrice) AS min_price,
     MAX(UnitPrice) AS min_price
FROM retail_transactions
GROUP BY StockCode, Description
HAVING
      StockCode REGEXP '[^0-9A-Za-z]'
      OR COUNT(*) < 10
ORDER BY total_records ASC;      

SELECT
      TransactionID,
      InvoiceNo,
      StockCode,
      Description,
      Quantity,
      UnitPrice,
      Revenue,
      InvoiceDate,
      CustomerID,
      Country,
      TransactionType
FROM retail_transactions
WHERE StockCode = '23131';      

SELECT
       Description,
       COUNT(*) AS total_records,
       SUM(Quantity) AS total_quantity,
       SUM(Revenue) AS total_revenue,
       MIN(UnitPrice) AS min_price,
       MAX(UnitPrice) AS max_price
FROM retail_transactions
WHERE StockCode = '23131'
GROUP BY Description
ORDER BY total_records DESC;       

SELECT
      TransactionID,
      InvoiceNo,
      Description,
      Quantity,
      UnitPrice,
      Revenue,
      InvoiceDate,
      CustomerID
FROM retail_transactions
WHERE StockCode = '23131'
     AND UnitPrice NOT IN (3.75, 4.15)
ORDER BY InvoiceDate;     

##next investigation: Customer 14096
SELECT 
      StockCode,
      Description,
      COUNT(*) AS total_records,
      SUM(Quantity) AS total_quantity,
      ROUND(AVG(UnitPrice), 2) AS average_price,
      MIN(UnitPrice) AS min_price,
      MAX(UnitPrice) AS max_price,
      ROUND(SUM(Revenue), 2) AS total_revenue
FROM retail_transactions
WHERE CustomerID = 14096
      AND TransactionType = 'Standard Transaction'
GROUP BY StockCode, Description
ORDER BY total_records DESC;      

SELECT 
      StockCode,
      COUNT(DISTINCT TRIM(Description)) AS description_variations,
      GROUP_CONCAT(
            DISTINCT TRIM(Description)
            SEPARATOR ' | '
      ) AS descriptions
FROM retail_staging
WHERE StockCode IS NOT NULL
      AND Description IS NOT NULL
      AND TRIM(Description) <> ''
GROUP BY StockCode
HAVING COUNT(DISTINCT
        TRIM(Description)
        ) > 1
ORDER BY description_variations DESC;        

SELECT
      StockCode,
      Description,
      InvoiceNo,
      Quantity,
      UnitPrice,
      ROUND(Quantity * UnitPrice, 2) AS Revenue,
      InvoiceDate,
      CustomerID,
      Country
FROM retail_staging
WHERE StockCode IN(
       '20713',
       '23343',
       '22719',
       '22467',
       '85123A',
       '23131',
       '22837'
) 
ORDER BY 
        StockCode,
        InvoiceDate;

SELECT 
      StockCode,
      COUNT(*) AS total_records,
      SUM(CASE
	      WHEN InvoiceNo LIKE 'C%' THEN 1 
                ELSE  0 END) AS cancellation_records,
       SUM(CASE
		   WHEN Quantity < 0 THEN 1
                ELSE 0 END) AS negative_quantity_records,
       SUM(CASE
           WHEN UnitPrice = 0 THEN 1
                ELSE 0 END) zero_price_records,
       SUM(CASE 
           WHEN Description IS NULL OR
           TRIM(Description) = '' THEN 1
           ELSE 0 END) AS blank_description_records,
       SUM(CASE
           WHEN LOWER(Description) LIKE '%wrong%'
             OR LOWER(Description) LIKE '%marked%'
             OR LOWER(Description) LIKE '%found%'
             OR LOWER(Description) LIKE '%code%'
             OR LOWER(Description) LIKE '%bar code%'
             THEN 1
             ELSE 0
           END) AS suspicious_description_records,
       ROUND(SUM(Quantity*UnitPrice), 2) AS net_revenue
FROM retail_staging
WHERE StockCode IN ('20713', '22467')
GROUP BY StockCode
ORDER BY  StockCode;       

SELECT
      StockCode,
      Description,
      InvoiceNo,
      Quantity,
      UnitPrice,
      ROUND(Quantity * UnitPrice, 2) AS Revenue,
      InvoiceDate,
      CustomerID,
      Country
FROM retail_staging
WHERE StockCode IN ('20713', '22467')
                 AND(
                    UnitPrice = 0
                    OR Description IS NULL
                    OR TRIM(Description) = ''
                    OR LOWER(Description) LIKE '%wrong%'
                    OR LOWER(Description) LIKE '%Mmarked%'
                    OR LOWER(Description) LIKE '%found%'
                    OR LOWER(Description) LIKE '%coded%'
                    OR LOWER(Description) LIKE '%bar code%'
                 )      
ORDER BY StockCode, InvoiceDate;                


SELECT 
      StockCode,
      Description,
      COUNT(*) AS total_records,
      SUM(CASE
          WHEN InvoiceNo LIKE 'C%' THEN 1 ELSE 0 END) AS cancellation_records,
	  SUM(CASE
		  WHEN UnitPrice = 0 THEN 1 ELSE 0 END) AS zero_price_records,
      SUM(Quantity) AS net_quantity,
      ROUND(SUM(Quantity * UnitPrice), 2) AS net_revenue,
      MIN(InvoiceDate) AS first_transaction,
      MAX(InvoiceDate) AS last_transaction
FROM retail_staging
WHERE StockCode IN ('23343', '22719')
GROUP BY StockCode, Description
ORDER BY StockCode, total_records DESC;   


SELECT 
      InvoiceDate, 
      InvoiceNo,
      StockCode,
	  Description,
      Quantity,
      UnitPrice,
      ROUND(Quantity * UnitPrice, 2) AS Revenue
FROM retail_staging
WHERE StockCode IN('20713', '23343', '22467', '22719')
                AND UnitPrice = 0
                AND (
                   DATE(InvoiceDate) IN(
                         '2011-03-11',
                         '2011-03-30',
                         '2011-04-26',
                         '2011-07-14',
                         '2011-10-06',
                         '2011-10-24',
                         '2011-10-26',
                         '2011-10-27'
                   )
                )
ORDER BY InvoiceDate, StockCode, InvoiceNo;

SELECT 
      DATE(InvoiceDate) AS adjustment_date,
      StockCode,
      COUNT(*) AS adjustment_records,
      SUM(Quantity) AS met_adjustment_quantity,
      GROUP_CONCAT(
            CONCAT(InvoiceNo, ': ', Quantity, ' (', Description, ')')
            ORDER BY InvoiceDate
            SEPARATOR ' | ' 
      ) AS adjusting_details
FROM retail_staging
WHERE StockCode IN ('20713', '23343', '22467', '22719')      
      AND UnitPrice = 0
      AND (
           LOWER(Description) LIKE '%wrong%'
           OR LOWER(Description) LIKE '%Mmarked%'
                    OR LOWER(Description) LIKE '%found%'
                    OR LOWER(Description) LIKE '%sold as%'
                    OR LOWER(Description) LIKE '%coded%'
                    OR LOWER(Description) LIKE '%bar code%'
                    OR LOWER(Description) LIKE '%coded%'
      )
GROUP BY DATE(InvoiceDate), StockCode
ORDER BY adjustment_date, StockCode;      

SELECT 
      DATE(InvoiceDate) AS adjustment_date,
      InvoiceNo,
      StockCode,
      Description,
      Quantity,
      UnitPrice,
      CustomerID,
      Country
FROM retail_staging
WHERE UnitPrice = 0
     AND DATE(InvoiceDate) IN(
              '2011-03-11',
              '2011-03-30',
              '2011-04-26',
              '2011-10-18'
     )      
ORDER BY InvoiceDate, InvoiceNo, StockCode;     


SELECT
    CASE
        WHEN Description IS NULL OR TRIM(Description) = ''
            THEN 'Blank description'

        WHEN LOWER(Description) LIKE '%wrong%'
          OR LOWER(Description) LIKE '%barcode%'
          OR LOWER(Description) LIKE '%coded%'
          OR LOWER(Description) LIKE '%code%'
            THEN 'Stock code / barcode correction'

        WHEN LOWER(Description) LIKE '%damage%'
          OR LOWER(Description) LIKE '%cracked%'
            THEN 'Damaged inventory'

        WHEN LOWER(Description) LIKE '%found%'
            THEN 'Stock recovery'

        WHEN LOWER(Description) LIKE '%sale error%'
          OR LOWER(Description) LIKE '%sold as%'
          OR LOWER(Description) LIKE '%sold in%'
          OR LOWER(Description) LIKE '%set?%'
            THEN 'Sales / packaging correction'

        ELSE 'Other / requires investigation'
    END AS adjustment_category,

    COUNT(*) AS total_records,
    COUNT(DISTINCT StockCode) AS affected_stock_codes,
    SUM(Quantity) AS net_quantity,
    ROUND(SUM(Quantity * UnitPrice), 2) AS net_revenue

FROM retail_staging
WHERE UnitPrice = 0
GROUP BY adjustment_category
ORDER BY total_records DESC;

SELECT
      Description,
	  COUNT(*) AS total_records,
      COUNT(DISTINCT StockCode) AS affected_stock_codes,
      SUM(Quantity) AS net_quantity,
      MIN(InvoiceDate) AS first_occurrence,
      MAX(InvoiceDate) AS last_occurrence
FROM retail_staging
WHERE UnitPrice = 0
      AND Description IS NOT NULL
      AND TRIM(Description) <> ''
      AND LOWER(Description) NOT LIKE '%wrong%'
      AND LOWER(Description) NOT LIKE '%bar code%'
      AND LOWER(Description) NOT LIKE '%coded%'
      AND LOWER(Description) NOT LIKE '%code%'
      AND LOWER(Description) NOT LIKE '%damage%'
      AND LOWER(Description) NOT LIKE '%cracked%'
      AND LOWER(Description) NOT LIKE '%found%'
      AND LOWER(Description) NOT LIKE '%sale error%'
      AND LOWER(Description) NOT LIKE '%sold as%'
      AND LOWER(Description) NOT LIKE '%sold in%'
      AND LOWER(Description) NOT LIKE '%set?%'
GROUP BY Description 
ORDER BY total_records DESC
LIMIT 50;      

SELECT
     InvoiceDate,
     InvoiceNo,
     StockCode,
     Description,
     Quantity,
     UnitPrice,
     CustomerID,
     Country
FROM retail_staging
WHERE UnitPrice = 0
     AND(
         LOWER(TRIM(Description)) IN (
               'check',
               '?',
               '??',
               'adjustment',
               'thrown away',
               'unsaleable, destroyed.',
               'missing',
               'smashed',
               'had been put aside',
               'manual',
               'amazon',
               'ebay',
               'dotcom'
         )
     )     
ORDER BY Description, InvoiceDate, StockCode;     

## NEXT INVESTIGATION: Connect adjustments to actual products
WITH adjustment_codes  AS (
     SELECT DISTINCT StockCode
     FROM retail_staging
     WHERE UnitPrice = 0
           AND LOWER(TRIM(Description)) IN(
               'check',
               '?',
               '??',
               'adjustment',
               'thrown away',
               'unsaleable, destroyed.',
               'missing',
               'smashed',
               'had been put aside',
               'amazon',
               'ebay',
               'dotcom'
           )
)
SELECT 
      r.StockCode,
      MAX(r.Description) AS product_description,
      COUNT(*) AS priced_records,
      SUM(r.Quantity) AS net_quantity,
      ROUND(SUM(r.Quantity * r.UnitPrice), 2) AS total_revenue,
      ROUND(AVG(r.UnitPrice), 2) AS average_unit_price,
      MIN(r.InvoiceDate) AS first_sale,
      MAX(r.InvoiceDate) AS last_sale
FROM retail_staging r
INNER JOIN adjustment_codes a
          ON r.StockCode = a.StockCode
WHERE r.UnitPrice > 0
GROUP BY r.StockCode
ORDER BY priced_records DESC;          
      
##: Adjustment impact by product
WITH adjustment_by_code AS (
     SELECT
          StockCode,
          COUNT(*) AS adjustment_records,
          SUM(Quantity) AS zero_price_net_quantity
     FROM retail_staging
     WHERE UnitPrice = 0
           AND LOWER(TRIM(Description)) IN (
                'check',
               '?',
               '??',
               'adjustment',
               'thrown away',
               'unsaleable, destroyed.',
               'missing',
               'smashed',
               'had been put aside',
               'amazon',
               'ebay',
               'dotcom'
           )
       GROUP BY StockCode    
),
sales_by_code AS(
        SELECT
             StockCode,
             MAX(Description) AS product_description,
             COUNT(*) AS priced_records,
             SUM(CASE
                 WHEN Quantity > 0 THEN Quantity ELSE 0 END
                 ) AS positive_priced_units,
                 SUM(CASE
				 WHEN Quantity < 0 THEN Quantity ELSE 0 END
                     ) AS negative_priced_units,
             ROUND(SUM(Quantity * UnitPrice), 2) AS net_revenue
             FROM retail_staging
             WHERE UnitPrice > 0
             GROUP BY StockCode
)
SELECT
      a.StockCode,
      s.product_description,
      a.adjustment_records,
      a.zero_price_net_quantity,
      s.positive_priced_units,
      s.negative_priced_units,
      s.priced_records,
      s.net_revenue,
      ROUND(
           ABS(a.zero_price_net_quantity)/
              NULLIF(s.positive_priced_units, 0) * 100
                  , 2
      ) AS adjustment_to_sales_pct
FROM adjustment_by_code a
INNER JOIN sales_by_code s
          ON a.StockCode = s.StockCode
WHERE s.positive_priced_units >= 20
ORDER BY adjustment_to_sales_pct DESC
LIMIT 30;          
      
## WHAT KIND OF ADJUSTMENT EACH PRIDUCT RECIEVED

SELECT
      StockCode,
      Description AS adjustment_description,
      COUNT(*) AS adjustment_records,
      SUM(Quantity) AS net_quantity,
      MIN(InvoiceDate) AS first_adjustment,
      COUNT(DISTINCT InvoiceNo) AS affected_invoices
FROM retail_staging
WHERE UnitPrice = 0
     AND StockCode IN(
            '35610B',
            '20694',
            '90191',
            '84801',
            '84877D',
            '21815',
            '20700',
            '84598',
            '20956',
            '37479P'
            )      
GROUP BY
        StockCode,
        Description
ORDER BY
        StockCode,
        ABS(SUM(Quantity)) DESC;
        
## INSPECT THE COMPLETE INVOICE CONTEXT
SELECT
      InvoiceNo,
      InvoiceDate,
      StockCode,
      Description,
      Quantity,
      UnitPrice,
      CustomerID,
      Country
FROM retail_staging
WHERE StockCode IN(
       '84598',
       '20956',
       '35610B'
)     
AND InvoiceDate BETWEEN '2010-12-01' AND '2011-11-30'
ORDER BY
      StockCode,
      InvoiceDate;
      
##NEXT INVESTIGATION: WAS THIS PART OF A WIDER ADJUSTMENT BATCH?      

SELECT
      DATE(InvoiceDate) AS adjustment_date,
      Description AS adjustment_description,
      COUNT(*) AS adjustment_records,
       COUNT(DISTINCT Stockcode) AS affected_products,
       SUM(Quantity) AS net_quantity,
       GROUP_CONCAT(
       DISTINCT Stockcode
       ORDER BY Stockcode
       SEPARATOR ', '
       ) AS affected_stock_codes
FROM retail_staging
WHERE UnitPrice = 0
       AND DATE(InvoiceDate) IN (
           '2010-12-09',
           '2011-03-08',
           '2011-03-09',
           '2011-11-18'
       )     
GROUP BY
        DATE(InvoiceDate),
        Description
ORDER BY 
        adjustment_date,
        adjustment_records DESC;

##ARE THE SET CORRECTIONS BALANCED?
SELECT
      StockCode,
      Description,
      Quantity,
      InvoiceNo,
      InvoiceDate
FROM retail_staging
WHERE DATE(InvoiceDate) = '2011-03-08'
      AND StockCode IN ('85172', '85175')
ORDER BY StockCode, InvoiceDate;      

SELECT
      StockCode,
      Description,
      Quantity,
      UnitPrice,
      ROUND(Quantity * UnitPrice, 2) AS Revenue,
      InvoiceNo,
      InvoiceDate
FROM retail_staging
WHERE StockCode IN ('85172', '85175')
ORDER BY InvoiceDate;      

# QUANTIFY THE WIDER IMPACT
SELECT
      StockCode,
      MAX(Description) AS Product,
      SUM(CASE
             WHEN UnitPrice > 0 AND Quantity > 0
             THEN Quantity ELSE 0
               END
             ) AS positive_sales_units,
       SUM(
           CASE
              WHEN UnitPrice > 0 AND Quantity < 0 
              THEN Quantity ELSE 0
               END
       )      AS zero_price_adjustment_units,
       SUM(Quantity) AS total_net_quantity,
       ROUND(SUM(Quantity * UnitPrice), 2) AS net_revenue
FROM retail_staging
WHERE StockCode IN ('85172', '85175')
GROUP BY StockCode
ORDER BY StockCode;       

SELECT
     StockCode,
     SUM(
        CASE
            WHEN UnitPrice > 0 
                 AND Quantity < 0
                    THEN Quantity ELSE 0
        END            
     ) AS negative_priced_units,
     
     COUNT(CASE
              WHEN UnitPrice > 0 
                  AND Quantity < 0
                     THEN 1
           END          
	 ) AS negative_priced_records,
     
     COUNT(CASE
               WHEN InvoiceNo LIKE 'C%'
                   THEN 1
           END        
     ) AS cancellation_records,
     
     ROUND(
         SUM(
            CASE
                WHEN UnitPrice > 0
                    AND Quantity < 0
                       THEN Quantity * UnitPrice
                ELSE 0
                END
         ), 2
     ) AS negative_priced_value
     
FROM retail_staging
WHERE StockCode IN('85172', '85175')
GROUP BY StockCode
ORDER BY StockCode;

SELECT 
     StockCode,
     Description,
     SUM(Quantity) as positive_zero_price_units,
     COUNT(*) AS adjustment_records,
     MIN(InvoiceDate) AS first_adjustment,
     MAX(InvoiceDate) AS last_adjustment
FROM retail_staging
WHERE StockCode IN ('85172', '85175')
       AND UnitPrice = 0
       AND Quantity > 0
GROUP BY StockCode, Description
ORDER BY StockCode, positive_zero_price_units DESC;       

SELECT
    StockCode,
    InvoiceNo,
    InvoiceDate,
    Description,
    Quantity,
    UnitPrice
FROM retail_staging
WHERE StockCode IN ('85172', '85175')
  AND UnitPrice = 0
ORDER BY InvoiceDate, StockCode;

#ESTABLISHING WHETHER THE MATCH CORRECTIONS WERE RECORDED AT THE SAME TIME AS OTHER STOCK MOVEMENTS INVOLVING THESE PRODUCTS
SELECT
      InvoiceNo,
      InvoiceDate,
      StockCode,
      Description,
      Quantity,
      UnitPrice
FROM retail_staging
WHERE DATE(InvoiceDate) = '2011-03-08'
          AND StockCode IN('85172', '85175')
ORDER BY InvoiceDate, InvoiceNo;          

#INVESTIGATING SALES ACTIVITY BEFORE VS AFTER CORRECTION
SELECT
    DATE(InvoiceDate) AS transaction_date,
    StockCode,

    COUNT(*) AS total_records,

    SUM(
        CASE
            WHEN UnitPrice > 0 AND Quantity > 0
            THEN Quantity ELSE 0
        END
    ) AS positive_sales_units,

    SUM(
        CASE
            WHEN UnitPrice > 0 AND Quantity < 0
            THEN Quantity ELSE 0
        END
    ) AS negative_priced_units,

    SUM(
        CASE
            WHEN UnitPrice = 0
            THEN Quantity ELSE 0
        END
    ) AS zero_price_units,

    ROUND(
        SUM(Quantity * UnitPrice), 2
    ) AS daily_revenue

FROM retail_staging

WHERE StockCode IN ('85172', '85175')
  AND InvoiceDate >= '2011-03-01'
  AND InvoiceDate < '2011-03-16'

GROUP BY
    DATE(InvoiceDate),
    StockCode

ORDER BY
    transaction_date,
    StockCode;
      
SELECT InvoiceNo,
	   StockCode,
       Description,
       Quantity,
       UnitPrice,
       ROUND(Quantity * UnitPrice, 2) AS revenue,
       CustomerID,
       Country
FROM retail_staging
WHERE StockCode = '85175'
     AND DATE(InvoiceDate) = '2011-03-07';      
     
##INSPECT THE ENTIRE INVOICE
SELECT
      InvoiceNo,
      StockCode,
      Description,
      Quantity,
      UnitPrice,
      ROUND(Quantity * UnitPrice, 2) AS Revenue
FROM retail_staging
WHERE InvoiceNo = '545714'
ORDER BY StockCode;      

SELECT
      UnitPrice,
      COUNT(*) AS transaction_records,
      SUM(Quantity) AS total_quantity,
      MIN(InvoiceDate) AS first_seen,
      MAX(InvoiceDate) AS last_seen,
      ROUND(SUM(Quantity), 2) AS total_revenue
FROM retail_staging
WHERE StockCode = '85175'
    AND UnitPrice > 0
    AND Quantity > 0
GROUP BY UnitPrice    
ORDER BY UnitPrice;

SELECT 
     InvoiceNo,
     InvoiceDate,
     StockCode,
     Description,
     Quantity,
     UnitPrice,
     Round(Quantity * UnitPrice, 2) AS Revenue
FROM retail_staging
WHERE StockCode = '85175'
     AND UnitPrice >= 13
     AND Quantity > 0
ORDER BY InvoiceDate;     


## comparing both products
SELECT
     UnitPrice,
     COUNT(*) AS total_records,
     SUM(Quantity) AS total_quantity,
     MIN(InvoiceDate) AS first_seen,
     MAX(InvoiceDate) AS last_seen,
     ROUND(SUM(Quantity * UnitPrice), 2) AS total_revenue
     FROM retail_staging
     WHERE StockCode = '85172'
          AND UnitPrice > 0
          AND Quantity > 0
GROUP BY UnitPrice
ORDER BY UnitPrice;          

SELECT
      InvoiceNo,
      InvoiceDate,
      StockCode,
      Description,
      Quantity,
      UnitPrice,
      ROUND(Quantity * UnitPrice, 2) AS Revenue
FROM retail_staging
WHERE StockCode IN ('85172', '85175')
      AND UnitPrice >= 10
      AND Quantity > 0
ORDER BY InvoiceDate;      


SELECT 
      StockCode,
      UnitPrice,
      COUNT(*) AS records,
      SUM(Quantity) AS units,
      ROUND(SUM(Quantity * UnitPrice), 2) AS revenue
FROM retail_staging
WHERE StockCode IN ('85172', '85175')
      AND UnitPrice >= 0
      AND Quantity > 0
GROUP BY StockCode, UnitPrice
ORDER BY StockCode, UnitPrice;      

SELECT
     InvoiceNo,
     InvoiceDate,
     StockCode,
     Description,
     Quantity,
     UnitPrice,
     Round(Quantity * UnitPrice) AS Revenue
FROM retail_staging
WHERE StockCode IN ('85172', '85175')
      AND UnitPrice IN (0.78, 0.83)
      AND Quantity > 0
ORDER BY InvoiceDate;      

SELECT 
      InvoiceNo,
      InvoiceDate,
      StockCode,
	  Quantity,
      UnitPrice,
      CustomerID,
      Country
FROM retail_staging
WHERE StockCode IN ('85172', '85175')
      AND UnitPrice IN (0.78, 0.83)      
      AND Quantity > 0
ORDER BY InvoiceDate;      

##examine the invoices as a whole
SELECT
      InvoiceNo,
      COUNT(*) AS invoice_lines,
      COUNT(DISTINCT StockCode) AS distinct_products,
      SUM(Quantity) AS total_invoice_units,
      ROUND(SUM(Quantity * UnitPrice), 2) AS invoice_revenue,
      SUM(CASE 
             WHEN StockCode = 'DOT'
			     THEN 1 ELSE 0 END
         ) AS dotcom_postage_lines,
      MAX(CustomerID) AS customer_id
FROM retail_staging
WHERE InvoiceNo IN (
             '548194',
             '550474',
             '561091',
             '564516',
             '566787',
             '570488',
             '573601',
             '578833',
             '580983'
)      
GROUP BY InvoiceNo
ORDER BY InvoiceNo;

SELECT
      StockCode,
      Quantity,
      UnitPrice,
      COUNT(*) AS transaction_records,
      SUM(Quantity) AS total_units,
      ROUND(SUM(Quantity * UnitPrice), 2) AS Revenue
FROM retail_staging
WHERE StockCode IN ('85172', '85175')
      AND UnitPrice > 0
      AND Quantity > 0
GROUP BY
       StockCode,
       Quantity,
       UnitPrice
ORDER BY 
       StockCode,
       UnitPrice,
       Quantity;
       
SELECT
      InvoiceNo,
      InvoiceDate,
      StockCode,
      Description,
      Quantity,
      UnitPrice,
      CustomerID,
      Country
FROM retail_staging      
WHERE StockCode = '85175'
      AND UnitPrice = 0.36
      AND Quantity > 0
ORDER BY  InvoiceDate;    

##DID CUSTOMERS RECIEVE DIFFERENT PRICES
SELECT
      CustomerID,
      StockCode,
      UnitPrice,
      COUNT(*) AS transaction_records,
      SUM(Quantity) AS total_units,
      ROUND(SUM(Quantity * UnitPrice), 2) AS total_revenue
FROM retail_staging
WHERE StockCode IN ('85172', '85175')
     AND CustomerID IN (14258, 13941, 13082, 16701, 16553)
     AND Quantity > 0
     AND UnitPrice > 0
GROUP BY
     CustomerID,
     StockCode,
     UnitPrice;

SELECT
     UnitPrice,
     COUNT(*) AS transaction_records,
     MIN(Quantity) AS minimum_quantity,
     MAX(Quantity) AS maximum_quantity,
     ROUND(AVG(Quantity), 2) AS average_quantity,
     SUM(Quantity) AS total_units
FROM retail_staging
WHERE StockCode = '85175'
     AND Quantity > 0
     AND UnitPrice > 0
GROUP BY UnitPrice
ORDER BY UnitPrice;

##COMPARING CUSTOMER PURCHASING BEHAVIOUR
SELECT
      CustomerID,
      COUNT(*) AS transaction_records,
      SUM(Quantity) AS total_units,
      ROUND(SUM(Quantity * UnitPrice), 2) AS total_revenue
FROM retail_staging
WHERE StockCode = '85175'
     AND Quantity > 0
     AND UnitPrice > 0
     AND CustomerID IS NOT NULL
GROUP BY CustomerID
HAVING COUNT(*) >= 2
ORDER BY total_units DESC;

SELECT
      InvoiceNo,
      InvoiceDate,
      CustomerID,
      Quantity,
      UnitPrice,
      ROUND(Quantity * UnitPrice, 2) AS line_revenue
FROM retail_staging
WHERE StockCode = '85175'
     AND CustomerID IN (14258, 13941)
     AND Quantity > 0
     AND UnitPrice > 0
ORDER BY CustomerID, InvoiceDate;     

SELECT
      InvoiceNo,
      InvoiceDate,
      CustomerID,
      Quantity,
      UnitPrice,
      ROUND(Quantity * UnitPrice, 2) AS line_revenue
FROM retail_staging
WHERE StockCode = '85175'
      AND UnitPrice = 0.83
      AND Quantity > 0
ORDER BY InvoiceDate;      

SELECT
      InvoiceNo,
      StockCode,
      Description,
      Quantity,
      UnitPrice,
      ROUND(Quantity * UnitPrice, 2) AS line_revenue
FROM retail_staging
WHERE InvoiceNo IN (
         '548194',
         '550474',
         '561091',
         '564516',
         '566787',
         '570488',
         '573601',
         '578833'
)      
       AND UnitPrice > 0
ORDER BY InvoiceNo, StockCode;       


SELECT
      InvoiceNo,
      StockCode,
      Description,
      COUNT(*) AS line_count,
      COUNT(DISTINCT UnitPrice) AS distinct_price,
      SUM(Quantity) AS combined_quantity,
      GROUP_CONCAT(
               CONCAT(
                     Quantity, ' units @ £',
                     FORMAT(UnitPrice, 2)
               )   
               ORDER BY UnitPrice 
               SEPARATOR ' | '
      )AS price_staging
FROM retail_staging
WHERE InvoiceNo = '570488'      
GROUP BY
        InvoiceNo,
        StockCode,
        Description
HAVING COUNT(*) > 1
ORDER BY line_count DESC  , StockCode;      

SELECT
      COUNT(*) AS repeated_invoice_stockcode_group,
      SUM(CASE
          WHEN distinct_prices > 1 THEN 1 ELSE 0 END
        ) AS group_with_multiple_prices,
      SUM(CASE
          WHEN distinct_prices = 1 THEN 1 ELSE 0 END
        )  AS groups_with_same_price 
FROM(
    SELECT
          InvoiceNo,
          StockCode,
          COUNT(*) AS line_count,
          COUNT(DISTINCT UnitPrice) AS distinct_prices
     FROM retail_staging
     GROUP BY InvoiceNo, StockCode
     HAVING COUNT(*) > 1
)AS repeated_lines;        

## investigating whether those 530 groups are mostly small discrepancies or whether some contain substantial price differences
SELECT
      COUNT(*) AS groups_with_multipe_prices,
      ROUND(AVG(distinct_prices), 2) AS avg_distinct_prices,
      MAX(distinct_prices) AS max_distinct_prices,
      ROUND(AVG(price_difference), 2) AS avg_price_difference,
      ROUND(MAX(price_difference), 2) AS max_price_difference
FROM(
     SELECT
           InvoiceNo,
           StockCode,
           COUNT(DISTINCT UnitPrice) AS distinct_prices,
           MAX(UnitPrice) - MIN(UnitPrice) AS price_difference
FROM retail_staging
GROUP BY InvoiceNo, StockCode
HAVING COUNT(*) > 1
       AND COUNT(DISTINCT UnitPrice) > 1            
)AS price_variations;      

## finding the group responsible for that £2220.32 difference
SELECT
      InvoiceNo,
      StockCode,
      COUNT(*) AS line_count,
      COUNT(DISTINCT UnitPrice) AS distinct_prices,
      MIN(UnitPrice) AS minimum_price,
      MAX(UnitPrice) AS maximum_price,
      ROUND(MAX(UnitPrice) - MIN(UnitPrice), 2) AS price_difference
FROM retail_staging
GROUP BY InvoiceNo, StockCode
HAVING COUNT(*) > 1
      AND COUNT(DISTINCT UnitPrice) > 1
ORDER BY price_difference DESC
LIMIT 10;      

##INVESTIGATING INVOICE 548813
SELECT
      InvoiceNo,
      StockCode,
	  Description,
      Quantity,
      UnitPrice,
      ROUND(Quantity * UnitPrice, 2) AS line_revenue,
      CustomerID,
      Country
FROM retail_staging
WHERE InvoiceNo IN ('548813', 'C548813')
ORDER BY InvoiceNo, UnitPrice;   

##comparing the original and cancellation entries
SELECT 
      InvoiceNo,
      SUM(Quantity) AS total_quantity,
      COUNT(*) AS line_count,
      ROUND(SUM(Quantity * UnitPrice), 2) AS total_value,
      MIN(UnitPrice) AS minimum_price,
      MAX(UnitPrice) AS maximum_price
FROM retail_staging
WHERE InvoiceNo IN ('548813', 'C548830')
GROUP BY InvoiceNo 
ORDER BY InvoiceNo;      

##investigating the remaining non-product code s from our top ten results
SELECT 
      InvoiceNo,
      StockCode,
      Description,
      Quantity,
      UnitPrice,
      ROUND(Quantity * UnitPrice, 2) AS line_revenue
FROM retail_staging
WHERE InvoiceNo IN ('C564492', 'C564486')
ORDER BY InvoiceNo, UnitPrice;      

##inspecting the original invoices corresponding to these cancellations
SELECT
      InvoiceNo,
      StockCode,
      Description,
      Quantity,
      UnitPrice,
      ROUND(Quantity * UnitPrice, 2) AS line_revenue
FROM retail_staging
WHERE InvoiceNo IN ('564486', '564492')
ORDER BY InvoiceNo, UnitPrice;     

SELECT 
     InvoiceNo,
     COUNT(*) AS line_count,
     SUM(Quantity) AS total_quantity,
     ROUND(SUM(Quantity * UnitPrice), 2) AS total_revenue
FROM retail_staging
WHERE InvoiceNo IN ('C564486', 'C564492')
GROUP BY InvoiceNo;     
     
##ARE THESE PATTERNS COMMON
SELECT
      StockCode,
      COUNT(*) AS multiple_price_groups
FROM(
     SELECT
           InvoiceNo,
           StockCode,
           COUNT(DISTINCT UnitPrice) AS distinct_unit_prices
     FROM retail_staging
     GROUP BY InvoiceNo, StockCode
     HAVING COUNT(*) > 1
         AND COUNT(DISTINCT UnitPrice) > 1   
)AS price_variations
GROUP BY StockCode
ORDER BY multiple_price_groups DESC
LIMIT 15;      

##STOCKCODE 23263: INSPECTING IT'S 11 MULTIPLE-PRICE INVOICE GROUPS

SELECT
      InvoiceNo,
      StockCode,
      COUNT(*) AS line_count,
      COUNT(DISTINCT UnitPrice) AS distinct_prices,
      MIN(UnitPrice) AS minimum_price,
      MAX(UnitPrice) AS maximum_price,
      ROUND(MAX(UnitPrice) - MIN(UnitPrice), 2) AS price_difference
FROM retail_staging
WHERE StockCode = '23263'
GROUP BY InvoiceNo, StockCode
HAVING COUNT(*) > 1
       AND COUNT(DISTINCT UnitPrice) > 1
ORDER BY price_difference DESC;       

SELECT 
      InvoiceNo,
      InvoiceDate,
      StockCode,
      Description,
      Quantity,
      UnitPrice,
      ROUND(Quantity * UnitPrice, 2) AS line_revenue,
      CustomerID,
      Country
FROM retail_staging
WHERE StockCode = '23263'
       AND InvoiceNo IN (
               '567656',
               '568346',
               '569246',
               '570488',
               '572442',
               '573576',
               '575607',
               '576339',
               '578270',
               '579196',
               '580727'
       )      
ORDER BY InvoiceDate, InvoiceNo, UnitPrice;       

SELECT
      StockCode,
      Description,
      COUNT(*) AS transaction_lines,
      COUNT(DISTINCT InvoiceNo) AS invoice_count,
      COUNT(DISTINCT UnitPrice) AS distinct_prices,
      MIN(UnitPrice) AS minimum_price,
      MAX(UnitPrice) AS maximum_price
FROM retail_staging
WHERE CustomerID = 14096
      AND Quantity > 0      
GROUP BY StockCode, Description      
HAVING COUNT(DISTINCT UnitPrice) > 1
ORDER BY invoice_count DESC
LIMIT 15;      
      
##NEXT INVESTIGATION: Comparing this customer with other customers      
SELECT 
     COUNT(DISTINCT InvoiceNo) AS total_invoices,
     COUNT(*) AS total_transaction_lines,
     COUNT(DISTINCT StockCode) AS distinct_product,
     SUM(Quantity) AS total_units,
     ROUND(SUM(Quantity * UnitPrice), 2) AS total_revenue,
     MIN(InvoiceDate) AS first_purchase,
     MAX(InvoiceDate) AS last_purchase
FROM retail_staging      
WHERE CustomerID = 14096
     AND Quantity > 0;      
      
      
SELECT
     UnitPrice,
     COUNT(*) AS transaction_lines,
     COUNT(DISTINCT InvoiceNo) AS invoice_count,
     COUNT(DISTINCT CustomerID) AS distinct_customers,
     SUM(Quantity) AS total_units,
     ROUND(SUM(Quantity * UnitPrice), 2) AS total_revenue
FROM retail_staging
WHERE StockCode = '23263'
      AND Quantity > 0
GROUP BY UnitPrice
ORDER BY UnitPrice;      
     
 ##verify the customer IDs
 SELECT
       UnitPrice,
       CustomerID,
       COUNT(*) AS transaction_lines,
       COUNT(DISTINCT InvoiceNo) AS invoice_count,
       SUM(Quantity) AS total_units
FROM retail_staging
WHERE StockCode = '23263'
       AND Quantity > 0
       AND UnitPrice IN(2.46, 2.50)
GROUP BY UnitPrice, CustomerID
ORDER BY UnitPrice, CustomerID;       
      
SELECT
      InvoiceNo,
      InvoiceDate,
      StockCode,
      Quantity,
      UnitPrice,
      Country
FROM retail_staging
WHERE StockCode = '23263'
  AND CustomerID IS NULL
  AND UnitPrice IN (2.46, 2.50)
  AND Quantity > 0
ORDER BY InvoiceDate;
      
SELECT
      HOUR(InvoiceDate) AS transaction_hour,
      COUNT(*) AS transaction_lines,
      COUNT(DISTINCT InvoiceNo) AS invoice_count,
      SUM(Quantity) AS total_units,
      COUNT(DISTINCT StockCode) AS distinct_products
FROM retail_staging
WHERE CustomerID IS NULL
       AND Quantity > 0
GROUP BY HOUR(InvoiceDate)
ORDER BY transaction_hour;       
      
 SELECT 
      HOUR(InvoiceDate) AS transaction_hour,
      COUNT(*) AS total_lines,
      SUM(CASE
              WHEN CustomerID IS NULL
              THEN 1 ELSE 0 END
       )AS missing_customer_lines,
       ROUND(
             100.0* SUM(CASE
                            WHEN CustomerID IS NULL
                            THEN 1 ELSE 0 END
             )/ COUNT(*), 2
       ) AS missing_customer_pct
FROM retail_staging
GROUP BY HOUR(InvoiceDate)
ORDER BY transaction_hour;  

##Compare positive sales only
SELECT
      HOUR(InvoiceDate) AS transaction_hour,
      COUNT(*) AS positive_sales_lines,
      SUM(
          CASE
              WHEN CustomerID IS NULL THEN 1
                            ELSE 0
                        END    
      ) AS missing_customer_lines,
      ROUND(
           100.0 * SUM(
                       WHEN CustomerID IS NULL THEN 1
                             ELSE 0
                        END     
           ) / COUNT(*), 2
      ) AS missing_customer_pct
FROM retail_staging
WHERE Quantity > 0
GROUP BY HOUR(InvoiceDate)
ORDER BY transaction_hour;    
      
 SELECT
    DATE(InvoiceDate) AS transaction_date,

    COUNT(*) AS positive_sales_lines,

    SUM(
        CASE
            WHEN CustomerID IS NULL THEN 1
            ELSE 0
        END
    ) AS missing_customer_lines,

    ROUND(
        100.0 * SUM(
            CASE
                WHEN CustomerID IS NULL THEN 1
                ELSE 0
            END
        ) / COUNT(*),
        2
    ) AS missing_customer_pct

FROM retail_staging

WHERE Quantity > 0

GROUP BY DATE(InvoiceDate)

ORDER BY missing_customer_pct DESC

LIMIT 20;     
      
SELECT
      InvoiceNo,
      TIME(MIN(InvoiceDate)) AS invoice_time,
      COUNT(*) AS transaction_lines,
      COUNT(DISTINCT StockCode) AS distinct_products,
      SUM(Quantity) AS total_units,
      ROUND(SUM(Quantity * uNitPrice), 2) AS invoice_revenue
FROM retail_staging
WHERE DATE(InvoiceDate) = '2011-08-30'
      AND CustomerID IS NULL
      AND Quantity > 0
GROUP BY InvoiceNo
ORDER BY transaction_lines DESC
LIMIT 20;      


##comparing identified and unidentified invoices
SELECT
      CASE
           WHEN CustomerID IS NULL THEN 'Missing CustomerID'
           ELSE 'CustomerID present'
           END AS customer_status,
      COUNT(DISTINCT InvoiceNo) AS invoice_count,
      COUNT(*) AS transaction_lines,
      ROUND(
           COUNT(*)/COUNT(DISTINCT InvoiceNo), 2
      ) AS avg_lines_per_invoice,
      ROUND(SUM(Quantity * UnitPrice), 2) AS total_revenue
FROM retail_staging      
WHERE DATE(InvoiceDate) = '2011-08-30'
      AND Quantity > 0
GROUP BY
      CASE
          WHEN CustomerID IS NULL THEN 'Missing CustomerID'
          ELSE 'CustomerID present'
      END;    
      
##inspecting the invoice sequence
SELECT 
      InvoiceNo,
      TIME(MIN(InvoiceDate)) AS invoice_time,
      CASE
          WHEN CustomerID IS NULL THEN 'Missing CustomerID'
               ELSE 'CustomerID present'
      END AS customer_status,
      COUNT(*) AS transaction_lines,
      ROUND(SUM(Quantity * UnitPrice), 2) AS invoice_revenue
FROM retail_staging
WHERE DATE(InvoiceDate) = '2011-08-30'
      AND Quantity > 0
GROUP BY
        InvoiceNo,
        CASE
            WHEN CustomerID IS NULL THEN 'Missing CustomerID'
                 ELSE 'CustomerID present'
        END
ORDER BY MIN(InvoiceDate);   

SELECT
	  a.StockCode,
      a.Description,
      a.Quantity AS invoice_56475_qty,
      b.Quantity AS invoice_564818_qty
FROM retail_staging a
INNER JOIN retail_staging b      
          ON a.StockCode = b.StockCode
WHERE a.InvoiceNo = '564754'
      AND b.InvoiceNo = '564818'
      AND a.Quantity > 0
      AND b.Quantity > 0
ORDER BY a.StockCode;      

SELECT 
    CASE
        WHEN r.CustomerID IS NULL THEN 'Missing CustomerID'
        ELSE 'CustomerID present'
    END AS customer_status,
    COUNT(DISTINCT r.InvoiceNo) AS invoice_count,
    COUNT(DISTINCT CASE
            WHEN d.InvoiceNo IS NOT NULL THEN r.InvoiceNo
        END) AS invoice_with_dotcom_postage,
    ROUND(100.0 * COUNT(DISTINCT CASE
                    WHEN d.InvoiceNo IS NOT NULL THEN r.InvoiceNo
                END) / COUNT(DISTINCT r.InvoiceNo),
            2) AS dotcom_postage_pct
FROM
    retail_staging r
        LEFT JOIN
    (SELECT DISTINCT
        InvoiceNo
    FROM
        retail_staging
    WHERE
        StockCode = 'DOT') d ON r.InvoiceNo = d.InvoiceNo
WHERE
    DATE(r.InvoiceDate) = '2011-08-30'
        AND r.Quantity > 0
GROUP BY CASE
    WHEN r.CustomerID IS NULL THEN 'Missing CustomerID'
    ELSE 'CustomerID present'
END;    

SELECT
      r.InvoiceNo,
      TIME(MIN(r.InvoiceDate)) AS invoice_time,
      COUNT(*) AS transaction_line,
      COUNT(DISTINCT r.StockCode) AS distinct_products,
      SUM(r.Quantity) AS total_units,
      ROUND(SUM(r.Quantity * r.UnitPrice), 2) AS revenue
FROM retail_staging r
WHERE DATE(r.InvoiceDate) = '2011-08-30'
      AND r.CustomerID IS NULL
      AND r.Quantity > 0
      AND NOT EXISTS(
              SELECT 1
              FROM retail_staging d
              WHERE d.InvoiceNo = r.InvoiceNo
                   AND d.StockCode = 'DOT'
      )
GROUP BY r.InvoiceNo
ORDER BY transaction_line DESC;      

SELECT
      StockCode,
      Description,
      Quantity,
      UnitPrice,
      ROUND(Quantity * UnitPrice, 2) AS line_revenue
FROM retail_staging
WHERE InvoiceNo = '564841'
ORDER BY Quantity DESC;      

SELECT
      Country,
      COUNT(*) AS transaction_lines,
      SUM(Quantity) AS total_units,
      ROUND(SUM(Quantity * UnitPrice), 2) AS revenue
FROM retail_staging
WHERE InvoiceNo = '564841'
GROUP BY Country;      

##INSPECTING IT'S INVOICE METADATA AND LINE COMPOSITION
SELECT
      InvoiceNo,
      MIN(InvoiceDate) AS invoice_time,
      COUNT(*) AS transactions_lines,
      COUNT(DISTINCT StockCode) AS distinct_products,
      SUM(Quantity) AS total_units,
      ROUND(SUM(Quantity * UnitPrice), 2) AS revenue,
      COUNT(DISTINCT Country) AS country_count,
      COUNT(DISTINCT CustomerID) AS identified_customers,
      SUM(CASE WHEN UnitPrice = 0 THEN 1 ELSE 0 END) AS zero_price_lines,
      SUM(CASE WHEN Quantity < 0 THEN 1 ELSE 0 END) AS negative_quantity_lines
FROM retail_staging
WHERE InvoiceNo = '564841'
GROUP BY InvoiceNo;      

SELECT
      InvoiceNo,
      MIN(InvoiceDate) AS invoice_time,
      COUNT(*) AS transaction_lines,
      SUM(Quantity) AS total_units,
      ROUND(SUM(Quantity * UnitPrice), 2) AS revenue,
      CASE  
          WHEN COUNT(CustomerID) = 0 THEN 'Missing CustomerID'
          ELSE 'CustomerID present' 
      END AS customer_status
FROM retail_staging
WHERE DATE(InvoiceDate) = '2011-08-30'
GROUP BY InvoiceNo
ORDER BY MIN(InvoiceDate);      

SELECT
      COUNT(*) AS total_sales_lines,
      SUM(CASE
              WHEN CustomerID IS NULL THEN 1 ELSE 0 END
      ) AS missing_customer_lines,
      SUM(CASE
              WHEN CustomerID IS NOT NULL THEN 1 ELSE 0 END
      ) AS identified_customer_lines,
      ROUND(
           100.0 * SUM(
                       CASE 
                           WHEN CustomerID IS NULL THEN 1 ELSE 0 END
           )/ COUNT(*), 2
      )AS missing_customrt_pct
FROM retail_staging
WHERE Quantity > 0;      

##HOW MUCH REVENUE DID THE RETAILER GENERATE AND HOW DID THE SALES DEVELOP OVER THE ENTIRE BUSINESS PERIOD?

SELECT
      COUNT(DISTINCT InvoiceNo) AS total_invoices,
      SUM(Quantity) AS total_units_sold,
      ROUND(SUM(Quantity * UnitPrice), 2) AS total_revenue,
      ROUND(AVG(UnitPrice), 2) AS average_unit_price
FROM retail_staging
WHERE Quantity > 0
     AND UnitPrice > 0;      
     
SELECT 
      DATE_FORMAT(InvoiceDate, '%Y-%m') AS sales_month,
      COUNT(DISTINCT InvoiceNo) AS total_invoices,
      SUM(Quantity) AS units_sold,
      ROUND(SUM(Quantity * UnitPrice), 2) AS monthly_revenue
FROM retail_staging
WHERE Quantity > 0
     AND UnitPrice > 0
GROUP BY DATE_FORMAT(InvoiceDate, '%Y-%m')
ORDER BY sales_month;     


##was november's revenue increase driven by more invoices, more units sold or higher-value sales
WITH monthly_sales AS(
     SELECT
           DATE_FORMAT(InvoiceDate, '%Y-%m') AS sales_month,
           COUNT(DISTINCT InvoiceNo) AS total_invoices,
           SUM(Quantity) AS units_sold,
           SUM(Quantity * UnitPrice) AS revenue
     FROM retail_staging   
     WHERE Quantity > 0
         AND UnitPrice > 0
     GROUP BY DATE_FORMAT(InvoiceDate, '%Y-%m')    
),
monthly_comparison AS (
      SELECT
            *,
            LAG(revenue) OVER(
                ORDER BY sales_month
            )AS previous_month_revenue
      FROM monthly_sales      
)
SELECT
      sales_month,
      ROUND(revenue, 2) AS revenue,
      ROUND(previous_month_revenue, 2) AS previous_revenue,
      ROUND(
            100 * (revenue - previous_month_revenue)
            /
NULLIF(previous_month_revenue, 0), 2            
      ) AS revenue_growth_pct
FROM monthly_comparison
ORDER BY sales_month;

SELECT
      DATE_FORMAT(InvoiceDate, '%Y-%m') AS sales_month,
      COUNT(DISTINCT InvoiceNo) AS total_invoices,
      SUM(Quantity) AS units_sold,
      ROUND(SUM(Quantity * UnitPrice), 2) AS revenue,
      ROUND(SUM(Quantity * UnitPrice) / 
            COUNT(DISTINCT InvoiceNo),
            2
          ) AS revenue_per_invoice,
     ROUND(
          SUM(Quantity) / COUNT(DISTINCT InvoiceNo),
          2
     )     AS units_per_invoice
FROM retail_staging
WHERE Quantity > 0
     AND UnitPrice > 0
     AND InvoiceDate >= '2011-08-01'
     AND InvoiceDate < '2011-12-01'
GROUP BY DATE_FORMAT(InvoiceDate, '%Y-%m')
ORDER BY sales_month;     

SELECT
      StockCode,
      Description,
      SUM(Quantity) AS units_sold,
      COUNT(DISTINCT InvoiceNo) AS invoice_count,
      ROUND(SUM(Quantity * UnitPrice), 2) AS revenue
FROM retail_staging
WHERE InvoiceDate >= '2011-11-01'
     AND InvoiceDate < '2011-12-01'
     AND Quantity > 0
     AND UnitPrice > 0
GROUP BY StockCode, Description
ORDER BY revenue DESC
LIMIT 15;     

##Producing a clean product ranking
SELECT
      StockCode,
      Description,
      SUM(Quantity) AS units_sold,
      COUNT(DISTINCT InvoiceNo) AS invoice_count,
      ROUND(SUM(Quantity * UnitPrice), 2) AS product_revenue
FROM retail_staging
WHERE InvoiceDate >= '2011-11-01'
     AND InvoiceDate < '2011-12-01'
     AND Quantity > 0
     AND UnitPrice > 0
     AND UPPER(TRIM(StockCode)) NOT IN ('DOT', 'POST')
GROUP BY StockCode, Description
ORDER BY product_revenue DESC
LIMIT 15;

##HOW CONCENTRATED IS MERCHANDISE REVENUE?
WITH product_sales AS(
      SELECT 
           StockCode,
           Description,
           SUM(Quantity * UnitPrice) AS product_revenue
      FROM retail_staging
      WHERE InvoiceDate >= '2011-11-01'
			AND InvoiceDate < '2011-12-01'
            AND Quantity > 0
            AND UnitPrice > 0
            AND UPPER(TRIM(StockCode)) NOT IN ('DOT', 'POST')
      GROUP BY StockCode, Description      
),
ranked_products AS (
      SELECT *, ROW_NUMBER() OVER(
                 ORDER BY product_revenue DESC
      ) AS product_rank
      FROM product_sales
)
SELECT
      COUNT(*) AS distinct_product_records,
      ROUND(SUM(product_revenue), 2) AS total_merchandise_revenue,
      ROUND(
            SUM(
               CASE
                   WHEN product_rank <= 15 THEN product_revenue ELSE 0 END
            ), 2
      ) AS top_15_revenue,
      ROUND(
            100 * SUM(CASE
                      WHEN product_rank <= 15 THEN product_revenue ELSE 0
            END) / SUM(product_revenue), 2
      ) AS top_15_revenue_share_pct
FROM ranked_products;      


##Examining the pareto distribution
WITH product_sales AS(
    SELECT
         StockCode,
         SUM(Quantity * UnitPrice) AS product_revenue
    FROM retail_staging
    WHERE InvoiceDate >= '2011-11-01'
         AND InvoiceDate > 0
         AND Quantity > 0
         AND UPPER(TRIM(StockCode)) NOT IN ('DOT', 'POST')
    GROUP BY StockCode     
),
ranked_products AS (
        SELECT 
              StockCode,
              product_revenue,
              SUM(product_revenue) OVER (
              ORDER BY product_revenue DESC, StockCode
              ) AS cumulative_revenue,
              SUM(product_revenue) OVER() AS total_revenue,
              ROW_NUMBER() OVER(
                      ORDER BY product_revenue DESC, StockCode
              ) AS product_rank
        FROM product_sales      
)
SELECT
      MIN(CASE WHEN cumulative_revenue >= total_revenue * 0.50
               THEN product_rank END
      ) AS products_for_50_pct,
      MIN(CASE WHEN cumulative_revenue >= total_revenue * 0.80
               THEN product_rank END
      )AS products_for_80_pct,
      MIN(CASE WHEN cumulative_revenue >= total_revenue * 0.90
               THEN product_rank END
      ) AS products_for_90_pct,
      COUNT(*) AS total_products
FROM ranked_products;      


##WHICH PRODUCTS ARE CONSISTNTLY STRONG?
SELECT 
    StockCode,
    MAX(Description) AS product_name,
    SUM(CASE
        WHEN MONTH(InvoiceDate) = 9 THEN Quantity * UnitPrice
        ELSE 0
    END) AS september_revenue,
    SUM(CASE
        WHEN MONTH(InvoiceDate) = 11 THEN Quantity * UnitPrice
        ELSE 0
    END) AS three_month_revenue
FROM
    retail_staging
WHERE
    InvoiceDate >= '2011-09-01'
        AND InvoiceDate < '2011-12-01'
        AND Quantity > 0
        AND UnitPrice > 0
        AND UPPER(TRIM(StockCode)) NOT IN ('DOT' , 'POST')
GROUP BY StockCode
ORDER BY three_month_revenue DESC
LIMIT 15;

SELECT
    StockCode,
    MAX(Description) AS product_name,

    ROUND(SUM(CASE
        WHEN MONTH(InvoiceDate) = 9
        THEN Quantity * UnitPrice ELSE 0
    END), 2) AS september_revenue,

    ROUND(SUM(CASE
        WHEN MONTH(InvoiceDate) = 10
        THEN Quantity * UnitPrice ELSE 0
    END), 2) AS october_revenue,

    ROUND(SUM(CASE
        WHEN MONTH(InvoiceDate) = 11
        THEN Quantity * UnitPrice ELSE 0
    END), 2) AS november_revenue,

    ROUND(SUM(Quantity * UnitPrice), 2) AS three_month_revenue

FROM retail_staging
WHERE InvoiceDate >= '2011-09-01'
  AND InvoiceDate < '2011-12-01'
  AND Quantity > 0
  AND UnitPrice > 0
  AND UPPER(TRIM(StockCode)) NOT IN ('DOT', 'POST', 'M')

GROUP BY StockCode
ORDER BY three_month_revenue DESC
LIMIT 15;

#WHICH PRODUCTS ARE ACTUALLY DRIVING GROWTH?
WITH product_monthly AS (
         SELECT
               StockCode,
               MAX(Description) AS product_name,
               SUM(
                   CASE
                       WHEN MONTH(InvoiceDate) = 10
                       THEN Quantity * UnitPrice
                       ELSE 0 END
               )AS october_revenue,
               SUM(CASE
                       WHEN MONTH(InvoiceDate) = 11
                       THEN Quantity * UnitPrice
                       ELSE 0 END
               )AS november_revenue
         FROM retail_staging
         WHERE InvoiceDate >= '2011-10-01'
              AND InvoiceDate > 0
              AND Quantity > 0
              AND UPPER(TRIM(StockCode))
                  NOT IN('DOT', 'POST', 'M')
         GROUP BY StockCode         
)
SELECT 
      StockCode,
      product_name,
      ROUND(october_revenue, 2) AS october_revenue,
      ROUND(november_revenue, 2) AS november_revenue,
      ROUND(
            100 * (november_revenue - october_revenue)
            / NULLIF(october_revenue, 0), 2
      ) AS revenue_growth_pct
FROM product_monthly
WHERE october_revenue > 0
ORDER BY revenue_growth_pct DESC
LIMIT 15;

WITH product_monthly AS (
    SELECT
        StockCode,
        MAX(Description) AS product_name,

        SUM(CASE
            WHEN MONTH(InvoiceDate) = 10
            THEN Quantity * UnitPrice ELSE 0
        END) AS october_revenue,

        SUM(CASE
            WHEN MONTH(InvoiceDate) = 11
            THEN Quantity * UnitPrice ELSE 0
        END) AS november_revenue

    FROM retail_staging
    WHERE InvoiceDate >= '2011-10-01'
      AND InvoiceDate < '2011-12-01'
      AND Quantity > 0
      AND UnitPrice > 0
      AND UPPER(TRIM(StockCode))
          NOT IN ('DOT', 'POST', 'M')

    GROUP BY StockCode
)

SELECT
    StockCode,
    product_name,
    ROUND(october_revenue, 2) AS october_revenue,
    ROUND(november_revenue, 2) AS november_revenue,

    ROUND(
        november_revenue - october_revenue, 2
    ) AS revenue_increase,

    ROUND(
        100 * (november_revenue - october_revenue)
        / NULLIF(october_revenue, 0), 2
    ) AS revenue_growth_pct

FROM product_monthly
WHERE october_revenue >= 500
ORDER BY revenue_increase DESC
LIMIT 15;

##WAS THE GROWT DRIVEN BY MORE UNITS OR HIGHER PRICES?
WITH product_monthly AS(
            SELECT
                  StockCode,
                  MAX(Description) AS product_name,
                  SUM(CASE WHEN MONTH(InvoiceDate)=10
                           THEN Quantity ELSE 0 END
                  ) AS october_units,
                  SUM(CASE
                          WHEN MONTH(InvoiceDate) = 11
                          THEN Quantity ELSE 0 END
                  ) AS november_units,
                  SUM(CASE
                          WHEN MONTH(InvoiceDate) = 10
                          THEN Quantity * UnitPrice ELSE 0 END
                  ) AS october_revenue,
                  SUM(CASE WHEN
                               MONTH(InvoiceDate) = 11
                               THEN Quantity * UnitPrice ELSE 0 END
                  ) AS november_revenue
             FROM retail_staging
WHERE InvoiceDate >= '2011-10-01'
     AND InvoiceDate < '2011-12-01'
     AND Quantity > 0
     AND UnitPrice > 0
     AND UPPER(TRIM(StockCode))
         NOT IN ('DOT', 'POST', 'M')
GROUP BY StockCode      
),
ranked_products AS (
           SELECT *,
                  ROW_NUMBER() OVER(
                       ORDER BY november_revenue - october_revenue DESC
                  ) AS growth_rank
            FROM product_monthly
            WHERE october_revenue >= 500
)   
     
SELECT 
      StockCode,
      product_name,
      october_units,
      november_units,
      ROUND(october_revenue/october_units, 2) AS october_avg_unit_price,
      ROUND(november_revenue/november_units, 2) AS november_avg_unit_price,
      ROUND(100 *(november_units - october_units)
           / NULLIF(october_units, 0), 2
      )AS unit_growth_pct
FROM ranked_products
WHERE growth_rank <= 15
ORDER BY growth_rank;      

 ##GEOGRAPHICAL PERFORMANCE
 #Country revenue ranking
WITH country_sales AS (
            SELECT 
                  Country,
                  COUNT(DISTINCT InvoiceNo) AS total_invoices,
                  SUM(Quantity) AS units_sold,
                  SUM(Quantity * UnitPrice) AS total_revenue
            FROM retail_staging
            WHERE Quantity > 0
                AND UnitPrice > 0
                AND UPPER(TRIM(StockCode))
                     NOT IN ('DOT', 'POST', 'M')
            GROUP BY Country         
)

SELECT
      Country,
      total_invoices,
      units_sold,
      ROUND(total_revenue, 2) AS total_revenue,
      ROUND(
           100 * total_revenue / 
           SUM(total_revenue) OVER(),
					2
      )AS revenue_contribution_pct
FROM country_sales
ORDER BY total_revenue DESC;      

##HOW DEPENDENT IS TE BUSINESS ON THE UK?
WITH market_performance AS(
       SELECT
             CASE 
                  WHEN Country = 'United Kingdom' THEN 'Domestic'
                  WHEN Country = 'Unspecified' THEN 'Unspecified'
                  ELSE 'International'
             END AS market_type,
             
             COUNT(DISTINCT InvoiceNo) AS total_invoices,
             SUM(Quantity) AS units_sold,
             SUM(Quantity * UnitPrice) AS revenue
             
        FROM retail_staging
        WHERE Quantity > 0
             AND UnitPrice > 0
             AND UPPER(TRIM(StockCode))
                 NOT IN('DOT', 'POST', 'M')
        GROUP BY market_type         
)
SELECT
      market_type,
      total_invoices,
      units_sold,
      ROUND(revenue, 2) AS revenue, 
      ROUND(
           100 * Revenue/SUM(revenue)
                  OVER(), 2
      )AS revenue_contribution_pct,
      ROUND(
           revenue/total_invoices, 2
      )AS revenue_per_invoice,
      ROUND(
           units_sold/total_invoices, 2 
      )AS units_per_invoice
      
FROM market_performance
ORDER BY revenue DESC;

SELECT
      COUNT(DISTINCT InvoiceNo) AS total_filtered_invoices,
      COUNT(DISTINCT Country) AS countries,
      COUNT(*) AS transaction_lines,
      ROUND(SUM(Quantity * UnitPrice), 2) AS total_revenue
FROM retail_staging
WHERE Quantity > 0
     AND UnitPrice > 0
     AND UPPER(TRIM(StockCode))
         NOT IN ('DOT', 'POST', 'M') 

##CUSTOMER ANALYSIS
SELECT 
      CustomerID,
      count(DISTINCT InvoiceNo) AS total_invoices,
      SUM(Quantity) AS total_units,
      ROUND(SUM(Quantity * UnitPrice), 2) AS total_revenue,
      ROUND(
            SUM(Quantity * UnitPrice)
               / COUNT(DISTINCT InvoiceNo), 2
      ) AS average_invoice_value,
      MIN(InvoiceDate) AS first_purchase,
      MAX(InvoiceDate) AS last_purchase
FROM retail_staging
WHERE CustomerID IS NOT NULL
      AND Quantity > 0
      AND UnitPrice >0
      AND UPPER(TRIM(StockCode))
         not in ('DOT', 'POST', 'M')
GROUP BY CustomerID
ORDER BY total_revenue DESC
LIMIT 20;

##REPEAT CUSTOMERS VS ONE TIME CUSTOMERS
WITH
     customer_summary AS(
     SELECT 
           CustomerID,
           COUNT(DISTINCT InvoiceNo) AS total_invoices,
           SUM(Quantity * UnitPrice) AS customer_revenue
           FROM retail_staging
           WHERE CustomerID IS NOT NULL
                AND Quantity > 0
                AND UnitPrice > 0
                AND UPPER(TRIM(StockCode))
                    NOT IN('DOT', 'POST', 'M')
           GROUP BY CustomerID         
     ),
     
customer_segments AS(
        SELECT 
              CASE
                   WHEN total_invoices = 1
                        THEN 'One-time customers'
                   WHEN total_invoices BETWEEN 2 AND 5
                        THEN 'Occasional repeat customers'
                   ELSE 'Frequent customers' 
               END AS customer_segment,
					  CustomerID,
                      total_invoices,
                      customer_revenue
			
           FROM customer_summary 
               
)
SELECT
      customer_segment,
      COUNT(*) AS total_customers,
      SUM(total_invoices) AS total_invoices,
      ROUND(SUM(customer_revenue), 2) AS total_revenue,
      ROUND(
           AVG(customer_revenue), 2
      )AS average_revenue_per_customer,
      ROUND(
            100 * SUM(customer_revenue)
            / SUM(SUM(customer_revenue))
            OVER(), 2
            )AS revenue_contribution_pct
FROM customer_segments
GROUP BY customer_segment
ORDER BY total_revenue DESC;

#customer revenue concentration
WITH customer_revenue AS (
		SELECT
              CustomerID,
              SUM(Quantity * UnitPrice) AS total_revenue
		FROM retail_staging
        WHERE CustomerID IS NOT NULL
              AND Quantity > 0
              AND UnitPrice > 0
              AND UPPER(TRIM(StockCode))
                   NOT IN('DOT', 'POST', 'M')
         GROUP BY CustomerID          
),
ranked_customers AS(
         SELECT
               CustomerID,
               total_revenue,
               ROW_NUMBER() OVER (
                      ORDER BY total_revenue DESC
               ) AS customer_rank,
               SUM(total_revenue) OVER(
                       ORDER BY total_revenue DESC
                       ROWS BETWEEN UNBOUNDED PRECEDING
                       AND CURRENT ROW
               )AS cumulative_revenue,
               SUM(total_revenue) OVER()AS overall_revenue
          FROM customer_revenue
               
)
SELECT
      COUNT(*) AS total_customers,
      MIN(
          CASE
          WHEN cumulative_revenue >= overall_revenue * 0.50
              THEN customer_rank END
      )AS customers_for_50_pct_revenue,
      MIN(
          CASE
          WHEN cumulative_revenue >= overall_revenue * 0.80
              THEN customer_rank END
      )AS customers_for_80_pct_revenue,
      MIN(
          CASE
          WHEN cumulative_revenue >= overall_revenue * 0.90
               THEN customer_rank END
      )AS customers_for_90_pct_revenue
FROM ranked_customers;

##customer purchasing behaviour over time
##are customers constantly purchasing throughout the year, or does customer purchasing activity vary across months?
SELECT
      YEAR(InvoiceDate) AS sales_year,
      MONTH(InvoiceDate) AS sales_month,
      COUNT(DISTINCT InvoiceNo) AS total_invoices,
      COUNT(DISTINCT CustomerID) AS active_customers,
      ROUND(SUM(Quantity * UnitPrice),2) AS total_revenue,
      ROUND(
           SUM(Quantity * UnitPrice)/ COUNT(DISTINCT CustomerID),2
      ) AS revenue_per_active_customer
FROM retail_staging
WHERE CustomerID IS NOT NULL
       AND Quantity > 0
       AND UnitPrice > 0
       AND UPPER(TRIM(StockCode)) NOT IN ('DOT', 'POST', 'M')
GROUP BY YEAR(InvoiceDate),
MONTH(InvoiceDate)
ORDER BY sales_year, sales_month;

USE retail_intelligence;

##first timr vs returning customers
WITH customer_first_purchase AS (
        SELECT
              CustomerID,
              MIN(InvoiceDate) AS first_purchase_date
        FROM retail_staging
        WHERE CustomerID IS NOT NULL
              AND Quantity > 0
              AND UnitPrice > 0
              AND UPPER(TRIM(StockCode)) NOT IN('DOT', 'POST', 'M')
        GROUP BY CustomerID      
)
SELECT
      YEAR(s.InvoiceDate) AS sales_year,
      MONTH(s.InvoiceDate) AS sales_month,
      COUNT(DISTINCT s.CustomerID) AS active_customers,
      COUNT(DISTINCT CASE
                       WHEN YEAR(s.InvoiceDate) = YEAR(f.first_purchase_date)
                       AND MONTH(s.InvoiceDate) = MONTH(f.first_purchase_date)
                       THEN s.CustomerID
                      END) AS new_customers,
      COUNT(DISTINCT CASE
                         WHEN(s.InvoiceDate) <> YEAR(f.first_purchase_date)
                              OR MONTH(s.InvoiceDate) <> MONTH(f.first_purchase_date)
                         THEN s.CustomerID     
                         END     
      )  AS returning_customers
FROM retail_staging s
JOIN customer_first_purchase f
      ON s.CustomerID = f.CustomerID
WHERE s.CustomerID IS NOT NULL
      AND s.Quantity > 0
      AND s.UnitPrice > 0
      AND UPPER(TRIM(s.StockCode)) NOT IN ('DOT', 'POST', 'M')
GROUP BY YEAR(s.InvoiceDate),
MONTH(s.InvoiceDate)
ORDER BY sales_year, sales_month;



WITH customer_first_purchase AS (
    SELECT
        CustomerID,
        MIN(InvoiceDate) AS first_purchase_date
    FROM retail_staging
    WHERE CustomerID IS NOT NULL
        AND Quantity > 0
        AND UnitPrice > 0
        AND UPPER(TRIM(StockCode)) NOT IN ('DOT', 'POST', 'M')
    GROUP BY CustomerID
),

monthly_activity AS (
    SELECT
        YEAR(s.InvoiceDate) AS sales_year,
        MONTH(s.InvoiceDate) AS sales_month,
        COUNT(DISTINCT s.CustomerID) AS active_customers,

        COUNT(DISTINCT CASE
            WHEN YEAR(s.InvoiceDate) = YEAR(f.first_purchase_date)
                AND MONTH(s.InvoiceDate) = MONTH(f.first_purchase_date)
            THEN s.CustomerID
        END) AS new_customers

    FROM retail_staging s

    JOIN customer_first_purchase f
        ON s.CustomerID = f.CustomerID

    WHERE s.CustomerID IS NOT NULL
        AND s.Quantity > 0
        AND s.UnitPrice > 0
        AND UPPER(TRIM(s.StockCode)) NOT IN ('DOT', 'POST', 'M')

    GROUP BY YEAR(s.InvoiceDate), MONTH(s.InvoiceDate)
)

SELECT
    sales_year,
    sales_month,
    active_customers,
    new_customers,
    active_customers - new_customers AS returning_customers

FROM monthly_activity

ORDER BY sales_year, sales_month;

##MONTHLY CUSTOMER RETENTION
WITH monthly_customers AS(
                    SELECT DISTINCT
                          CustomerID,
                          YEAR(InvoiceDate) AS sales_year,
                          MONTH(InvoiceDate) AS sales_month
					FROM retail_staging
                    WHERE CustomerID IS NOT NULL
                          AND Quantity > 0
                          AND UnitPrice > 0
                          AND UPPER(TRIM(StockCode)) NOT IN ('DOT', 'POST', 'M')
),
customer_months AS(
              SELECT
                    CustomerID,
                    sales_year,
                    sales_month,
                    DATE_ADD(
                             MAKEDATE(sales_year, 1),
                             INTERVAL(sales_month - 1)
                        MONTH     
                    ) AS month_start
               FROM monthly_customers     
)
SELECT
      current_month.sales_year,
      current_month.sales_month,
      
      COUNT(DISTINCT
      current_month.CustomerID
      ) AS current_month_customers,
      
      COUNT(DISTINCT
      next_month.CustomerID
      )AS retained_customers,
      
      ROUND(
            COUNT(
            DISTINCT next_month.CustomerID) * 100.0 / COUNT(DISTINCT current_month.CustomerID)
            , 2
      ) AS retention_rate_pct
FROM customer_months current_month
LEFT JOIN customer_months next_month
       ON current_month.CustomerID = next_month.CustomerID
       AND next_month.month_start = DATE_ADD(current_month.month_start, INTERVAL 1 MONTH)

GROUP BY
       current_month.sales_year,
       current_month.sales_month
       
ORDER BY 
       current_month.sales_year,
       current_month.sales_month;
       
       
##customer cohort analysis
WITH customer_first_purchase AS (
          SELECT
                CustomerID,
                DATE_FORMAT(MIN(InvoiceDate), '%Y-%m-01') AS cohort_month
          FROM retail_staging
          WHERE CustomerID IS NOT NULL
                AND Quantity > 0
                AND UnitPrice > 0
                AND UPPER(TRIM(StockCode)) NOT IN ('DOT', 'POST', 'M')
          GROUP BY CustomerID      
),
customer_activity AS (
          SELECT DISTINCT
                 CustomerID,
                 DATE_FORMAT(InvoiceDate,
                 '%Y-%m-01') AS activity_month
          FROM retail_staging       
          WHERE CustomerID IS NOT NULL
                AND Quantity > 0
                AND UnitPrice > 0
                AND UPPER(TRIM(StockCode)) NOT IN('DOT', 'POST', 'M')
 ),
 cohort_activity AS (
          SELECT
                f.cohort_month,
                a.activity_month,
                
                TIMESTAMPDIFF(
                      MONTH,
                            f.cohort_month,
                a.activity_month
                )AS months_since_first_purchase,
                
                COUNT(DISTINCT a.CustomerID) AS active_customers
           FROM customer_first_purchase f
           JOIN customer_activity a
               ON f.customerID = a.CustomerID
           GROUP BY
                f.cohort_month,
                a.activity_month
 ),
 cohort_size AS (
               SELECT 
                     cohort_month,
                     COUNT(*) AS cohort_size
               FROM customer_first_purchase
               GROUP BY cohort_month
 )
       
 SELECT 
       ca.cohort_month,
       ca.months_since_first_purchase,
       cs.cohort_size,
       ca.active_customers,
       
       ROUND(
             ca.active_customers * 100.0 / cs.cohort_size, 2
       ) AS retention_rate_pct
 FROM cohort_activity ca
 JOIN cohort_size cs
      ON ca.cohort_month = cs.cohort_month
ORDER BY      
      ca.cohort_month,
      ca.months_since_first_purchase;

USE retail_intelligence;
##PRODUCT INTELLIGENCE
# Market basket analysis
SELECT
      a.StockCode AS product_1,
      MAX(a.Description) AS product_1_name,
      b.StockCode AS product_2,
      MAX(b.Description) AS product_2_name,
      COUNT(DISTINCT a.InvoiceNo) AS invoices_together
FROM retail_staging a
JOIN retail_staging b 
      ON a.InvoiceNo = b.InvoiceNo
      AND a.StockCode < b.StockCode
WHERE a.CustomerID IS NOT NULL
      AND a.Quantity > 0
      AND a.UnitPrice > 0
      AND UPPER(TRIM(a.StockCode)) NOT IN ('DOT', 'POST', 'M')
      AND b.CustomerID IS NOT NULL
      AND b.Quantity > 0
      AND b.UnitPrice > 0
      AND UPPER(TRIM(b.StockCode)) NOT IN ('DOT', 'POST', 'M')
GROUP BY
       a.StockCode,
       b.StockCode
HAVING COUNT(DISTINCT a.InvoiceNo) >= 10
ORDER BY invoices_together DESC
LIMIT 20;

CREATE TEMPORARY TABLE basket_items AS
SELECT DISTINCT
    InvoiceNo,
    StockCode,
    Description
FROM retail_staging
WHERE CustomerID IS NOT NULL
    AND Quantity > 0
    AND UnitPrice > 0
    AND UPPER(TRIM(StockCode)) NOT IN ('DOT', 'POST', 'M');


SHOW INDEX FROM retail_staging;
SHOW INDEX FROM retail_staging;

CREATE INDEX idx_invoice
ON retail_staging(InvoiceNo);

CREATE TEMPORARY TABLE basket_items AS
SELECT distinct  
       InvoiceNo,
       StockCode,
       Description
FROM retail_staging
WHERE CustomerID IS NOT NULL
       AND Quantity > 0
       AND UnitPrice > 0
       AND UPPER(TRIM(StockCode)) NOT IN ('DOT', 'POST', 'M');

SELECT COUNT(*)
FROM retail_staging;

SELECT COUNT(*)
FROM retail_staging
WHERE CustomerID IS NOT NULL
       AND Quantity > 0
       AND UnitPrice > 0;

SELECT COUNT(*)
FROM retail_staging
WHERE CustomerID IS NOT NULL
       AND Quantity > 0
       AND UnitPrice > 0
       AND StockCode NOT IN ('DOT', 'POST', 'M');

SELECT COUNT(*) AS total_rows,
       COUNT(DISTINCT CONCAT(InvoiceNo, '-', StockCode)) AS unique_invoice_products
FROM retail_staging
WHERE CustomerID IS NOT NULL
       AND Quantity > 0
       AND UnitPrice > 0
       AND StockCode NOT IN ('DOT', 'POST', 'M');

CREATE TEMPORARY TABLE basket_items AS 
SELECT DISTINCT
               InvoiceNo,
               StockCode
FROM retail_staging
WHERE CustomerID IS NOT NULL
       AND Quantity > 0
       AND UnitPrice > 0
       AND StockCode NOT IN ('DOT', 'POST', 'M');


CREATE INDEX idx_basket_invoice
ON basket_items(InvoiceNo);

SELECT
      a.StockCode AS product_1,
      b.StockCode AS product_2,
      COUNT(*) AS invoices_together
FROM basket_items a
JOIN basket_items b
     ON a.InvoiceNo = b.InvoiceNo
     AND a.StockCode < b.StockCode
GROUP BY
     a.StockCode,
     b.StockCode
HAVING COUNT(*) >= 10
ORDER BY invoices_together DESC
LIMIT 20;     

CREATE TABLE basket_items_work AS
SELECT InvoiceNo, StockCode
FROM basket_items;

CREATE INDEX idx_work_invoice
ON basket_items_work(InvoiceNo);
      
CREATE TABLE basket_items_work_2 AS
SELECT InvoiceNo, StockCode
FROM basket_items_work;

CREATE INDEX idx_work2_invoice
ON basket_items_work_2(InvoiceNo);

SELECT
      a.StockCode AS product_1,
      b.StockCode AS product_2,
      COUNT(*) AS invoices_together
FROM basket_items_work a
JOIN basket_items_work_2 b
     ON a.InvoiceNo = b.InvoiceNo
     AND a.StockCode < b.StockCode
GROUP BY
     a.StockCode,
     b.StockCode
HAVING COUNT(*) >= 10
ORDER BY invoices_together DESC
LIMIT 20;     


CREATE INDEX idx_work_invoice_stock
ON basket_items_work(InvoiceNo, StockCode);

CREATE INDEX idx_work2_invoice_stock
ON basket_items_work_2(InvoiceNo, StockCode);

EXPLAIN
SELECT
      a.StockCode,
      b.StockCode
FROM basket_items_work a
JOIN basket_items_work_2 b 
     ON a.InvoiceNo = b.InvoiceNo
     AND a.StockCode < b.StockCode;
     
  SELECT
        MAX(product_count) AS largest_basket,
        AVG(product_count) AS average_basket,
        SUM(product_count * (product_count - 1)/2) AS estimed_pairs
FROM(
    SELECT
         InvoiceNo,
         COUNT(*) AS product_count
    FROM basket_items_work
    GROUP BY InvoiceNo
)AS invoice_baskets;

SELECT
     InvoiceNo,
     COUNT(*) AS product_count
FROM basket_items_work
GROUP BY InvoiceNo
ORDER BY product_count DESC
LIMIT 10;     

SELECT
      InvoiceNo,
      COUNT(*) AS transaction_lines,
      COUNT(DISTINCT StockCode) AS distincts_products,
      SUM(Quantity) AS total_units,
      SUM(Quantity * UnitPrice) AS invoice_revenue,
      COUNT(DISTINCT CustomerID) AS customers
FROM retail_staging
WHERE InvoiceNo = '576339'
GROUP BY InvoiceNo;

SELECT 
      SUM(product_count * (product_count - 1)/2) AS top_10_pairs
FROM(
    SELECT COUNT(*) AS product_count
    FROM basket_items_work
    GROUP BY InvoiceNo
    ORDER BY product_count DESC
    LIMIT 10
) AS largest_baskets;      

SELECT COUNT(DISTINCT StockCode) AS distinct_products
FROM basket_items_work;

SELECT
       StockCode,
       COUNT(*) AS invoice_frequency
FROM basket_items_work
GROUP BY StockCode
ORDER BY invoice_frequency DESC;  


## Quantify the frequent cuttoff
SELECT
      COUNT(*) AS product_appearing_100_plus,
      SUM(invoice_frequency) AS total_product_invoice_occurrences
FROM (
     SELECT
            StockCode,
            COUNT(*) AS invoice_frequency
     FROM basket_items_work
     GROUP BY StockCode
     HAVING COUNT(*) >= 100 
)AS frequent_products;

#CREATE THE FREQUENT-PRODUCT TABLE
CREATE TABLE frequent_products AS 
SELECT 
      StockCode,
      COUNT(*) AS invoice_frequency
FROM basket_items_work
GROUP BY StockCode
HAVING COUNT(*) >= 100;      

CREATE INDEX idx_frequent_stock
ON frequent_products(StockCode);

DROP TABLE frequent_product;


SELECT
      COUNT(*) AS eligible_invoices,
      SUM(product_count) AS total_frequent_product_occurrences,
      MAX(product_count) AS largest_frequent_basket
FROM (
      SELECT
            b.InvoiceNo,
            COUNT(*) AS product_count
      FROM basket_items_work b
      JOIN frequent_products f
           ON b.StockCode = f.StockCode
      GROUP BY b.InvoiceNo
      HAVING COUNT(*) >= 2
) AS basket_summary;      

##quantify the remaining pair workload
SELECT 
      SUM(product_count*(product_count - 1)/2) AS estimated_pair_occurrences
FROM(
     SELECT
           b.InvoiceNo,
           COUNT(*) AS product_count
     FROM basket_items_work b
     JOIN frequent_products f 
         ON b.StockCode = f.StockCode
     GROUP BY b.InvoiceNo
     HAVING COUNT(*) >= 2
)AS basket_summary;

CREATE TABLE frequent_basket_items AS
SELECT 
      b.InvoiceNo,
      b.StockCode
FROM basket_items_work b
JOIN frequent_products f 
     ON b.StockCode = f.StockCode;     

CREATE INDEX idx_frequent_invoice_stock
ON frequent_basket_items(InvoiceNo, StockCode);

EXPLAIN
SELECT
      a.StockCode AS product_1,
      b.StockCode AS product_2,
      COUNT(*) AS invoices_together
FROM frequent_basket_items a
JOIN frequent_basket_items b
     ON a.InvoiceNo = b.InvoiceNo
     AND a.StockCode < b.StockCode
GROUP BY 
      a.StockCode,
      b.StockCode
HAVING COUNT(*) >= 10
ORDER BY invoices_together DESC
LIMIT 20;      


SELECT
      a.StockCode AS product_1,
      b.StockCode AS product_2,
      COUNT(*) AS invoices_together
FROM frequent_basket_items a
JOIN frequent_basket_items b
     ON a.InvoiceNo = b.InvoiceNo
     AND a.StockCode < b.StockCode
GROUP BY 
      a.StockCode,
      b.StockCode
HAVING COUNT(*) >= 10
ORDER BY invoices_together DESC
LIMIT 20;

##calculating the association strength
SELECT
      StockCode,
      MAX(Description) AS product_description
FROM retail_staging
WHERE StockCode IN (
       '22386', '85099B', '22697', '22699', '22726', '22727',
       '20725', '22384', '22383', '20727', '82482', '82494L',
       '22382', '23300', '23301', '22698', '21733', '85123A',
       '20728', '23203', '23209', '22086', '22910'
)      
GROUP BY StockCode
ORDER BY StockCode;

## INVESTIGATING THE INCONSISTENT DESCRIPTIONS
SELECT
      StockCode,
      Description,
      COUNT(*) AS transaction_lines
FROM retail_staging
WHERE StockCode IN('23203', '23209', '85123A')
GROUP BY 
      StockCode,
      Description
ORDER BY 
      StockCode,
      transaction_lines DESC;

SELECT
      StockCode,
      invoice_frequency
FROM frequent_products
WHERE StockCode IN('22386', '85099B');      

CREATE TABLE top_product_pairs AS
SELECT 
      a.StockCode AS product_1,
      b.StockCode AS product_2,
      COUNT(*) AS invoices_together
FROM frequent_basket_items a
JOIN frequent_basket_items b
     ON a.InvoiceNo = b.InvoiceNo
     AND a.StockCode < b.StockCode
GROUP BY
       a.StockCode,
       b.StockCode
HAVING COUNT(*) >= 10
ORDER BY invoices_together DESC
LIMIT 20;

CREATE TABLE top_product_pairs AS
SELECT '22386' AS product_1, '85099B' AS product_2, 546 AS invoices_together
UNION ALL SELECT '22697', '22699', 541
UNION ALL SELECT '22726', '22727', 530
UNION ALL SELECT '20725', '22384', 523
UNION ALL SELECT '20725', '22383', 519
UNION ALL SELECT '20725', '20727', 517
UNION ALL SELECT '82482', '82494L', 468
UNION ALL SELECT '23203', '85099B', 468
UNION ALL SELECT '20725', '22382', 467
UNION ALL SELECT '20727', '22383', 465
UNION ALL SELECT '20727', '22384', 464
UNION ALL SELECT '23300', '23301', 463
UNION ALL SELECT '22697', '22698', 460
UNION ALL SELECT '20725', '20728', 459
UNION ALL SELECT '21733', '85123A', 457
UNION ALL SELECT '20728', '22383', 452
UNION ALL SELECT '22086', '22910', 451
UNION ALL SELECT '22382', '22383', 447
UNION ALL SELECT '23203', '23209', 443
UNION ALL SELECT '22698', '22699', 436;

SELECT
      p.product_1,
      p.product_2,
      p.invoices_together,
      ROUND(
           p.invoices_together / 16700 * 100, 2
      )AS support_pct,
      
      ROUND(
            p.invoices_together / f1.invoice_frequency * 100, 2
      )AS confidence_1_to_2_pct,
      
      ROUND(
            p.invoices_together / f2.invoice_frequency * 100, 2
      )AS confidence_2_to_1_pct,
      
      ROUND(
            p.invoices_together * 16700.0 / (f1.invoice_frequency * f2.invoice_frequency), 2
      )AS lift
FROM top_product_pairs p
JOIN frequent_products f1
     ON p.product_1 = f1.StockCode
JOIN frequent_products f2
     ON p.product_2 = f2.StockCode
ORDER BY lift DESC;     


##
CREATE TABLE market_basket_analysis AS SELECT p.product_1,
    p.product_2,
    p.invoices_together,
    ROUND(p.invoices_together / 16700 * 100, 2) AS support_pct,
    ROUND(p.invoices_together / f1.invoice_frequency * 100,
            2) AS confidence_1_to_2_pct,
    ROUND(p.invoices_together / f2.invoice_frequency * 100,
            2) AS confidence_2_to_1_pct,
    ROUND(p.invoices_together * 16700.0 / f2.invoice_frequency * f2.invoice_frequency,
            2) AS lift FROM
    top_product_pairs p
        JOIN
    frequent_products f1 ON p.product_1 = f1.StockCode
        JOIN
    frequent_products f2 ON p.product_2 = f2.StockCode;

SELECT COUNT(*) AS saved_associations
FROM market_basket_analysis;














