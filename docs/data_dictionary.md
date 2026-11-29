# Initial Data Dictionary (to verify against the downloaded workbook)

| Field | Expected meaning | Initial type recommendation | Notes to verify |
|---|---|---|---|
| InvoiceNo | Invoice identifier | VARCHAR(20) | Prefix `C` identifies cancellation records |
| StockCode | Product/item code | VARCHAR(20) | Keep as text; codes may contain letters |
| Description | Product description | VARCHAR(255) | May contain missing values |
| Quantity | Units on this transaction line | INT | Investigate negative values |
| InvoiceDate | Transaction date/time | DATETIME | Parse and verify date range |
| UnitPrice | Unit price in GBP | DECIMAL(10,2) | Investigate zero/negative values |
| CustomerID | Customer identifier | INT NULL | Missing values are possible |
| Country | Customer country | VARCHAR(100) | Check spelling/whitespace variants |

**Important:** This is a starting hypothesis, not a substitute for inspecting the actual file. Update it after profiling.
