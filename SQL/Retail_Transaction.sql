
-- Create the table structure
USE RetailTransaction;

CREATE TABLE dbo.Retail_Transaction (
    TransactionDate datetime2,
    CustomerID      int,
    ProductCategory nvarchar(50),
    ProductID       nvarchar(10),
    StoreLocation   nvarchar(200),
    PaymentMethod   nvarchar(50),
    Quantity        int,
    Price           float,
    DiscountApplied float,
    TotalAmount     float
);

-- Get dataset from files
BULK INSERT dbo.Retail_Transaction
FROM 'D:\Mustafa Hamdy\Data Analysis\Projects\Projects to upload\Retail Transaction\Data\Retail_Transaction.csv'
WITH (
    FIRSTROW = 2,                       --Start on the second line, because the first one contains the column names.
    FIELDTERMINATOR = ',',          -- The columns are separated from each other by a comma
    ROWTERMINATOR = '0x0a',      -- Each line ends with a newline character (0x0a is the code for \n)
    TABLOCK                                 -- It closes the entire table while it's loading, so it's faster
);
----------------------------------------------------------------------------------------------------Data Exploration----------------------------------------------------------------------------------------------------------
-- How many rows in this dataset ?
select
		COUNT(*) as rows_count
from [RetailTransaction].[dbo].[Retail_Transaction]

-- 100,000 Rows
----------------------------------------------------------------------------------------------------------------------------------------------------------------------
-- How many columns in this dataset ? 
select
		COUNT(*) as columns_count
from INFORMATION_SCHEMA.COLUMNS
where TABLE_NAME = 'Retail_Transaction'

-- 10 Columns
----------------------------------------------------------------------------------------------------------------------------------------------------------------------
-- What's the datatypes of each column ?
select
		COLUMN_NAME as [Column Name],DATA_TYPE as [Data Type],CHARACTER_MAXIMUM_LENGTH as [Character Maximum Length]
from INFORMATION_SCHEMA.COLUMNS
where TABLE_NAME = 'Retail_Transaction'

-- Datetime2 --> 1  /  int --> 2 / nvarchar--> 4 / float --> 3
----------------------------------------------------------------------------------------------------------------------------------------------------------------------
-- How many null values in each column ?
select
    COUNT(*) - COUNT(TransactionDate) as TransactionDate_nulls,
    COUNT(*) - COUNT(CustomerID)      as CustomerID_nulls,
    COUNT(*) - COUNT(ProductCategory) as ProductCategory_nulls,
    COUNT(*) - COUNT(ProductID)       as ProductID_nulls,
    COUNT(*) - COUNT(StoreLocation)   as StoreLocation_nulls,
    COUNT(*) - COUNT(PaymentMethod)   as PaymentMethod_nulls,
    COUNT(*) - COUNT(Quantity)        as Quantity_nulls,
    COUNT(*) - COUNT(Price)           as Price_nulls,
    COUNT(*) - COUNT(DiscountApplied) as DiscountApplied_nulls,
    COUNT(*) - COUNT(TotalAmount)     as TotalAmount_nulls
from [RetailTransaction].[dbo].[Retail_Transaction];

-- No Null values
----------------------------------------------------------------------------------------------------------------------------------------------------------------------
-- How many duplicated values in each column ?
select
		COUNT(*) - (select 
								COUNT(*) from (select distinct *
								from [RetailTransaction].[dbo].[Retail_Transaction]) as t) as duplicated_values
from [RetailTransaction].[dbo].[Retail_Transaction]

-- No duplicated values
----------------------------------------------------------------------------------------------------------------------------------------------------------------------
-- What's the first & last date ?
select
        MIN(TransactionDate) as Start_Date,MAX(TransactionDate) as Last_Date
from [RetailTransaction].[dbo].[Retail_Transaction]
----------------------------------------------------------------------------------------------------------------------------------------------------------------------
-- Check of Accounting Calculation (TotalAmount Column) 
select
        COUNT(*) as mistaken_rows
from [RetailTransaction].[dbo].[Retail_Transaction]
where ABS(TotalAmount - Quantity * Price * (1-DiscountApplied / 100.0)) > 0.01;

-- No mistaken rows
----------------------------------------------------------------------------------------------------------------------------------------------------------------------
-------------------------------------------------------------------------------Overview---------------------------------------------------------------------------
-- What's the statistical values of TotalAmount,Price & Quantity ?
select
        Metric_Name as [Metric],
        ROUND(SUM(Metric_Value),2) as [Total],
        ROUND(MAX(Metric_Value),2) as [Max],
        ROUND(MIN(Metric_Value),2) as [Min],
        ROUND(AVG(Metric_Value),2) as [Average],
        ROUND(STDEV(Metric_Value),2) as [STDEV]
from [RetailTransaction].[dbo].[Retail_Transaction]
cross apply (
        values  
            ('TotalAmount',TotalAmount),
            ('Price',Price),
            ('Quantity',Quantity)
) as Metrics(Metric_Name,Metric_Value)
group by Metric_Name;
----------------------------------------------------------------------------------------------------------------------------------------------------------------------
-- What are Total of Sales,transactions, and Quantity sold ?
select
        ROUND(SUM(TotalAmount),2) as Total_Amount,COUNT(*) as Transaction_Count,SUM(Quantity) as Total_Quantity
from [RetailTransaction].[dbo].[Retail_Transaction]

-- Total Sales --> 24833495.51
-- Transaction Count --> 100,000
-- Total Quantity Sold --> 500,929
----------------------------------------------------------------------------------------------------------------------------------------------------------------------
-- What's Average Transaction Value ?
select
        ROUND(AVG(TotalAmount),2) as Average_Transaction_Value
from [RetailTransaction].[dbo].[Retail_Transaction]

-- Average Transaction Value is 248.33
----------------------------------------------------------------------------------------------------------------------------------------------------------------------
-- What's Total Value of Discounts ?
select
        ROUND(SUM(((Quantity * Price)-TotalAmount)),2) as Total_Discounts,
        CONCAT(ROUND(ROUND(SUM((Quantity * Price)-TotalAmount),2) * 100.0 / ROUND(SUM(Quantity * Price),2),2),'%') as Discount_Percentage
from [RetailTransaction].[dbo].[Retail_Transaction]
----------------------------------------------------------------------------------------------------------------------------------------------------------------------
-------------------------------------------------------------------------------Time Analysis----------------------------------------------------------------------
-- What's the total revenues by month and Growth Percentage ?
with monthly as (
    select  
                DATEFROMPARTS(YEAR(TransactionDate),MONTH(TransactionDate),1) as Monthly,
                ROUND(SUM(TotalAmount),2) as Revenue
    from [RetailTransaction].[dbo].[Retail_Transaction]
    group by DATEFROMPARTS(YEAR(TransactionDate),MONTH(TransactionDate),1)
)
select
        Monthly,Revenue,
        CONCAT(ROUND((Revenue - LAG(Revenue) over (order by Monthly)) * 100.0 / LAG(Revenue) over (order by Monthly),2),'%') as Growth_Percentage
from monthly
order by Monthly
----------------------------------------------------------------------------------------------------------------------------------------------------------------------
-- What's the day of the week with the highest sales ?
select
        DATENAME(DW,TransactionDate) as Transaction_Day,ROUND(SUM(TotalAmount),2) as Total_Sales
from [RetailTransaction].[dbo].[Retail_Transaction]
group by DATENAME(DW,TransactionDate)
order by SUM(TotalAmount) desc;

--The Sequence is Thursday-->Saturday-->Friday-->Wednesday-->Sunday-->Tuesday-->Monday
----------------------------------------------------------------------------------------------------------------------------------------------------------------------
-----------------------------------------------------------------------------------Products------------------------------------------------------------------------
-- What's the total sales & quantity by ProductCategory ?
select
        ProductCategory as Product_Category,
        ROUND(SUM(TotalAmount),2) as Total_Amount,
        ROUND(SUM(Quantity),2) as Total_Quantity
from [RetailTransaction].[dbo].[Retail_Transaction]
group by ProductCategory
order by Total_Amount desc;
----------------------------------------------------------------------------------------------------------------------------------------------------------------------
-- What''s theProductID of each ProductCategory ?

with ProductID_Category as (
        select
                ProductID,ProductCategory,
                ROUND(SUM(TotalAmount),2) as Total_Amount
        from [RetailTransaction].[dbo].[Retail_Transaction]
        group by ProductID,ProductCategory
),
Ranked as (
        select 
        *,
        RANK() over (partition by ProductID order by Total_Amount desc) as rnk
        from ProductID_Category
)
select
        ProductID,ProductCategory,Total_Amount
from Ranked
where rnk=1
order by Total_Amount desc;

--D	Clothing	1587184.03
--B	Books	1575240.03
--C	Books	1567252.35
--A	Home Decor	1551624.33
----------------------------------------------------------------------------------------------------------------------------------------------------------------------
-----------------------------------------------------------------------------------Customers----------------------------------------------------------------------
-- What's the top 10 Highest-Spending Customers ?

select
        top 10 CustomerID,ROUND(SUM(TotalAmount),2) as Total_Amount
from [RetailTransaction].[dbo].[Retail_Transaction]
group by CustomerID
order by SUM(TotalAmount) desc;

-- The Sequence is --> 32895-->796166-->980072-->340516-->392763-->107574-->903169-->780013-->823783-->159085
----------------------------------------------------------------------------------------------------------------------------------------------------------------------
-- How many customers have made more than one purchase? And what percentage do they represent?
with Customers as (
    select
            CustomerID,COUNT(*) as Transaction_Count
    from [RetailTransaction].[dbo].[Retail_Transaction]
    group by CustomerID
)
select
        COUNT(*) as Total_Customers,
        SUM(case when Transaction_Count > 1 then 1 else 0 end) as Repeat_Customers,
        CONCAT(CAST(100.0 * SUM(case when Transaction_Count > 1 then 1 else 0 end) / COUNT(*) as decimal(5,2)),'%') as Repeat_Customers_Percentage
from Customers
----------------------------------------------------------------------------------------------------------------------------------------------------------------------
------------------------------------------------------------------------Payment Methods & Discounts---------------------------------------------------------
-- What's the total sales and transaction count by payment method ?
select
        PaymentMethod as Payment_Method,
        ROUND(SUM(TotalAmount),2) as Total_Amount,
        COUNT(*) as Transaction_Count
from [RetailTransaction].[dbo].[Retail_Transaction]
group by PaymentMethod
order by SUM(TotalAmount) desc;
----------------------------------------------------------------------------------------------------------------------------------------------------------------------
-- Does the higher discount increase the quantity sold?
select
        CONCAT(DiscountApplied,'%') as Discount_Applied_Percentage,SUM(Quantity) as Total_Quantity
from [RetailTransaction].[dbo].[Retail_Transaction]
group by DiscountApplied
order by SUM(Quantity) desc;

-- No, the higher discount does not increase the quantity sold
----------------------------------------------------------------------------------------------------------------------------------------------------------------------
-----------------------------------------------------------------------------------StoreLocation------------------------------------------------------------------
-- Top 10 States by Total Revenue ?
select
        top 10 LEFT(RIGHT(RTRIM(StoreLocation),8),2) as State,ROUND(SUM(TotalAmount),2) as Total_Revenue
from [RetailTransaction].[dbo].[Retail_Transaction]
group by LEFT(RIGHT(RTRIM(StoreLocation),8),2)
order by Total_Revenue desc;

-- The Sequence is AA-->AE-->AP-->MH-->ME-->AR-->TX-->OR-->IL-->SD
----------------------------------------------------------------------------------------------------------------------------------------------------------------------
