--change over time trends 
select 
datetrunc(month,order_date) as order_month,
sum(sales_amount) as total_sales,
COUNT( distinct customer_key) as total_customers,
SUM(quantity) as total_quantity
from fact_sales
where order_date is not null
group by datetrunc(month,order_date)
order by datetrunc(month,order_date)
--==================================================
