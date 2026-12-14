# Retail Transaction Analysis

End-to-end analysis of **100,000 retail transactions** (April 2023 – April 2024) using **SQL Server**, **Python** and **Power BI**, covering sales performance, time trends, products, customers, payment methods, discounts and locations.

![Dashboard Overview](Screenshots/Overview.png)

## Objectives

- How much revenue was generated, and how does it change over time?
- Which product categories, weekdays and states bring in the most revenue?
- How loyal are the customers?
- Do higher discounts increase the quantity sold?

## Tools

| Tool | Used for |
|---|---|
| SQL Server (T-SQL) | Data loading, quality checks and business questions (CTEs, window functions, `CROSS APPLY`) |
| Python (pandas, NumPy, Matplotlib, Seaborn) | Data checks, feature engineering, exploration and charts |
| Power BI (DAX) | Interactive one-page dashboard |

## Dataset

100,000 rows and 10 columns:

| Column | Description |
|---|---|
| `TransactionDate` | Date of the transaction |
| `CustomerID` | Customer identifier |
| `ProductCategory` | Books, Clothing, Electronics or Home Decor |
| `ProductID` | Product code (A, B, C, D) |
| `StoreLocation` | Full store address |
| `PaymentMethod` | Cash, Credit Card, Debit Card or PayPal |
| `Quantity` | Units purchased |
| `Price` | Unit price |
| `DiscountApplied` | Discount percentage |
| `TotalAmount` | Final amount after discount |

**Data quality checks:** no null values, no duplicated rows, and `TotalAmount` matches `Quantity × Price × (1 − Discount%)` in every row (tolerance 0.01).

## Key Metrics

| Metric | Value |
|---|---|
| Total Revenue | 24,833,496 |
| Transactions | 100,000 |
| Quantity Sold | 500,929 |
| Average Order Value | 248.33 |
| Total Discounts | 2,763,305 (10.01% of gross sales) |
| Customers | 95,215 |
| Repeat Customers | 4,621 (4.85%) |

## Key Insights

- **Stable revenue:** full months from May 2023 to March 2024 range between 1.97M and 2.13M. The lower figures in February and April 2024 come with fewer days (April 2024 ends on the 28th).
- **Balanced categories:** Books leads with 6.26M and Home Decor is last with 6.17M, a gap of about 1.4%.
- **Weekdays:** Thursday is the strongest day (3.60M) and Monday the weakest (3.49M).
- **Low retention:** only 4.85% of customers bought more than once.
- **Discounts:** higher discounts did not increase quantity per transaction (about 5 units in every band), while average order value fell from 268.71 (0–5%) to 226.21 (15–20%).
- **Payment methods:** each of the four methods accounts for about 25% of transactions.
- **Locations:** the military mail codes AA, AE and AP have the highest totals (about 0.9M each). The dashboard's Top 10 excludes them and is led by MH, ME and AR.

## Recommendations

- Introduce a loyalty or follow-up program to raise the repeat purchase rate.
- Review the discount policy and A/B test lower discount levels, since deeper discounts show no gain in quantity.

## Project Structure

```
Retail Transaction/
├── Data/
│   └── Retail_Transaction.csv
├── SQL/
│   └── Retail_Transaction.sql
├── Python/
│   └── Retail_Transaction.ipynb
├── PowerBI/
│   ├── Retail_Transaction.pbix
│   └── Retail_Transaction.pdf
├── Screenshots/
│   └── Overview.png
└── README.md
```

## How to Run

1. **SQL:** create a database named `RetailTransaction`, update the CSV path in the `BULK INSERT` statement, then run `SQL/Retail_Transaction.sql`.
2. **Python:** install the libraries with `pip install pandas numpy matplotlib seaborn jupyter`, then run the notebook from the `Python` folder.
3. **Power BI:** open `PowerBI/Retail_Transaction.pbix` in Power BI Desktop, or view the PDF export.

## Author

**Mustafa Hamdy** – Junior Data Analyst
GitHub: [MustafaHamdy10](https://github.com/MustafaHamdy10)
