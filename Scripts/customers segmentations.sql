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
