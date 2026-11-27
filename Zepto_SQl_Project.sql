create database zeptoInventory;
use zepto;
drop table if exists zepto_v2;

create table zepto_v2(sku_id serial PRIMARY KEY,
category VARCHAR(120),
name VARCHAR(150) NOT NULL,
mrp NUMERIC(8,2),
discountPercent NUMERIC(5,2),
availableQuantity INTEGER,
discountedSellingPrice NUMERIC(8,2),
weightInGms INTEGER,
outOfStock BOOLEAN,
quantity INTEGER);
show variables like 'local_infile';
set global local_infile=1;
describe zepto_v2;

#data exploration

#count of rows

select count(*) from zepto_v2;

#sample data
select * from zepto_v2 limit 10;

#null values
select * from zepto_v2 
where name is null
or
category is null
or
mrp is null
or 
discountPercent is null
or
discountedSellingPrice is null
or
weightInGms is null
or
availableQuantity is null
or
outOfStock is null
or
quantity is null;

#different produc categories
select distinct category from zepto_v2 order by category;

#products in stockvs outof stock
select outOfStock,count(*)as Total_product from zepto_v2 
group by outOfStock;

#product names present multiple times
select name,count(*) as "Number of SKUS" 
from zepto_v2
group by name having count(*) >1
order by count(*) DESC;

#data cleaning

#products with price =0
set SQL_SAFE_UPDATES=0;
select * from zepto_v2 
where mrp = 0 or discountedSellingPrice =0;

delete from zepto_v2 
where mrp = 0;

#convert paise into rupees
update zepto_v2
set mrp = mrp/100.0,
discountedSellingPrice = discountedSellingPrice/100.0;

select mrp,discountedSellingPrice from  zepto_v2;

#Q1. Find the top 10 best-value products based on the discount percentage.
select distinct name,mrp,discountPercent
from zepto_v2 order by discountPercent DESC LIMIT 10;

#Q2. What are the products with High MRP but out of stock.
select distinct name,mrp
from zepto_v2 where outOfStock ='TRUE' and mrp >300
order by mrp DESC;

#Q3. Calculate Estimated Revenue for each category.
select category,
sum(discountedSellingPrice * availableQuantity)as Total_revenue
from zepto_v2 group by category order by Total_revenue;

#Q4. Find all products where MRP is greater than $500 and discount is less than 10%.
select distinct name,mrp,discountPercent 
from zepto_v2 where mrp > 500 and
discountPercent < 10
order by mrp DESC, discountPercent DESC;

#Q5. Identify the top 5 categories offering the highest average discount percentage.
select category,round(avg(discountPercent),2)as Avg_discount
from zepto_v2 group by category order by Avg_discount DESC LIMIT 5;

#Q6. Find the price per gram for products above 100g and sort by best values.
select distinct name,weightInGms,discountedSellingPrice,
round(discountedSellingPrice/weightInGms,2) as price_per_gram
from zepto_v2 where weightInGms >=100
order by price_per_gram;

#Q7. Group the products into categories like low, medium,bulk.
select
distinct name,weightInGms, case when weightInGms < 1000 then 'Low'
when weightInGms < 5000 then 'Medium'
else 'Bulk'
end as weight_category from zepto_v2;

#Q8. What is the Total Inventory Weight per Category.
select category,sum(weightInGms * availableQuantity) as Total_weight 
from zepto_v2 group by category order by Total_weight;

