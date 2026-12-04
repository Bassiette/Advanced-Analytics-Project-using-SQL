# Advanced-Analytics-Project-using-SQL
Advanced Analytics Project using SQL using SSMS and SQL Server using advanced techinques like CTE, Subquery, Joining, Group By, Window Functions
# 📊 SQL Sales Analytics Project

An end-to-end exploratory and advanced analytics project written in **T-SQL (SQL Server)**. It analyzes a sales data warehouse (star schema) to uncover sales trends, product performance, category contribution, and customer behavior, and finishes with a reusable **customer report view**.

---

## 🗂️ Table of Contents

- [Overview](#-overview)
- [Data Model](#-data-model)
- [Analyses Included](#-analyses-included)
- [Final Deliverable: `report_customers` View](#-final-deliverable-report_customers-view)
- [SQL Techniques Used](#-sql-techniques-used)
- [How to Run](#-how-to-run)
- [Business Questions Answered](#-business-questions-answered)
- [Repository Structure](#-repository-structure)

---

## 🔎 Overview

This project walks through a typical analyst workflow on sales data:

1. **Change over time**: how sales, customers, and quantities evolve monthly
2. **Cumulative analysis**: running totals and moving averages
3. **Performance analysis**: product sales vs. their own average and vs. the previous year
4. **Part-to-whole**: which categories drive overall sales
5. **Data segmentation**: product cost ranges and customer tiers
6. **Customer report**: a consolidated view with KPIs and segments, ready for BI tools

---

## 🧱 Data Model

The project uses a **star schema** with one fact table and two dimensions.

| Table | Type | Key Columns |
|---|---|---|
| `fact_sales` | Fact | `order_number`, `product_key`, `customer_key`, `order_date`, `sales_amount`, `quantity` |
| `dim_products` | Dimension | `product_key`, `product_name`, `category`, `cost` |
| `dim_customers` | Dimension | `customer_key`, `customer_number`, `first_name`, `last_name`, `birthdate` |

```
dim_customers ──┐
                ├──< fact_sales >──── dim_products
```

---

## 📈 Analyses Included

### 1. Change-Over-Time Trends
Monthly aggregation of total sales, distinct customers, and total quantity.

- Uses `DATETRUNC(month, order_date)`
- Reveals seasonality and growth patterns

  <img width="593" height="937" alt="change over time" src="https://github.com/user-attachments/assets/963cb3be-b728-41da-9360-8a16c317c229" />


### 2. Cumulative Analysis
Yearly total sales with a **running total** and **moving average**.

- Window functions: `SUM() OVER (ORDER BY ...)` and `AVG() OVER (ORDER BY ...)`

  <img width="593" height="145" alt="cumlative analysis" src="https://github.com/user-attachments/assets/a4af7648-8017-471a-a0b1-503567f8cf05" />


### 3. Performance Analysis
Yearly product performance compared against:

- **The product's average sales** → labeled `above avg`, `below avg`, or `same as avg`
- **The previous year's sales** → labeled `increase`, `decrease`, or `no change`
- Window functions: `AVG() OVER (PARTITION BY ...)` and `LAG()`

  <img width="1379" height="505" alt="performance analysis limit to 20" src="https://github.com/user-attachments/assets/efe7d4c7-f04e-446e-93c2-39347fed69b2" />


### 4. Part-to-Whole Analysis
Which product categories contribute the most to overall sales, including each category's percentage of the total.

<img width="623" height="97" alt="part to whole analysis" src="https://github.com/user-attachments/assets/a73454eb-381e-451b-bf27-b537e58907b4" />


### 5. Data Segmentation

**Products by cost range**

| Segment | Rule |
|---|---|
| Below 100 | `cost < 100` |
| Between 100 and 500 | `100 ≤ cost ≤ 500` |
| Between 500 and 1000 | `500 ≤ cost ≤ 1000` |
| Above 1000 | `cost > 1000` |

<img width="297" height="121" alt="customer segmentations" src="https://github.com/user-attachments/assets/9493d57f-7f89-4cfd-95ba-8ab594a42076" />


**Customers by spending behavior**

| Segment | Rule |
|---|---|
| 🏆 **VIP** | At least 12 months of history **and** spending > 5,000 |
| 🙂 **Regular** | At least 12 months of history **and** spending ≤ 5,000 |
| 🌱 **New** | Less than 12 months of history |

<img width="297" height="97" alt="grouping customers into levels" src="https://github.com/user-attachments/assets/17cb8f9d-fce6-495e-a075-055e9c85e95d" />


## 🧾 Final Deliverable: `report_customers` View

A reusable view that consolidates customer information and key metrics in one place.

**Customer attributes**
- Customer key, number, name, and age
- Age group: `20-29`, `30-39`, `40-49`, `50 and above`
- Spending segment: `VIP`, `Regular`, `New`

  <img width="2221" height="505" alt="final customers report limit to 20" src="https://github.com/user-attachments/assets/fb19a720-67c3-4e32-8b77-8179775e3320" />


**Aggregated metrics**
| Metric | Description |
|---|---|
| `total_orders` | Distinct orders placed |
| `total_sales` | Total revenue from the customer |
| `total_quantity` | Total units purchased |
| `total_products` | Distinct products purchased |
| `last_order` | Date of most recent order |
| `life_span_in_months` | Months between first and last order |
| `recency_in_months` | Months since last order |

**Calculated KPIs**
- **Average Order Value (AOV)** = `total_sales / total_orders`
- **Average Monthly Spend** = `total_sales / life_span_in_months` (falls back to `total_sales` when lifespan is 0)

**Example usage**

```sql
-- Top 10 VIP customers by sales
SELECT TOP 10 customer_name, total_sales, avg_monthly_spend
FROM report_customers
WHERE spending_segments = 'VIP'
ORDER BY total_sales DESC;

-- Customers per age group and segment
SELECT age_group, spending_segments, COUNT(*) AS customers
FROM report_customers
GROUP BY age_group, spending_segments
ORDER BY age_group, customers DESC;
```

---

## 🛠️ SQL Techniques Used

- Common Table Expressions (CTEs)
- Subqueries / derived tables
- Window functions: `SUM() OVER`, `AVG() OVER`, `LAG()`
- `CASE WHEN` for segmentation and labeling
- Date functions: `DATETRUNC`, `DATEDIFF`, `YEAR`, `GETDATE`
- Aggregations with `GROUP BY` and `COUNT(DISTINCT ...)`
- `LEFT JOIN`s across a star schema
- Views for reusable reporting

---

## ▶️ How to Run

1. Use **SQL Server 2022+** (required for `DATETRUNC`) or Azure SQL.
2. Load the star schema tables (`fact_sales`, `dim_products`, `dim_customers`) into your database.
3. Open `whole_project_script.sql` in SSMS or Azure Data Studio.
4. Run each section individually to see the results of each analysis.
5. Run the final `CREATE VIEW report_customers` statement to create the customer report.

---

## 💡 Business Questions Answered

- How are sales, customers, and volume trending month over month?
- What is the cumulative sales growth over the years?
- Which products are performing above or below their average, and are they growing year over year?
- Which categories contribute most to total revenue?
- How is the product catalog distributed across cost ranges?
- Who are our VIP, Regular, and New customers?
- How recent, how frequent, and how valuable is each customer?

---

## 📁 Repository Structure

```
.
├── whole_project_script.sql   # All analyses + customer report view
└── README.md                  # Project documentation
```

---

## 📝 Notes

- Percentages in the part-to-whole analysis are computed with `ROUND(..., 2)` and cast to `FLOAT` to avoid integer division.
- `age` in the customer report is calculated using `DATEDIFF(year, ...)`, which is an approximation based on year boundaries.
- The moving average in the cumulative analysis is a cumulative average (average of all periods up to the current one).

---
I'm Searching for work, If you have any oppurtinities for me please message me or mention me in my Social media links 

## 🤝 Connect With Me
 
[![LinkedIn](https://img.shields.io/badge/LinkedIn-0A66C2?style=for-the-badge&logo=linkedin&logoColor=white)](https://www.linkedin.com/in/mohammed-kamal-909649178/)
[![Facebook](https://img.shields.io/badge/Facebook-1877F2?style=for-the-badge&logo=facebook&logoColor=white)](https://www.facebook.com/YOUR_FACEBOOK_USERNAME)
[![X](https://img.shields.io/badge/X-000000?style=for-the-badge&logo=x&logoColor=white)](https://x.com/YOUR_X_USERNAME)
 
## 🤝 Connect With Me
 
<p align="left">
  <a href="https://www.linkedin.com/in/mohammed-kamal-909649178/" target="_blank">
    <img src="https://img.shields.io/badge/LinkedIn-0A66C2?style=for-the-badge&logo=linkedin&logoColor=white" alt="LinkedIn" />
  </a>
  <a href="https://www.facebook.com/mhmd.kamal.164329" target="_blank">
    <img src="https://img.shields.io/badge/Facebook-1877F2?style=for-the-badge&logo=facebook&logoColor=white" alt="Facebook" />
  </a>
  <a href="https://x.com/Paul_Atreides52" target="_blank">
    <img src="https://img.shields.io/badge/X-000000?style=for-the-badge&logo=x&logoColor=white" alt="X" />
  </a>
</p>
 
---
 
⭐ If you find this project useful, feel free to star the repo!


