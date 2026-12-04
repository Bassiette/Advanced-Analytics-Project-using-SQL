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
