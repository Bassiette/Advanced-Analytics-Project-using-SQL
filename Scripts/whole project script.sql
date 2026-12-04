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

--cumaltive analysis 
--calculate total sales per month and running total of sales over time 
select 
order_date,
total_sales,
SUM(total_sales) over(order by order_date) running_total,
AVG(total_sales) over(order by order_date) moving_avg
from (
select 
datetrunc(YEAR,order_date) as order_date,
sum(sales_amount) as total_sales
from fact_sales
where order_date is not null
group by datetrunc(YEAR,order_date)
)t
--=================================================

--performance analysis 
--analyze the yearly performance of products by comparing each product sales to both its average sales
--performance and the previous year's sales 
select 
order_year,
product_name,
total_sales,
AVG(total_sales) over(partition by product_name) avg_sales,
total_sales - AVG(total_sales) over(partition by product_name) as diff_avg,
case when total_sales - AVG(total_sales) over(partition by product_name) > 0 then 'above avg'
	 when total_sales - AVG(total_sales) over(partition by product_name) < 0 then 'below avg'
else 'same as avg' end performance,
LAG(total_sales) over(partition by product_name order by order_year) previous_year_sales,
total_sales - LAG(total_sales) over(partition by product_name order by order_year) as diff_sales,
case when total_sales - LAG(total_sales) over(partition by product_name order by order_year) > 0 then 'increase'
	 when total_sales - LAG(total_sales) over(partition by product_name order by order_year) < 0 then 'decrease'
else 'no change' end previous_year_change
from
(
select 
year(s.order_date) as order_year,
p.product_name as product_name,
sum(s.sales_amount) as total_sales
from 
fact_sales s
left join dim_products p 
on s.product_key = p.product_key
where s.order_date is not null
group by year(s.order_date),
p.product_name
)t
--=================================================================

--part to whole analysis 
--which categories contibute the most to overall sales 
select 
category,
total_sales,
SUM(total_sales) over() overall_sales,
concat(round((cast (total_sales as float)  / SUM(total_sales) over())*100,2),'%') as percentage_of_total
from
(
select 
p.category as category,
sum(s.sales_amount) as total_sales
from fact_sales s
left join dim_products p
on s.product_key = p.product_key
group by p.category
)t
order by percentage_of_total desc
--===================================================================

--data segmentations 
--segment products into cost ranges and count how many products 
--fall into each segment 
select 
cost_ranges,
count(product_key) as cost_segments
from
(
select 
product_key,
product_name,
cost,
case when cost < 100 then 'below 100'
	 when cost between 100 and 500 then 'between 100 and 500'
	 when cost between 500 and 1000 then 'between 500 and 1000'
else 'above 1000' end cost_ranges
from dim_products
)t
group by cost_ranges
order by cost_segments desc

/* group customers into 3 segments based on their spending behavior
vip : at least 12 months of history and spending > 5000 
regular : at least 12 months of history and spending <= 5000
new : history less than 12 months
and find total customers in each group*/
with t as (
select 
c.customer_key,
MIN(s.order_date) as first_order,
MAX(s.order_date) as last_order,
sum(s.sales_amount) as total_spending,
DATEDIFF(month,MIN(s.order_date),MAX(s.order_date)) as life_span
from fact_sales s 
left join dim_customers c 
on s.customer_key = c.customer_key
group by c.customer_key)
select 
spending_segments,
count(customer_key) as total_customers
from
(
select
customer_key,
total_spending,
life_span,
case when life_span >= 12 and total_spending > 5000 then 'VIP'
	 when life_span >= 12 and total_spending <= 5000 then 'Regular'
else 'New' end spending_segments
from t
) f
group by spending_segments
order by count(customer_key) desc
--========================================================================

--Build customer report 
--base query retreive core columns from tables 
--customers live metrics 
--total orders 
--total sales 
--total quantity purchased 
--total products 
--lifespan (in months)
create view report_customers as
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
