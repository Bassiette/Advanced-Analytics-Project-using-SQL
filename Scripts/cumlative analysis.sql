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
