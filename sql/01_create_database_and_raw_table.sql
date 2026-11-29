CREATE DATABASE IF NOT EXISTS retail_intelligence;
USE retail_intelligence;

-- Staging table: preserve source rows without applying cleaning assumptions.
-- A surrogate key identifies imported rows; InvoiceNo alone is not a row key.
CREATE TABLE IF NOT EXISTS online_retail_raw (
    raw_row_id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    InvoiceNo VARCHAR(20) NOT NULL,
    StockCode VARCHAR(20) NOT NULL,
    Description VARCHAR(255) NULL,
    Quantity INT NOT NULL,
    InvoiceDate DATETIME NOT NULL,
    UnitPrice DECIMAL(10,2) NOT NULL,
    CustomerID INT NULL,
    Country VARCHAR(100) NOT NULL,
    PRIMARY KEY (raw_row_id),
    INDEX idx_raw_invoice_date (InvoiceDate),
    INDEX idx_raw_customer (CustomerID),
    INDEX idx_raw_stock_code (StockCode),
    INDEX idx_raw_country (Country)
) ENGINE=InnoDB;

-- Import into this staging table only after checking the workbook's actual
-- headers, sheet name, date format, and column types.
-- Keep the original Excel file unchanged.
