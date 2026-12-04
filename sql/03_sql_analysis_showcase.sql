/*
PROJECT: Retail Sales Intelligence
File: 03_sql_analysis_showcase.sql

PURPOSE:
1.Sales Performance
2.Customer Segmentation
3.Revenue Concentration
4.Market Basket Analysis

DATABASE: retail_intelligence
*/

USE retail_intelligence;

/*===============================================
=================
          1.MONTHLY SALES PERFORMANCE
=================================================
================== */ 

SELECT
      InvoiceYear,
      InvoiceMonth,
      SUM(Revenue) AS MonthlyRevenue,
      COUNT(DISTINCT InvoiceNo) AS TotalOrders
FROM retail_staging
WHERE Quantity > 0
      AND UnitPrice > 0
GROUP BY InvoiceYear, InvoiceMonth
ORDER BY InvoiceYear, InvoiceMonth;             


/*===============================================
================
          2.CUSTOMER SEGMENTATION
=================================================
================== */

WITH customer_orders AS (
      SELECT
            CustomerID,
            COUNT(DISTINCT InvoiceNo) AS InvoiceCount,
            SUM(Revenue) AS CustomerRevenue
      FROM retail_staging
      WHERE CustomerID IS NOT NULL
            AND UnitPrice > 0
            AND Quantity > 0
            AND StockCode NOT IN ('DOT', 'POST', 'M')     
      GROUP BY CustomerID                  
),
customer_segments AS(
    SELECT
          CustomerID,
          InvoiceCount,
          CustomerRevenue,
            CASE
                    WHEN InvoiceCount >= 6  THEN 'Frequent'
                    WHEN InvoiceCount BETWEEN 2 AND 5 THEN 'Occasional Repeat'
                    ELSE 'One-Time'
            END AS CustomerSegment
    FROM customer_orders        
)      
SELECT
      CustomerSegment,
      COUNT(*) AS TotalCustomers,
      SUM(InvoiceCount) AS TotalInvoices,
      ROUND(SUM(CustomerRevenue), 2) AS SegmentRevenue
FROM customer_segments
GROUP BY CustomerSegment
ORDER BY SegmentRevenue DESC;


/*===============================================
================
            3.CUSTOMER REVENUE CONCENTRATION
=================================================
================== */

WITH customer_revenue AS (
    SELECT
          CustomerID,
          ROUND(SUM(Revenue), 2) AS TotalRevenue
    FROM retail_staging
    WHERE CustomerID IS NOT NULL
          AND UnitPrice > 0
          AND Quantity > 0
          AND StockCode NOT IN ('DOT', 'POST', 'M')      
    GROUP BY CustomerID      
),
ranked_customers AS (
    SELECT
          CustomerID,
          TotalRevenue,
          SUM(TotalRevenue) OVER (
            ORDER BY TotalRevenue DESC
          )AS CumulativeRevenue,
          sum(TotalRevenue) OVER() AS OverallRevenue
    FROM customer_revenue      
)
SELECT
      CustomerID,
      TotalRevenue,
      ROUND(CumulativeRevenue, 2) AS CumulativeRevenue,
      ROUND((CumulativeRevenue / OverallRevenue) * 100, 2) AS CumulativeRevenuePercentage
FROM ranked_customers
ORDER BY TotalRevenue DESC;

/*===============================================
================
            4.MARKET BASKET ANALYSIS
=================================================
================== */

SELECT
      product_1,
      product_2,
      invoices_together,
      confidence_1_to_2_pct,
      confidence_2_to_1_pct,
      lift
FROM market_basket_analysis
ORDER BY Lift DESC
LIMIT 10;