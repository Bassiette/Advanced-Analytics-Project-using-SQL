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
