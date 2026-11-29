# Retail Sales Intelligence Project

## 1. Project Overview

### 1.1 Introduction

The Retail Sales Intelligence Project is an end-to-end data analytics project based on the UCI Online Retail dataset. The project explores historical retail transactions to identify sales trends, understand customer purchasing behaviour, evaluate product performance, and uncover relationships between products purchased together.

The project combines data preparation, SQL-based analysis, and interactive business intelligence visualisation to transform raw transaction data into actionable business insights.

### 1.2 Project Objectives

The main objectives are to:

- Prepare and validate raw retail transaction data for analysis.
- Analyse sales performance across time, countries, and products.
- Examine customer purchasing frequency and revenue contribution.
- Identify frequently purchased products and product associations.
- Build an interactive Power BI dashboard to communicate key findings.
- Develop practical recommendations supported by the analysis.

### 1.3 Tools and Technologies

- **Python:** Data preparation and exploratory data profiling.
- **MySQL:** Data storage, querying, validation, and analytical SQL.
- **Power BI:** Interactive dashboards and data visualisation.
- **Excel:** Initial inspection of the source dataset.
- **Visual Studio Code:** Project files and documentation.

## 2. Dataset and Data Preparation

### 2.1 Dataset Description

The project uses the UCI Online Retail dataset, which contains historical transactions from a UK-based online retailer between December 2010 and December 2011.

The original dataset contains **541,909 transaction records** and 8 columns:

- InvoiceNo
- StockCode
- Description
- Quantity
- InvoiceDate
- UnitPrice
- CustomerID
- Country

### 2.2 Data Quality Assessment

An initial data profiling exercise was conducted to understand the condition of the raw dataset before analysis.

The following issues were identified:

| Data quality issue | Records |
|---|---:|
| Missing product descriptions | 1,454 |
| Missing customer IDs | 135,080 |
| Duplicate rows | 5,268 |
| Cancellation invoices | 9,288 |
| Negative quantities | 10,624 |
| Negative unit prices | 2 |
| Zero unit prices | 2,515 |

These findings were documented to guide data preparation and ensure that analytical decisions were based on an understanding of the source data.

### 2.3 Data Preparation

Python was used to prepare the dataset for further analysis.

The preparation process included:

- Profiling the original dataset.
- Identifying missing values and duplicate records.
- Creating a staging dataset with additional analytical columns.
- Calculating transaction revenue using Quantity multiplied by UnitPrice.
- Extracting invoice year, month, day, hour, and day name.
- Identifying cancellation records and negative-quantity transactions.
- Classifying transactions as Standard, Cancellation, or Operational Adjustment.

The resulting staging dataset retained all **541,909 original records**, including duplicate rows, to preserve the source transaction information for investigation. Duplicate records were identified and documented during profiling rather than automatically removed during staging. This approach maintained traceability to the original dataset while allowing subsequent analyses to apply appropriate filtering and deduplication rules where necessary.

### 2.4 MySQL Data Import and Validation

The prepared dataset was imported into the `retail_intelligence` MySQL database.

The main staging table, `retail_staging`, contained 541,909 records after import.

Validation checks confirmed:

- Total imported records: 541,909.
- Unique transaction IDs: 541,909.
- Missing Revenue values: 0.
- Non-null CustomerID records: 406,829.

The CustomerID field was kept nullable because missing customer identifiers were present in the original dataset.

The prepared data provided the foundation for the SQL analysis that followed.

## 3. SQL Analysis

### 3.1 Database and Analytical Approach

SQL analysis was performed in MySQL using the `retail_intelligence` database.

The project applied a range of SQL techniques to transform transaction records into meaningful business insights. These included:

- Filtering and sorting records using `WHERE` and `ORDER BY`.
- Aggregating data using `GROUP BY` and aggregate functions.
- Filtering aggregated results using `HAVING`.
- Combining related data using JOIN operations.
- Using subqueries and Common Table Expressions (CTEs) to organise complex analytical queries.
- Applying window functions for ranking and customer analysis.
- Creating temporary tables to support multi-step analyses.
- Using transactions and database validation techniques where appropriate.

These techniques supported the investigation of sales performance, customer purchasing behaviour, product performance, and market basket associations.

### 3.2 Sales Performance Analysis

Sales performance was evaluated using:

- Total sales revenue.
- Number of distinct invoices (orders).
- Total units sold.
- Revenue trends across months.
- Revenue contribution by country.

The overall sales baseline used the following conditions:

- Quantity greater than zero.
- UnitPrice greater than zero.

### 3.3 Customer Analysis

Customer analysis focused on identifiable customers and excluded operational stock codes.

The following conditions were applied:

- CustomerID IS NOT NULL
- Quantity > 0
- UnitPrice > 0
- StockCode NOT IN ('DOT', 'POST', 'M')

Customers were grouped according to the number of distinct invoices:

- **Frequent customers:** 6 or more invoices.
- **Occasional repeat customers:** 2–5 invoices.
- **One-time customers:** 1 invoice.

Additional analysis examined customer revenue contribution and revenue concentration.

### 3.4 Product and Market Basket Analysis

Product analysis examined revenue performance and purchasing relationships between products.

Market basket analysis involved:

- Identifying distinct invoice-product combinations.
- Determining frequently purchased products.
- Generating product pairs purchased within the same invoice.
- Calculating association metrics, including support, confidence, and lift.
- Ranking product associations for further investigation.

The analysis helped identify products that were frequently purchased together.
The association metrics were interpreted as follows:

- **Support:** Measures the proportion of invoices containing a particular product pair.
- **Confidence:** Measures the proportion of invoices containing one product that also contain the associated product.
- **Lift:** Measures how much more frequently two products occur together compared with what would be expected if their purchases were independent.

A lift value greater than 1 indicates a positive purchasing association, while a value close to 1 suggests little or no association beyond what would be expected under independence.
### 3.5 Data Filtering Considerations

Different analyses used different filtering rules depending on their objectives.

The overall sales baseline retained identifiable and unidentified customer transactions and operational stock codes, provided that Quantity and UnitPrice were positive.

Customer and product behaviour analyses applied additional exclusions to focus on identifiable customers and genuine merchandise transactions.

These distinctions were maintained when validating the SQL results against the Power BI dashboard.

## 4. Key Findings

### 4.1 Overall Sales Performance

The overall sales analysis produced the following results:

| Metric | Result |
|---|---:|
| Total Sales Revenue | £10,666,684.54 |
| Total Orders | 19,960 |
| Total Units Sold | 5,588,372 |
| Identifiable Customers | 4,335 |

November 2011 recorded the highest monthly sales revenue, reaching **£1,509,496.33**.

### 4.2 Geographic Performance

The United Kingdom was the leading market, contributing approximately **85.16%** of revenue under the customer and product analysis filters.

This indicates a strong concentration of sales within the retailer's domestic market.

### 4.3 Customer Segmentation

Customer segmentation revealed the following distribution:

| Customer Segment | Customers | Revenue | Revenue Contribution |
|---|---:|---:|---:|
| Frequent customers | 865 | £5,793,332.68 | 66.07% |
| Occasional repeat customers | 1,965 | £2,345,054.50 | 26.75% |
| One-time customers | 1,505 | £629,530.47 | 7.18% |

Frequent customers represented approximately 20% of identifiable customers but generated 66.07% of customer-segment revenue.

### 4.4 Customer Revenue Concentration

The customer concentration analysis showed that:

- 212 customers (4.89%) generated 50% of customer revenue.
- 1,136 customers (26.20%) generated 80% of customer revenue.
- 1,912 customers (44.11%) generated 90% of customer revenue.

This demonstrates that a relatively small proportion of customers accounted for a substantial share of revenue.

### 4.5 Product Associations

Market basket analysis identified strong purchasing associations between certain products.

Several of the strongest associations involved Regency teacup products, including StockCodes 22697, 22698, and 22699.

Some of these product pairs recorded lift values above 16, indicating that the products were purchased together substantially more often than would be expected if their purchases were independent.

These associations indicate potential opportunities for product bundling and cross-selling. They do not, by themselves, establish causation.

## 5. Power BI Dashboard

### 5.1 Dashboard Development

Power BI Desktop was used to develop an interactive dashboard connected to the MySQL `retail_intelligence` database.

The dashboard was organised into two report pages to separate overall sales performance from more focused customer and product analysis.

### 5.2 Sales Overview

The Sales Overview page presents the overall business performance.

It includes:

- KPI cards for Sales Revenue, Total Orders, Total Units Sold, and Total Customers.
- Monthly Sales Revenue trend.
- Top 10 Countries by Sales Revenue.
- Top 10 Products by Sales Revenue.
- Sales Revenue by Transaction Hour.
- Year and Month slicers for interactive filtering.

The page uses the overall sales baseline, allowing the user to explore the complete sales picture without the additional customer and stock-code exclusions.

### 5.3 Customer and Product Analysis

The second dashboard page focuses on more detailed customer and product insights.

It includes:

- Customer segmentation by purchase frequency.
- Revenue contribution by customer segment.
- Top customers by sales revenue.
- Product associations ranked by lift.
- Product purchase confidence.
- Sales revenue and transaction volume by hour.
- Monthly sales trends and interactive filters.

This page applies additional filtering to focus on identifiable customers and merchandise transactions.

### 5.4 Dashboard Validation

The dashboard's key metrics were compared against the corresponding SQL results.

The following overall metrics were validated:

| Metric | SQL Result | Power BI Result |
|---|---:|---:|
| Sales Revenue | £10,666,684.54 | £10,666,684.54 |
| Total Orders | 19,960 | 19,960 |
| Total Units Sold | 5,588,372 | 5,588,372 |
| Total Customers | 4,335 | 4,335 |

The monthly revenue for November 2011 was also validated at **£1,509,496.33**.

The validation confirmed that the dashboard's overall sales metrics agreed with the SQL analysis.

## 6. Business Recommendations

Based on the findings from the analysis, the following recommendations are proposed:

### 6.1 Customer Retention

The business should prioritise retaining frequent customers because they contribute a substantial share of customer revenue.

Loyalty programmes, personalised promotions, and targeted retention campaigns could help strengthen relationships with these customers.

### 6.2 Customer Growth

The business should develop strategies to encourage one-time customers to make repeat purchases.

Follow-up promotions, product recommendations, and targeted marketing campaigns could help improve customer retention and repeat purchasing.

### 6.3 Product Bundling and Cross-Selling

The strong product associations identified through market basket analysis provide opportunities for product bundling and cross-selling.

Products frequently purchased together could be promoted as complementary items to encourage additional purchases.

### 6.4 Geographic Market Opportunities

Given the strong concentration of revenue in the United Kingdom, the business could investigate opportunities to expand sales in other countries.

Further analysis of international customer demand and purchasing patterns would help identify promising markets.

### 6.5 Sales Planning

The monthly and hourly sales trends could support better inventory planning, promotional scheduling, and operational resource allocation.

## 7. Project Conclusion

The Retail Sales Intelligence Project demonstrates an end-to-end data analytics workflow, beginning with raw transaction data and progressing through data preparation, database management, SQL analysis, and interactive dashboard development.

The analysis identified important patterns in sales performance, customer purchasing behaviour, geographic revenue distribution, and product associations.

The Power BI dashboard provides an interactive way to explore these findings, while validation against MySQL ensures consistency in the reported metrics.

Overall, the project demonstrates how data analytics tools can transform transactional data into meaningful business intelligence that supports informed decision-making.

## 8. Project Limitations

The analysis has several limitations:

- The dataset covers a historical period from December 2010 to December 2011 and may not reflect current retail behaviour.
- Missing CustomerID values limit the extent of customer-level analysis.
- The dataset does not contain product acquisition costs, so profitability and profit margins could not be calculated.
- Product associations indicate purchasing relationships but do not establish causation.

These limitations should be considered when interpreting the findings and recommendations.

## 9. Project Deliverables

The project produced the following deliverables:

| Deliverable | Description |
|---|---|
| Python preprocessing scripts | Scripts used for data profiling, preparation, and transformation. |
| MySQL database | `retail_intelligence` database containing the imported retail data and analytical tables. |
| SQL analysis scripts | Queries used for sales, customer, product, and market basket analysis. |
| Power BI dashboard | Interactive dashboard saved as `Retail_Sales_Intelligence_Dashboard.pbix`. |
| Data quality log | Documentation of identified data quality issues and validation checks. |
| Data dictionary | Reference describing the dataset fields and their meanings. |
| Project documentation | Summary of the methodology, findings, recommendations, and limitations. |

These deliverables provide a record of the analytical workflow and make the project easier to review, reproduce, and extend.