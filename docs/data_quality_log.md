# Data Quality and Cleaning Decision Log

Record each issue before applying a transformation.

|Date|Issue|Evidence / affected rows|Decision|Reason|Validation performed|
|-|-|-|-|-|-|
|||||||

Do not silently remove cancellation lines, negative quantities, missing customer IDs, or duplicate candidates. Investigate and document their business meaning first.



# Data Quality Investigation Log



## 1\. Project Overview



**Project:** Retail Sales Intelligence System

**Dataset:** UCI Online Retail Dataset

**Source:** UCI Machine Learning Repository

**Original file:** `Online Retail.xlsx`



### Investigation Objective



The purpose of this investigation is to assess the quality and reliability of the raw retail transaction data before performing cleaning, transformation, SQL analysis, and visualization.



The investigation focuses on:

\- Missing values

\- Duplicate records

\- Cancelled invoices

\- Negative quantities

\- Negative and zero unit prices

\- Potential operational adjustments

\- Data consistency and suitability for analysis



**Important:** The original raw dataset will remain unchanged. All cleaning decisions will be documented before implementation.



## 2\. Initial Data Quality Findings



The raw dataset contains **541,909 transaction-line records** and 8 columns.



| Data quality issue | Records | Observation |

|---|---:|---|

| Exact duplicate occurrences | 5,268 | Identical rows detected |

| Cancellation invoice rows | 9,288 | Invoice numbers begin with `C` |

| Negative quantities | 10,624 | Includes cancellations and other adjustments |

| Negative unit prices | 2 | Both relate to bad-debt adjustments |

| Zero unit prices | 2,515 | Mixed operational and other records |

| Missing descriptions | 1,454 | Product descriptions are unavailable |

| Missing CustomerIDs | 135,080 | Approximately 24.93% of records |



### 2.1 Dataset Observations



\- The dataset covers transactions from 1 December 2010 to 9 December 2011.

\- There are 25,900 unique invoice numbers.

\- There are 4,070 unique stock codes.

\- There are 38 countries represented.



### 2.2 Initial Interpretation



The investigation identified several issues requiring careful treatment:



1\. **Missing CustomerIDs:** A significant portion of records cannot be linked to a known customer. These records should not automatically be deleted.

2\. **Duplicate records:** Duplicate occurrences require further investigation before deciding whether removal is appropriate.

3\. **Cancellations:** All 9,288 cancellation-prefixed invoice rows have negative quantities.

4\. **Negative quantities:** Of the 10,624 negative-quantity records, 1,336 do not have a cancellation invoice prefix.

5\. **Negative unit prices:** Both records are labelled `Adjust bad debt`, suggesting accounting adjustments rather than ordinary product sales.

6\. **Zero unit prices:** These records have mixed descriptions and quantities, so they should not all be assumed to represent free products.



**Preliminary decision:** Preserve all original records. Investigate and classify unusual transactions before defining cleaning rules.



## 3\. Investigation of Negative Quantities



A total of 10,624 records contain negative quantities.



### 3.1 Cancellation Transactions



\- 9,288 negative-quantity records have invoice numbers beginning with `C`.

\- All 9,288 cancellation-prefixed records have negative quantities.

\- No cancellation-prefixed records were found with non-negative quantities.



These records are classified as cancellation transactions and will be analysed separately from ordinary sales.



### 3.2 Negative Quantities Without Cancellation Prefixes



A further 1,336 records contain negative quantities but do not have invoice numbers beginning with `C`.



Investigation revealed:



\- All 1,336 records have a unit price of zero.

\- All 1,336 records have missing CustomerIDs.

\- 862 records have missing descriptions.

\- Other descriptions include `check`, `damages`, `damaged`, `thrown away`, `missing`, and `Unsaleable, destroyed.`



### 3.3 Interpretation



These records appear to represent operational or inventory adjustments, including possible damaged stock, stock checks, write-offs, and other corrections.



However, the available descriptions do not establish the exact purpose of every record.



Their calculated transaction value (Quantity × UnitPrice) is zero.



**Preliminary decision:**

\- Preserve these records in the raw dataset.

\- Classify them separately from ordinary customer sales.

\- Exclude them from standard sales calculations through documented analytical filters rather than deleting them.





## 4\. Investigation of Unit Prices



### 4.1 Negative Unit Prices



Two records contain negative unit prices.



Both records:

\- Have the description `Adjust bad debt`.

\- Have invoice numbers `A563186` and `A563187`.

\- Have a unit price of -11,062.06.

\- Have missing CustomerIDs.



These appear to be accounting adjustments rather than ordinary product sales.



**Decision:** Preserve these records but exclude them from standard product sales calculations.



### 4.2 Zero Unit Prices



A total of 2,515 records have a unit price of zero.



Further investigation revealed:

\- 1,336 records have negative quantities.

\- 1,179 records have positive quantities.

\- All 2,515 records lack a cancellation invoice prefix.

\- 2,475 records have missing CustomerIDs.

\- 1,454 records have missing descriptions.



Descriptions include operational labels such as `check`, `damages`, `damaged`, `found`, and `adjustment`, alongside product descriptions and missing values.



### 4.3 Interpretation



Zero-price records are not necessarily ordinary free-product sales. They may represent operational adjustments, internal movements, promotional activity, or incomplete transaction information.



The available data does not establish the purpose of every record.



**Decision:**

\- Preserve all zero-price records in the raw dataset.

\- Exclude zero-price records from standard revenue calculations where appropriate.

\- Investigate their role separately when analysing quantities and stock movements.

\- Do not automatically classify all positive-quantity zero-price records as free products.



## 5\. Investigation of Duplicate Records



The investigation identified 5,268 exact duplicate occurrences using pandas `duplicated()`.



The sample records revealed repeated transaction lines with identical values, including invoice numbers, stock codes, descriptions, quantities, dates, prices, customer IDs, and countries.



### 5.1 Interpretation



An exact duplicate does not automatically mean that a transaction is erroneous.



Some repeated transaction lines may represent legitimate repeated entries, while others may be accidental duplication.



### 5.2 Preliminary Decision



\- Preserve the original records.

\- Investigate duplicate groups before removal.

\- Compare invoice numbers, stock codes, quantities, prices, and timestamps.

\- Document the impact of any proposed duplicate-removal rule.



No duplicate records will be removed until their meaning and potential impact are understood.



## 6\. Investigation of Missing Values



The initial profiling identified missing values in two columns.



| Column | Missing records | Percentage |

|---|---:|---:|

| CustomerID | 135,080 | 24.93% |

| Description | 1,454 | 0.27% |



### 6.1 Missing CustomerIDs



Approximately one-quarter of the dataset has no CustomerID.



This means a significant number of transaction lines cannot be directly associated with a known customer.



Potential analytical impact:

\- Customer segmentation may exclude these records.

\- Customer lifetime value calculations may be affected.

\- Customer retention analysis may have incomplete coverage.

\- Overall sales analysis can still include valid transactions without CustomerIDs.



**Decision:** Do not automatically remove records with missing CustomerIDs. Retain them for overall sales analysis while excluding them from customer-specific analysis where identification is required.



### 6.2 Missing Descriptions



A total of 1,454 records have missing product descriptions.



StockCode may still be available for identifying some of these products.



**Decision:** Preserve the records and investigate whether StockCode can provide sufficient product identification. Do not invent or automatically fill missing descriptions.



## 7\. Investigation Conclusion



The initial data quality investigation identified several issues that require controlled treatment before analytical processing.



The major findings include:



\- A substantial number of missing CustomerIDs.

\- Exact duplicate transaction-line occurrences.

\- Cancellation transactions.

\- Negative quantities associated with both cancellations and operational adjustments.

\- Negative unit prices associated with bad-debt adjustments.

\- Zero-price records with mixed purposes.

\- Missing product descriptions.







### 7.1 Data Handling Principles



The following principles will guide the next stage of the project:



1\. The original raw dataset must remain unchanged.

2\. Unusual transactions must be investigated before exclusion.

3\. Cleaning decisions must be documented and reproducible.

4\. Missing values must be handled according to analytical requirements.

5\. Cancellation and operational adjustment records must be distinguished from ordinary sales.

6\. Sales revenue must be calculated using Quantity × UnitPrice.

7\. Revenue must not be described as profit because the dataset does not contain product cost information.



### 7.2 Next Stage



The next stage is to develop a reproducible Python data-cleaning and transformation process.



This process will produce a cleaned analytical dataset while preserving the original data and documenting all exclusions, transformations, and classification rules.



\### 7.3 Manual Transaction Investigation



\*\*Finding:\*\* The Manual category (`StockCode = 'M'`) contains 572 records:



\- 328 Standard Transactions with total revenue of £78,112.82.

\- 244 Cancellations with total revenue of -£146,784.46.

\- Net revenue: -£68,671.64.



\*\*Further investigation:\*\* Invoice 548813 was compared with cancellation invoice C548830. All four transaction lines matched by unit price, with quantities exactly reversed.



\- Original invoice revenue: £4,037.77.

\- Cancellation revenue: -£4,037.77.

\- Combined revenue: £0.00.



\*\*Decision:\*\* Retain all Manual records in the raw and staging datasets. Exclude Manual entries from merchandise-sales analysis unless a separate business definition justifies their inclusion.



\*\*Reason:\*\* Manual entries are not ordinary merchandise transactions and can contain significant financial adjustments and reversals.



\### Cancellation-to-Original Matching Investigation



A further investigation was conducted to identify possible original transactions corresponding to the 244 Manual cancellation records.



Candidate matching was performed using the following conditions:



1\. Matching StockCode.

2\. Matching UnitPrice.

3\. Opposite transaction quantities.

4\. Original transaction date on or before the cancellation date.

5\. Original transaction classified as a Standard Transaction.



\*\*Matching results:\*\*



| Candidate original lines | Cancellation records |

|---|---:|

| 0 | 194 |

| 1 | 40 |

| 2 | 7 |

| 4 | 1 |

| 5 | 1 |

| 13 | 1 |

| \*\*Total\*\* | \*\*244\*\* |



The investigation identified 50 cancellation records with at least one possible original match, while 194 had no candidate under the applied matching conditions.



A separate aggregation identified 72 distinct candidate original transaction lines. Some original lines appeared as candidates for multiple cancellation records.



\*\*Investigation conclusion:\*\*



Matching StockCode, UnitPrice, quantity and transaction date provides possible relationships but does not conclusively establish that a particular transaction was reversed by a particular cancellation.



Records without candidate matches cannot automatically be classified as cancellations with no original transaction, since the matching conditions may not capture every possible relationship.



All Manual records will therefore be retained in the dataset. No automatic deletion or definitive original-cancellation pairing will be performed based solely on these matching results.


\## 8. Data Transformation and Feature Engineering



\### 8.1 Data Type Transformations

\- Converted `InvoiceNo` and `StockCode` to string data types.

\- Converted `CustomerID` to nullable integer (`Int64`) to preserve missing values without treating customer identifiers as decimals.

\- Converted `InvoiceDate` to datetime.

\- No invalid dates were detected.



\### 8.2 Revenue Calculation

Created a `Revenue` column using:



`Revenue = Quantity × UnitPrice`



The calculated total across all records is £9,747,747.934. This figure includes cancellations and adjustments and is not treated as final net sales or profit.



\### 8.3 Date Features

Created the following analytical columns:

\- InvoiceYear

\- InvoiceMonth

\- InvoiceDay

\- InvoiceHour

\- InvoiceDayName



These features support time-based sales analysis.



\### 8.4 Transaction Classification

Created the `TransactionType` column with the following classifications:



| Transaction Type | Records |

|---|---:|

| Standard Transaction | 531,285 |

| Cancellation | 9,288 |

| Operational Adjustment | 1,336 |

| Total | 541,909 |



Classification rules:

\- Cancellation: InvoiceNo begins with `C`.

\- Operational Adjustment: Negative quantity without a cancellation prefix.

\- Standard Transaction: All remaining records.



These classifications preserve unusual records for further investigation rather than deleting them prematurely.



\### 8.5 Final Staging Dataset

Saved the engineered dataset to:



`data/processed/retail\_staging.csv`



Validation results:

\- Records: 541,909

\- Columns: 17

\- Duplicate occurrences retained: 5,268

\- Transaction classifications reconcile to the original record count.

\- CSV successfully reloaded and validated.



The staging dataset retains the original transaction records and is not yet restricted to valid sales for business reporting.





