-- ============================================
-- Tata 1mg – Medicine Business Analysis
-- ============================================

-- Task 1 – Overall Order Performance
select count(*) as count_of_orders,
sum(case when order_status = "Delivered" then 1 else 0 end) as delivered_orders,
sum(case when order_status = "Cancelled" then 1 else 0 end) as cancelled_orders,
sum(case when order_status = "Returned" then 1 else 0 end) as Returned_orders,
round(sum(case when order_status = "Delivered" then 1 else 0 end) / count(*) *100,2) as delivered_percentage,
round(sum(case when order_status = "Cancelled" then 1 else 0 end) / count(*) *100,2) as cancelled_percentage,
round(sum(case when order_status = "Returned" then 1 else 0 end) / count(*) *100,2) as Returned_percentage
from orders;


-- Task 2 – Revenue & Average Order Value (AOV)
select
sum(oi.quantity * oi.unit_price) as revenue,
count(distinct o.order_id) as delivered_orders,
sum(oi.quantity * oi.unit_price) / count(distinct o.order_id)as AOV
from orders o
join order_items oi
on o.order_id = oi.order_id
where o.order_status = "Delivered"
and oi.item_status = 'Fulfilled';


-- Task 3 – Monthly Revenue Trend
with monthly_revenue as (
select
year(order_datetime) as year,
month(order_datetime) as month,
sum(oi.quantity * oi.unit_price) as revenue
from orders o
join order_items oi
on o.order_id = oi.order_id
where o.order_status = "Delivered"
and oi.item_status = "Fulfilled"
group by 
year(order_datetime),
month(order_datetime)),

cte as(
select
year,
month,
revenue,
lag(revenue) over(order by year asc,month asc) as previous_month_revenue
from monthly_revenue)

select *,
revenue - previous_month_revenue as difference,
round((revenue - previous_month_revenue) / previous_month_revenue * 100,2) as percent_growth
from cte;


-- Task 4 – Out of Stock Analysis
select
month(o.order_datetime) as order_month,
count(case when oi.item_status = 'Out of Stock' then 1 end) as out_of_stock_items,
count(distinct case when oi.item_status = 'Out of Stock' then o.order_id end) as affected_orders,
sum(case when oi.item_status = 'Out of Stock' then oi.quantity else 0 end) as out_of_stock_quantity,
sum(case when oi.item_status = 'Out of Stock' then oi.quantity * oi.unit_price else 0 end) as out_of_stock_value,
round(
count(distinct case when oi.item_status = 'Out of Stock' then o.order_id end)
/
count(distinct o.order_id) * 100, 2
) as affected_orders_percentage
from orders o
join order_items oi
on o.order_id = oi.order_id
where o.order_status = 'Delivered'
and o.order_datetime >= '2026-08-01'
and o.order_datetime < '2026-10-01'
group by month(o.order_datetime)
order by order_month;


-- Task 5 – Sales Volume Analysis
with monthly_order as (select
year(o.order_datetime) as year,
month(o.order_datetime) as month,
sum(oi.quantity) as quantity_sold,
count(*) as Total_fulfilled_item_rows,
count(distinct o.order_id) as delivered_orders_with_fulfilled_items
from orders o
join order_items oi
on o.order_id = oi.order_id
where o.order_status = "Delivered"
and oi.item_status = "Fulfilled"
and o.order_datetime >= '2026-07-01'
and o.order_datetime < '2026-10-01'
group by year(o.order_datetime),
month(o.order_datetime)),

cte as (
select *,
lag(quantity_sold) over(
order by year asc, month asc) as previous_month_quantity
from monthly_order)

select
year,
month,
total_fulfilled_item_rows,
delivered_orders_with_fulfilled_items,
quantity_sold,
previous_month_quantity,
round((quantity_sold - previous_month_quantity) / previous_month_quantity  * 100,2) as mom_quantity_growth_percentage
from cte
where month in (8,9)
order by year asc, month asc;


-- Task 6 – Average Selling Price (ASP) Analysis
with monthly_sales as (
select
year(o.order_datetime) as year,
month(o.order_datetime) as month,
sum(oi.quantity) as total_quantity,
sum(oi.quantity*oi.unit_price) as revenue
from orders o
join order_items oi
on o.order_id = oi.order_id
where o.order_status = "Delivered"
and oi.item_status = "Fulfilled"
and o.order_datetime >= '2026-08-01'
and o.order_datetime < '2026-10-01'
group by year(o.order_datetime),
month(o.order_datetime)),

monthly_asp as (
select *,
round(revenue / total_quantity,2) as asp
from monthly_sales),

cte as (
select *,
lag(asp) over(order by year asc, month asc) as previous_month_asp
from monthly_asp)

select
year,
month,
total_quantity,
revenue,
asp,
previous_month_asp,

round(asp - previous_month_asp,2) as absolute_asp_change,
round((asp-previous_month_asp) / previous_month_asp * 100 ,2) as asp_mom_percentage_growth
from cte
order by year, month;


-- Task 7 – Product Mix Analysis
with monthly_product_sales as (
select
year(o.order_datetime) as year,
month(o.order_datetime) as month,
p.product_id,
p.product_name,
sum(oi.quantity * oi.unit_price) as revenue,
sum(oi.quantity) as total_quantity
from orders o
join order_items oi
on o.order_id = oi.order_id
join products p
on p.product_id = oi.product_id
where o.order_status = 'Delivered'
and oi.item_status = 'Fulfilled'
and o.order_datetime >= '2026-08-01'
and o.order_datetime < '2026-10-01'
group by
year(o.order_datetime),
month(o.order_datetime),
p.product_id,
p.product_name
),

product_metrics as (
select *,
round(revenue / total_quantity, 2) as product_asp,
round(revenue / sum(revenue) over(partition by year, month) * 100, 2) as revenue_contribution_percentage,
round(total_quantity / sum(total_quantity) over(partition by year, month) * 100, 2) as quantity_contribution_percentage
from monthly_product_sales
),

product_comparison as (
select *,
lag(product_asp) over(partition by product_id order by year, month) as previous_month_asp,
lag(revenue_contribution_percentage) over(partition by product_id order by year, month) as previous_month_revenue_contribution,
lag(quantity_contribution_percentage) over(partition by product_id order by year, month) as previous_month_quantity_contribution
from product_metrics
)

select
product_id,
product_name,
year,
month,
revenue,
total_quantity,
product_asp,
revenue_contribution_percentage,
quantity_contribution_percentage,
previous_month_asp,
round(product_asp - previous_month_asp, 2) as asp_change,
round((product_asp - previous_month_asp) / previous_month_asp * 100, 2) as asp_change_percentage,
previous_month_revenue_contribution,
round(revenue_contribution_percentage - previous_month_revenue_contribution, 2) as revenue_contribution_change,
previous_month_quantity_contribution,
round(quantity_contribution_percentage - previous_month_quantity_contribution, 2) as quantity_contribution_change
from product_comparison
where month = 9
order by revenue desc;


-- Task 8 – Product-wise Quantity Comparison
with monthly_product_sales as (
select
year(o.order_datetime) as year,
month(o.order_datetime) as month,
p.product_id,
p.product_name,
sum(oi.quantity * oi.unit_price) as revenue,
sum(oi.quantity) as total_quantity
from orders o
join order_items oi
on o.order_id = oi.order_id
join products p
on p.product_id = oi.product_id
where o.order_status = 'Delivered'
and oi.item_status = 'Fulfilled'
and o.order_datetime >= '2026-08-01'
and o.order_datetime < '2026-10-01'
group by
year(o.order_datetime),
month(o.order_datetime),
p.product_id,
p.product_name
),

product_metrics as (
select
year,
month,
product_id,
product_name,
total_quantity,
lag(total_quantity) over(partition by product_id order by year, month) as previous_month_quantity
from monthly_product_sales
)

select *,
total_quantity - previous_month_quantity as quantity_change
from product_metrics
where month = 9
order by quantity_change asc;


-- Task 9 – Product Sales Mix Change
with monthly_product_sales as (
select
year(o.order_datetime) as year,
month(o.order_datetime) as month,
p.product_id,
p.product_name,
sum(oi.quantity * oi.unit_price) as revenue,
sum(oi.quantity) as total_quantity
from orders o
join order_items oi
on o.order_id = oi.order_id
join products p
on p.product_id = oi.product_id
where o.order_status = 'Delivered'
and oi.item_status = 'Fulfilled'
and o.order_datetime >= '2026-08-01'
and o.order_datetime < '2026-10-01'
group by
year(o.order_datetime),
month(o.order_datetime),
p.product_id,
p.product_name
),

product_metrics as (
select
year,
month,
product_id,
product_name,
revenue,
total_quantity,
round(revenue / total_quantity, 2) as product_asp,
round(
total_quantity / sum(total_quantity) over(partition by year, month) * 100,
2
) as quantity_contribution_percentage
from monthly_product_sales
),

product_comparison as (
select
product_id,
product_name,
year,
month,
total_quantity,
product_asp,
quantity_contribution_percentage,
lag(total_quantity) over(partition by product_id order by year, month) as previous_month_quantity,
lag(product_asp) over(partition by product_id order by year, month) as previous_month_asp,
lag(quantity_contribution_percentage) over(partition by product_id order by year, month) as previous_month_quantity_contribution
from product_metrics
)

select
product_id,
product_name,
previous_month_quantity,
total_quantity as september_quantity,
previous_month_asp,
product_asp as september_asp,
previous_month_quantity_contribution,
quantity_contribution_percentage as september_quantity_contribution,
round(
quantity_contribution_percentage - previous_month_quantity_contribution,
2
) as quantity_contribution_change
from product_comparison
where month = 9
order by quantity_contribution_change asc;


-- Task 10 – Quantifying Product Mix Impact
with monthly_product_sales as (select
p.product_id,
p.product_name,
month(o.order_datetime) as month,
sum(oi.quantity * oi.unit_price) as revenue,
sum(oi.quantity) as quantity_sold
from orders o
join order_items oi
on o.order_id = oi.order_id
join products p
on p.product_id = oi.product_id
where o.order_status = "Delivered"
and oi.item_status = "Fulfilled"
and o.order_datetime >= "2026-08-01"
and o.order_datetime < "2026-10-01"
group by 
p.product_id,
p.product_name,
month(o.order_datetime)),

product_comparison as (
select
product_id,
product_name,
sum(case when month = 8 then quantity_sold else 0 end) as aug_quantity,
sum(case when month = 9 then quantity_sold else 0 end) as sep_quantity,
sum(case when month = 8 then revenue else 0 end) as aug_revenue,
sum(case when month = 9 then revenue else 0 end) as sep_revenue
from monthly_product_sales
group by product_id,
product_name
),

product_metrics as (
select *,
round(aug_revenue / nullif(aug_quantity, 0), 2) as aug_asp,
round(sep_revenue / nullif(sep_quantity, 0), 2) as sep_asp,
aug_quantity * 1.0 / sum(aug_quantity) over() as aug_share,
sep_quantity * 1.0 / sum(sep_quantity) over() as sep_share
from product_comparison),

product_mix_impact as (
select
*,
coalesce(aug_asp, sep_asp) * (sep_share - aug_share) as mix_impact
from product_metrics
)

select *
from product_mix_impact
order by mix_impact;


-- ============================================
-- Tata 1mg – Lab Booking Analysis
-- ============================================

-- Task 1 – Overall Lab Booking Performance
select
count(booking_id) as total_bookings,
sum(case when collection_status = 'Collected' then 1 else 0 end) as collected_bookings,
sum(case when collection_status = 'Missed' then 1 else 0 end) as missed_bookings,
sum(case when collection_status = 'Rescheduled' then 1 else 0 end) as rescheduled_bookings,

round(sum(case when collection_status = 'Collected' then 1 else 0 end) * 100.0 / count(booking_id), 2) as collected_percentage,
round(sum(case when collection_status = 'Missed' then 1 else 0 end) * 100.0 / count(booking_id), 2) as missed_percentage,
round(sum(case when collection_status = 'Rescheduled' then 1 else 0 end) * 100.0 / count(booking_id), 2) as rescheduled_percentage

from lab_bookings;


-- Task 2 – Monthly Lab Booking Trends
select
year(booking_datetime) as year,
month(booking_datetime) as month,
count(booking_id) as total_bookings,
sum(case when collection_status = "Collected" then 1 else 0 end) as collected_bookings,
sum(case when collection_status = "Missed" then 1 else 0 end) as Missed_bookings,
sum(case when collection_status = "Rescheduled" then 1 else 0 end) as Rescheduled_bookings,
round(
sum(case when collection_status = 'Collected' then 1 else 0 end) * 100.0 / count(booking_id),2
) as collection_success_rate
from lab_bookings
group by 
year(booking_datetime),
month(booking_datetime)
order by year asc, month asc;


-- Task 3 – City-wise Lab Booking Performance
select
c.city_id,
c.city_name,
count(booking_id) as total_bookings,
sum(case when collection_status = "Collected" then 1 else 0 end) as collected_count,
sum(case when collection_status = "Missed" then 1 else 0 end) as Missed_count,
sum(case when collection_status = "Rescheduled" then 1 else 0 end) as Rescheduled_count,
round(sum(case when collection_status = "Collected" then 1 else 0 end) * 100.0 / count(booking_id),2) as collection_rate
from cities c
join customers cm
on c.city_id = cm.city_id
join lab_bookings l
on l.customer_id = cm.customer_id
group by c.city_name,c.city_id
order by total_bookings desc;


-- Task 4 – Test-wise Lab Booking Performance
select
t.test_id,
t.test_name,
sum(case when l.collection_status = "Collected" then 1 else 0 end) as collected_count,
sum(case when l.collection_status = "Missed" then 1 else 0 end) as Missed_count,
sum(case when l.collection_status = "Rescheduled" then 1 else 0 end) as Rescheduled_count,
count(l.booking_id) as total_bookings,
round(sum(case when l.collection_status = "Collected" then 1 else 0 end) / count(l.booking_id)*100,2) as collection_rate
from lab_tests t
join lab_bookings l
on t.test_id = l.test_id
group by t.test_id,
t.test_name
order by collection_rate desc;


-- Task 5 – City-wise Full Body Checkup Basic Performance
select
c.city_id,
c.city_name,
count(l.booking_id) as count,
sum(case when collection_status = "Collected" then 1 else 0 end) as collected_count,
sum(case when collection_status = "Missed" then 1 else 0 end) as Missed_count,
sum(case when collection_status = "Rescheduled" then 1 else 0 end) as Rescheduled_count,
round(sum(case when collection_status = "Collected" then 1 else 0 end) / count(l.booking_id) *100,2) as collection_percent
from customers cm
join lab_bookings l
on cm.customer_id = l.customer_id
join cities c
on c.city_id = cm.city_id
join lab_tests lt
on l.test_id = lt.test_id
where lt.test_name = 'Full Body Checkup Basic'
group by c.city_id,
c.city_name
order by collection_percent asc;


-- Task 6 – Phlebotomist-wise Lab Booking Performance (Bengaluru)
select p.phlebotomist_id,
p.phlebotomist_name,
count(l.booking_id) as count,
sum(case when l.collection_status = "Collected" then 1 else 0 end) as collected_count,
sum(case when l.collection_status = "Missed" then 1 else 0 end) as Missed_count,
sum(case when l.collection_status = "Rescheduled" then 1 else 0 end) as Rescheduled_count,
round(sum(case when l.collection_status = "Collected" then 1 else 0 end) / count(l.booking_id) *100,2) as collection_percentage
from phlebotomists p
join lab_bookings l
on p.phlebotomist_id = l.phlebotomist_id
join lab_tests lt
on l.test_id = lt.test_id
join customers cu
on l.customer_id = cu.customer_id
join cities c
on c.city_id = cu.city_id
where lt.test_name = "Full Body Checkup Basic"
and c.city_name = "Bengaluru"
group by p.phlebotomist_id,
p.phlebotomist_name;


-- Task 7 – Weekday-wise Collection Performance (Bengaluru)
select dayofweek(l.booking_datetime) as day_of_week,
dayname(l.booking_datetime) as day,
count(l.booking_id) as count,
sum(case when l.collection_status = "Collected" then 1 else 0 end) as collected_count,
sum(case when l.collection_status = "Missed" then 1 else 0 end) as Missed_count,
sum(case when l.collection_status = "Rescheduled" then 1 else 0 end) as Rescheduled_count,
round(sum(case when l.collection_status = "Collected" then 1 else 0 end) / count(l.booking_id) * 100, 2) as collection_percentage
from customers c
join lab_bookings l
on c.customer_id = l.customer_id
join lab_tests lt
on l.test_id = lt.test_id
join cities ct
on ct.city_id = c.city_id
where lt.test_name = "Full Body Checkup Basic"
and ct.city_name = "Bengaluru"
group by dayofweek(l.booking_datetime),
dayname(l.booking_datetime)
order by day_of_week;


-- Task 8 – Phlebotomist-wise Friday Performance (Bengaluru)
select
p.phlebotomist_id,
p.phlebotomist_name,
count(l.booking_id) as total_bookings,
sum(case when l.collection_status = "Collected" then 1 else 0 end) as collected_count,
sum(case when l.collection_status = "Missed" then 1 else 0 end) as missed_count,
sum(case when l.collection_status = "Rescheduled" then 1 else 0 end) as rescheduled_count,
round(sum(case when l.collection_status = "Collected" then 1 else 0 end) / count(l.booking_id) * 100, 2) as collection_percentage
from phlebotomists p
join lab_bookings l
on p.phlebotomist_id = l.phlebotomist_id
join lab_tests lt
on l.test_id = lt.test_id
join customers cu
on l.customer_id = cu.customer_id
join cities c
on c.city_id = cu.city_id
where lt.test_name = "Full Body Checkup Basic"
and c.city_name = "Bengaluru"
and dayofweek(l.booking_datetime) = 6
group by p.phlebotomist_id,
p.phlebotomist_name
order by p.phlebotomist_id;


-- Task 9 – Friday Collection Performance Across All Tests
select
t.test_id,
t.test_name,
count(l.booking_id) as count,
sum(case when collection_status = "Collected" then 1 else 0 end) as collected_count,
sum(case when collection_status = "Missed" then 1 else 0 end) as Missed_count,
sum(case when collection_status = "Rescheduled" then 1 else 0 end) as Rescheduled_count,
round(sum(case when collection_status = "Collected" then 1 else 0 end) / count(l.booking_id) *100,2) as collection_rate
from lab_tests t
join lab_bookings l
on t.test_id = l.test_id
join customers cm
on l.customer_id = cm.customer_id
join cities c
on c.city_id = cm.city_id
where c.city_name = "Bengaluru"
and dayofweek(l.booking_datetime) = 6
group by t.test_id,
t.test_name;


-- Task 10 – Friday Time-slot Collection Performance (Bengaluru)
select
case
when time(l.booking_datetime) < '12:00:00' then 'Morning'
when time(l.booking_datetime) between '12:00:00' and '16:00:00' then 'Afternoon'
else 'Evening'
end as time_slot,
count(l.booking_id) as total_bookings,
sum(case when l.collection_status = 'Collected' then 1 else 0 end) as collected_count,
sum(case when l.collection_status = 'Missed' then 1 else 0 end) as missed_count,
sum(case when l.collection_status = 'Rescheduled' then 1 else 0 end) as rescheduled_count,
round(sum(case when l.collection_status = 'Collected' then 1 else 0 end) / count(l.booking_id) * 100, 2) as collection_percentage
from customers c
join lab_bookings l
on c.customer_id = l.customer_id
join lab_tests lt
on l.test_id = lt.test_id
join cities ct
on ct.city_id = c.city_id
where lt.test_name = 'Full Body Checkup Basic'
and ct.city_name = 'Bengaluru'
and dayname(l.booking_datetime) = 'Friday'
group by time_slot
order by
case
when time_slot = 'Morning' then 1
when time_slot = 'Afternoon' then 2
else 3
end;
