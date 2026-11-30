# Retail Sales Intelligence Project

## Overview

An end-to-end data analytics project exploring retail transaction data to uncover sales trends, customer purchasing behaviour, product performance, and purchasing associations.

This project uses the UCI Online Retail dataset and combines Python, MySQL, and Power BI to transform raw transactional data into actionable business insights.

## Business Objectives

- Analyse overall sales performance and revenue trends.
- Identify top-performing products and countries.
- Understand customer purchasing frequency and revenue contribution.
- Investigate customer revenue concentration.
- Discover product purchasing associations using market basket analysis.
- Develop an interactive dashboard to support data-driven decision-making.

## Tools & Technologies

| Tool | Purpose |
|---|---|
| Python | Data profiling, preparation and transformation |
| MySQL | Data storage, SQL querying and analysis |
| Power BI | Interactive dashboard development and visualisation |
| Excel | Initial data inspection |
| Visual Studio Code | Development and project documentation |

## Dataset

The project uses the UCI Online Retail dataset, covering transactions between December 2010 and December 2011.

- **Original records:** 541,909
- **Original columns:** 8
- **Source:** UCI Machine Learning Repository

## Analytical Workflow

1. **Data Profiling & Preparation** — Identified data quality issues and prepared the staging dataset using Python.
2. **Database Import & Validation** — Imported the prepared dataset into MySQL and validated record counts and data integrity.
3. **SQL Analysis** — Investigated sales performance, customer behaviour, revenue concentration, product performance and product associations.
4. **Dashboard Development** — Built interactive Power BI report pages to explore sales and customer/product insights.
5. **Validation & Documentation** — Compared key dashboard metrics with SQL results and documented methodology, findings and limitations.

## Key Findings

| Metric | Result |
|---|---:|
| Sales Revenue | £10,666,684.54 |
| Orders | 19,960 |
| Units Sold | 5,588,372 |
| Identifiable Customers | 4,335 |
| November 2011 Revenue | £1,509,496.33 |

### Customer Segmentation

| Segment | Customers | Revenue Contribution |
|---|---:|---:|
| Frequent customers | 865 | 66.07% |
| Occasional repeat customers | 1,965 | 26.75% |
| One-time customers | 1,505 | 7.18% |

Frequent customers contributed the largest share of identifiable-customer revenue, highlighting the importance of customer retention.

### Geographic Performance

The United Kingdom accounted for approximately 85.16% of revenue under the customer and product analysis filters.

### Market Basket Analysis

Market basket analysis identified strong product purchasing associations, including associations involving Regency teacup products.

These findings suggest potential opportunities for product bundling and cross-selling.

## Power BI Dashboard

The dashboard contains two analytical report pages:

- **Sales Overview:** Overall revenue, orders, units sold, monthly trends, top countries, top products and hourly sales patterns.
- **Customer & Product Analysis:** Customer segmentation, customer revenue contribution, top customers, product associations and purchase confidence.

The dashboard includes interactive Year and Month slicers.

<img width="889" height="580" alt="dashboard_overview" src="https://github.com/user-attachments/assets/5ea9ed7f-1e2f-4bf5-af3e-cca39580179e" />


## Dashboard Preview
![Retail Sales Intelligence Dashboard]
(screenshots/dashboard_overview.png)

## Business Recommendations

- Strengthen customer retention through loyalty initiatives and targeted promotions.
- Encourage one-time customers to make repeat purchases.
- Explore product bundling and cross-selling using purchasing associations.
- Investigate international markets for potential growth.
- Use sales trends to support inventory and operational planning.

## Limitations

- The dataset represents historical transactions from 2010–2011.
- Missing CustomerID values limit customer-level analysis.
- Product costs are unavailable, so profitability cannot be calculated.
- Product associations do not establish causation.

## Project Structure

```text
retail-sales-intelligence-starter/
│
├── data/
├── docs/
├── scripts/
├── sql/
└── README.md
```

## Project Deliverables

- Python data preparation scripts
- MySQL analytical queries
- Interactive Power BI dashboard
- Data quality documentation
- Data dictionary
- Project documentation

## Conclusion

This project demonstrates an end-to-end data analytics workflow involving data preparation, SQL analysis, data validation and business intelligence visualisation.

It highlights how structured analysis of transactional data can support business decisions related to sales performance, customer retention, product strategy and market opportunities.
