--Build customer report 
--base query retreive core columns from tables 
--customers live metrics 
--total orders 
--total sales 
--total quantity purchased 
--total products 
--lifespan (in months)
with base_query as (
--base query retreive core columns from tables 
select 
s.order_number,
s.product_key,
s.order_date as order_date,
s.sales_amount as sales_amount,
s.quantity as quantity,
c.customer_key as customer_key,
c.customer_number as customer_number,
CONCAT(c.first_name,' ',c.last_name) as customer_name,
DATEDIFF(year,c.birthdate,GETDATE()) as age
from fact_sales s 
left join dim_customers c 
on s.customer_key = c.customer_key
where order_date is not null ),
customer_metrics as (
--customers live metrics 
select 
customer_key,
customer_number,
customer_name,
age,
COUNT(distinct order_number) as total_orders,
SUM(sales_amount) as total_sales,
SUM(quantity) as total_quantity,
COUNT(distinct product_key) as total_products,
MAX(order_date) as last_order,
DATEDIFF(month,min(order_date),MAX(order_date)) as life_span_in_months
from base_query
group by customer_key,
customer_number,
customer_name,
age
)
select 
customer_key,
customer_number,
customer_name,
age,
--customers segments into age groups 
case when age between 20 and 29 then '20-29'
	 when age between 30 and 39 then '30-39'
	 when age between 40 and 49 then '40-49'
else '50 and above' end age_group,
--customer segments into levels 'vip,regular and new'
case when life_span_in_months >= 12 and total_sales > 5000 then 'VIP'
	 when life_span_in_months >= 12 and total_sales <= 5000 then 'Regular'
else 'New' end spending_segments,
last_order,
DATEDIFF(month,last_order,GETDATE()) as recency_in_months,
total_orders,
total_sales,
total_quantity,
total_products,
life_span_in_months,
--compute order value AVO
case when total_sales = 0 then 0 
else total_sales/total_orders end avg_order_value,
--compute average monthly spend 
case when life_span_in_months = 0 then total_sales
else total_sales/life_span_in_months end avg_monthly_spend
from customer_metrics
