USE retail_sales_project;
select * from superstore limit 10;

-- HERE WE WILL BE FINDING THE INSIGHTES 
SELECT ROUND(SUM(Sales),2) AS 'Total Sale',
ROUND(SUM(Profit),2) AS 'Total Profit',
COUNT( DISTINCT `Order ID`) AS 'Total Order',
ROUND(SUM(Sales) / COUNT(DISTINCT `Order ID`), 2) AS 'Average Order Value',
ROUND((SUM(Profit) / SUM(Sales)) * 100, 2) as `Profit Margin`
 FROM superstore; 

# ab apan profit margin nikalange 
SELECT ROUND((SUM(Profit) / SUM(Sales)) * 100, 2) as `Profit Margin` FROM superstore;

# ab apan ne numbers to nikaal liye h par 
# number ko batana bhi to h ki ye number kaha se or kese aye h 
# to iske liye ab apan nikalange TOP PRODUCTS ke sales or profit 
SELECT `Product Name`, ROUND(SUM(Sales),2) AS `Total Sale`,
		ROUND(SUM(Profit),2) AS `Total Profit`,
		SUM(Quantity) as `Total Quantity Sold`
FROM superstore
GROUP BY `Product Name` ORDER BY `Total Sale` DESC LIMIT 10;

SELECT `Product Name`,
		ROUND(SUM(Profit),2) AS `Total Profit`
FROM superstore
GROUP BY `Product Name` ORDER BY `Total Profit` ASC LIMIT 10;

# because of loss we will investigate discount 
SELECT Discount, SUM(Sales) as `Total Sales`, SUM(Profit) as `Total Profit`,
ROUND(SUM(Profit) / SUM(Sales) * 100, 2) AS Profit_Margin
FROM superstore
GROUP BY Discount
ORDER BY Discount DESC;

SELECT Discount, SUM(Sales) as `Total Sales`, SUM(Profit) as `Total Profit`,
ROUND(SUM(Profit) / SUM(Sales) * 100, 2) AS Profit_Margin
FROM superstore
GROUP BY Discount
ORDER BY Discount ASC;

# ab apan check karange ki kis product par sabse jyada discount dia ja raha h 
# jiske karan andaja lagaya ja sake ki loss ho raha h iske liye apan ko chahiye ki 
# apan isme category wise avg discount calculate kar le 
SELECT
    Category,
    ROUND(SUM(Sales), 2) AS `Total Sales`,
    ROUND(SUM(Profit), 2) AS `Total Profit`,
    ROUND(AVG(Discount) * 100, 2) AS `Average Discount %`
FROM superstore
GROUP BY Category
ORDER BY `Total Profit` ASC;

# Har category mein $100 ki sales par kitna profit generate ho raha hai?
SELECT Category, round(sum(Sales),2) as `Total Sales`,
	round(sum(Profit),2) as `Total Profit`,
    round((SUM(Profit) / SUM(Sales)) * 100,2) as `Profit Margin %` 
FROM superstore
GROUP BY Category;

# Sub-Category Analysis
SELECT Category, `Sub-Category`, SUM(Sales) as `Total Sale`,
SUM(Profit) as `Total Profit` , round((sum(Profit) / sum(Sales)) * 100, 2) as `Profit Margin%`
from superstore
where Category = 'Furniture'
group by Category, `Sub-Category` 
order by `Total Profit` asc;

# Furniture category ki sirf Tables sub-category ke liye ye metrics
SELECT
    Discount, COUNT(DISTINCT `Order ID`) as Total_orders,
    ROUND(SUM(Sales), 2) AS `Total Sales`,
    ROUND(SUM(Profit), 2) AS `Total Profit`,
    ROUND(SUM(Profit) / SUM(Sales) * 100, 2) AS `Profit Margin %`
FROM superstore
WHERE Category = 'Furniture'
  AND `Sub-Category` = 'Tables'
GROUP BY Discount
ORDER BY Discount ASC;

# Tables sub-category mein kaunse products 40% discount par loss generate kar rahe hain?
SELECT
	`Product Name`, Discount,
    COUNT(distinct `Order ID`) as Total_orders,
    ROUND(SUM(Sales), 2) AS `Total Sales`,
    ROUND(SUM(Profit), 2) AS `Total Profit`,
    ROUND(SUM(Profit) / SUM(Sales) * 100, 2) AS `Profit Margin %`
FROM superstore
WHERE Category = 'Furniture'
  AND `Sub-Category` = 'Tables'
  AND Discount IN (0, 0.40)
GROUP BY `Product Name`, Discount
ORDER BY `Profit Margin %` ASC;

# ab apan enter kar rahe h regional analysis m or ha apan ne discount vala yahi par khatam 
# kar dia h ab aage badte h regional m 

# Which region performs best?
-- Manager poochta hai:
-- Company ki sales aur profitability ke hisaab se kaunsa region best perform kar raha hai aur kaunsa region weak hai?

SELECT
    Region,
    ROUND(SUM(Sales), 2) AS `Total Sales`,
    ROUND(SUM(Profit), 2) AS `Total Profit`,
    ROUND(SUM(Profit) / SUM(Sales) * 100, 2) AS `Profit Margin %`
FROM superstore
GROUP BY Region
ORDER BY `Total Sales` DESC;

# now we will investigate central region because of less profit margin and high sale
select Distinct Region, sum(Sales) over(partition by Region) as `Total Sales`, (sum(Sales) over(partition by Region) /  sum(Sales) over()) * 100  as `Sales Contribution` 
from superstore;

# REGION ANALYSIS M AB ATA H USKE ANDAR JANA YAANI AB APAN STATE WISE FIND KARANGE
SELECT Region, Country, State, SUM(Sales) AS Total_sale, SUM(Profit) AS Total_profit,
		(SUM(Profit) / SUM(Sales)) * 100 AS `Profit Margin%`
FROM superstore
GROUP BY Region,Country, State 
ORDER BY `Profit Margin%` DESC;

SELECT Region, Country, State, SUM(Sales) AS Total_sale, SUM(Profit) AS Total_profit,
		(SUM(Profit) / SUM(Sales)) * 100 AS `Profit Margin%`
FROM superstore
GROUP BY Region,Country, State 
ORDER BY `Profit Margin%` ASC;

# ab ye state wise ho gaya h isko individually karne ki jaroorat nahi h 
# AB TIME ANALYSIS KARANGE
SELECT
    YEAR(`Order Date`) AS Years,
    ROUND(SUM(Sales), 2) AS Total_Sales,
    ROUND(SUM(Profit), 2) AS Total_Profit,
    COUNT(DISTINCT `Order ID`) AS Total_Orders
FROM superstore
GROUP BY YEAR(`Order Date`)
ORDER BY Years;

# AB YoY GROWTH NIKALANGE
with cte as (select YEAR(`Order Date`) as years, 
sum(Sales) as Total_Sales
from superstore
group by YEAR(`Order Date`)),
cte2 as (select years, Total_Sales, 
lag(Total_Sales) over(order by years) as previous
from cte)
select years, Total_Sales, previous as Previous_Year_Sales, 
((Total_Sales - previous) / previous) * 100 as `Sales Growth%`
from cte2;
	
# "Saare months mein sales ka performance kaisa raha? Kaunse months mein sales sabse zyada hoti hain?"
select year(`Order Date`) as years, month(`Order Date`) as Month_number, 
monthname(`Order Date`) as Month_name, sum(Sales) as Total_sales,
sum(Profit) as Total_Profit,
round((sum(Profit) / sum(Sales)) * 100,2) as Profit_margin
 from superstore
group by year(`Order Date`), month(`Order Date`),monthname(`Order Date`)
order by years, Month_number;

# ab apan iske 3rd phase par ja rahe h jisme karang CUSTOMER ANALYSIS
# Hamare business mein sabse valuable customers kaun hain aur revenue mein unka kitna contribution hai?"

SELECT
    `Customer ID`,
    `Customer Name`,
    COUNT(DISTINCT `Order ID`) AS Total_Orders,
    ROUND(SUM(Sales), 2) AS Total_Sales,
    ROUND(SUM(Profit), 2) AS Total_Profit,
    ROUND((SUM(Profit) / SUM(Sales)) * 100, 2) as Profit_Margin
FROM superstore
GROUP BY `Customer ID`, `Customer Name`
ORDER BY Profit_Margin DESC
LIMIT 10;

WITH CTE AS (
    SELECT
        `Customer ID`,
        `Customer Name`,
        SUM(Sales) AS Customer_Sales
    FROM superstore
    GROUP BY `Customer ID`, `Customer Name`
    ORDER BY Customer_Sales DESC
    LIMIT 10
),
CTE2 AS (
    SELECT SUM(Sales) AS Company_Sales
    FROM superstore
)
SELECT
    ROUND(SUM(CTE.Customer_Sales), 2) AS Top_10_Sales,
    ROUND(MAX(CTE2.Company_Sales), 2) AS Company_Sales,
    ROUND(
        SUM(CTE.Customer_Sales) / MAX(CTE2.Company_Sales) * 100,
        2
    ) AS Contribution_Percentage
FROM CTE
CROSS JOIN CTE2;

# "Kaunse customers high sales generate kar rahe hain, lekin company ko low profit ya loss de rahe hain?"
SELECT `Customer Name`,`Customer ID`, COUNT(DISTINCT `Order ID`) as Total_orders,
	SUM(Sales) AS Total_Sales, SUM(Profit) as Total_Profit,
    (SUM(Profit) / SUM(Sales)) * 100 as Profit_margin
from superstore
group by `Customer Name`,`Customer ID` 
having SUM(Sales) > 5000
order by Total_Profit ASC;


-- =========================================
-- 5. FINAL PROJECT SUMMARY
-- =========================================

/*
Project Title:
Retail Sales and Profitability Analysis

Objective:
To analyze retail sales and profitability
and identify business performance patterns.

Dataset:
Sample Superstore Retail Dataset.

Tools Used:
SQL and Power BI.

Analysis Areas:
1. Overall Sales and Profitability
2. Product and Category Analysis
3. Discount Analysis
4. Regional Analysis
5. Time-based Analysis
6. Customer Analysis
*/



-- 6. KEY BUSINESS INSIGHTS
/*
1. Overall Performance:
   Total Sales: $2,297,200.86
   Total Profit: $286,397.02
   Total Orders: 5,009
   Profit Margin: 12.47%

2. Category Analysis:
   Technology generated the highest Sales ($836,154.03)
   and Profit ($145,454.95), with a 17.40% margin.
   Furniture had the lowest margin of 2.49%.

3. Sub-Category Analysis:
   Tables generated a loss of $17,725.48
   with a negative margin of -8.56%.
   Bookcases also generated a loss of $3,472.56.

4. Product Analysis:
   Cubify CubeX 3D Printer Double Head Print
   was the biggest loss-making product in
   Furniture Tables, with a loss of $8,879.97.

5. Discount Analysis:
   Discount levels of 30% and above showed
   negative overall profitability.
   The 80% discount level had the lowest
   profit margin of -180.03%.

6. Regional Analysis:
   West was the strongest region with
   $108,418.45 profit and 14.94% margin.
   Central had the lowest regional margin
   of 7.92%.

7. State Analysis:
   Ohio had the lowest profit margin
   at -21.69%.
   Texas recorded the largest absolute
   loss among the displayed states,
   approximately $25,729.36.

8. Yearly Analysis:
   2017 recorded the highest Sales
   of $733,215.26 and Profit of $93,439.27.
   2016 had the highest YoY Sales Growth
   of 29.47%.

9. Monthly Analysis:
   November 2017 recorded the highest
   monthly Sales of $118,447.83.
   October 2016 had the highest monthly
   Profit Margin of 27.21%.
   January 2015 recorded a loss of $3,281.01.

10. Customer Analysis:
    Top 10 customers contributed 6.70%
    of total company Sales.
    Among 117 customers with Sales above
    $5,000, 17 generated negative Profit.
    Sean Miller generated $25,043.05 Sales
    but incurred a loss of $1,980.74.
*/

-- 7. BUSINESS RECOMMENDATIONS
/*
1. Category Strategy:
   Focus on improving Furniture profitability
   while maintaining strong performance
   in Technology and Office Supplies.

2. Product Optimization:
   Review loss-making products, especially
   Tables and Bookcases, to identify pricing,
   cost and product-mix issues.

3. Discount Management:
   Review high-discount transactions,
   particularly discount levels of 30% and above.
   Evaluate discount policies based on
   product-level profitability.

4. Regional Improvement:
   Investigate Central region performance
   and low-profitability states such as Ohio,
   Colorado and Texas.

5. Sales Growth:
   Study the factors behind strong growth
   in 2016 and 2017 to identify opportunities
   for future sales expansion.

6. Customer Profitability:
   Review loss-making high-sales customers
   and evaluate their product mix,
   discount levels and shipping costs.

7. Monthly Planning:
   Use historical monthly sales patterns
   to support inventory and promotional planning.
*/


-- =========================================
-- ANALYSIS NOTE

/*
Note:
This analysis identifies patterns and relationships
between sales, profit, discounts, products, regions,
and customers.

These findings are based on historical dataset results.
They do not establish direct causation.

Further investigation into pricing, discount policies,
product mix, and operational costs may be required
before implementing business recommendations.
*/

