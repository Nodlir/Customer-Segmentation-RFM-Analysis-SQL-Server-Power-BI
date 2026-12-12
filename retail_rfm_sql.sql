create database retail_rfm_db;
go
use retail_rfm_db;

--Knowing data
select	count(*) as total_rows,
		sum(quantity) as total_qty,
		 min(invoicedate) as first_date,
		max(invoicedate) as last_date
from	stg_online_retail;

select
		sum(case when customer_id is null or customer_id = '' then 1 else 0 end) as no_customer,
		sum(case when description is null or description = '' then 1 else 0 end) as no_description,
		sum(case when invoice like 'C%' then 1 else 0 end) as cancelled
from	stg_online_retail;


--1 Clean sales view
create view v_sales_clean as
select	distinct
		ltrim(rtrim(invoice)) as invoice,
		ltrim(rtrim(stockcode)) as stock_code,
		ltrim(rtrim(description)) as description,
		quantity,
		cast(invoicedate as datetime2(0)) as invoice_datetime,
		cast(invoicedate as date) as invoice_date,
		price,
		cast(cast(nullif(customer_id,'') as float) as int) as customer_id,
		ltrim(rtrim(country)) as country,
		cast(quantity * price as decimal(12,3)) as sales_amount
from	stg_online_retail
where	 invoice not like 'C%'                               
  and	quantity > 0
  and	price > 0
  and	ltrim(stockcode) like '[0-9][0-9][0-9][0-9][0-9]%';  


--2 Verify data
select	count(*) as total_rows,
		count(distinct invoice) as orders,
		count(distinct customer_id) as customers,
		sum(sales_amount) as revenue
from	v_sales_clean; 

select	count(*) as rows_with_customer, sum(sales_amount) as revenue
from	v_sales_clean
where	customer_id is not null; 


--3a Base: one row per customer
create view v_rfm_base as
select
		customer_id,
		max(invoice_date) as last_purchase_date,
		datediff(day, max(invoice_date),
        (select dateadd(day, 1, max(invoice_date)) from v_sales_clean)) as recency_days,
		count(distinct invoice) as frequency,
		sum(sales_amount) as monetary
from	v_sales_clean
where	customer_id is not null
group by	customer_id;


--3b Scores (1 to 5, where 5 is best)
create view v_rfm_scores as
select	*,
		ntile(5) over (order by recency_days desc, customer_id) as r_score,
		case when frequency = 1 then 1
			 when frequency = 2 then 2
			 when frequency <= 4 then 3
			 when frequency <= 7 then 4
			 else 5 end as f_score,
		ntile(5) over (order by monetary, customer_id) as m_score
from	v_rfm_base; 


--3c Segments
create view v_rfm_segments as
select	*,
		cast(r_score as varchar(1)) + cast(f_score as varchar(1)) + cast(m_score as varchar(1)) as rfm_code,
		case when r_score >= 4 and f_score >= 4 then 'Champions'
			when r_score >= 3 and f_score >= 3 then 'Loyal'
			when r_score >= 4                  then 'New / Promising'
			when r_score <= 2 and f_score >= 3 then 'At Risk'
			when r_score = 3                   then 'Needs Attention'
			else 'Lost' end as segment
from	v_rfm_scores;


--Check views
select		segment, count(*) as customers, cast(sum(monetary) as decimal(12,0)) as revenue
from		v_rfm_segments
group by	segment
order by	revenue desc; 


--Power bi view
create view v_retail_flat as
with	prod as (
		select stock_code, description as product_name,
				row_number() over (partition by stock_code
                              order by count(*) desc, description) as rn
		from	v_sales_clean
		group by stock_code, description
		)
select
		-- sale line
		s.invoice, s.stock_code, p.product_name, s.quantity, s.price, s.sales_amount,
		-- date
		s.invoice_datetime, s.invoice_date,
		year(s.invoice_date)               as order_year,
		month(s.invoice_date)              as month_no,
		datename(month, s.invoice_date)    as month_name,
		format(s.invoice_date, 'yyyy-MM')  as year_month,
		datename(weekday, s.invoice_date)  as day_name,
		-- country
		s.country,
		case when s.country = 'United Kingdom' then 'United Kingdom'
			 else 'Other Countries' end    as country_group,
		-- customer
		s.customer_id,
		case when s.customer_id is null then 'Guest' else 'Registered' end as customer_type,
		-- rfm (same value on every row of a customer)
		coalesce(r.segment, 'Guest / Unknown') as segment,
		r.rfm_code, r.r_score, r.f_score, r.m_score,
		r.recency_days  as cust_recency_days,
		r.frequency     as cust_orders,
		r.monetary      as cust_total_spend
from	v_sales_clean s
join	prod p on p.stock_code = s.stock_code and p.rn = 1
left join	v_rfm_segments r on r.customer_id = s.customer_id; 

--check powerbi flat table
select	count(*) as rows_, sum(sales_amount) as revenue,
		count(distinct customer_id) as customers
from	v_retail_flat; 

select	segment, count(distinct customer_id) as customers,
		cast(sum(sales_amount) as decimal(12,0)) as revenue
from	v_retail_flat
group by segment
order by revenue desc;