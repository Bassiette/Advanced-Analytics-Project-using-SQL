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
