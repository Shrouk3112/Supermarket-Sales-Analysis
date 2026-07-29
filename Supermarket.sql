--1): Which branch generates the highest total sales and profit?
SELECT Branch, City,
    SUM(Total) AS Total_Sales,
    SUM(gross_income) AS Total_Profit,
    COUNT(*) AS Num_Invoices
FROM dbo.supermarket_sales
GROUP BY Branch, City
ORDER BY Total_Sales DESC;
/*All three branches perform similarly (less than 4% difference in sales), but Branch C (Naypyitaw)
leads in total sales (110,568) despite having fewer invoices (328) than Branch A (340).
This means Branch C has a higher average order value, which is worth investigating further.*/



--2): Which product line sells the most, and which is most profitable?
SELECT Product_line,
    SUM(Total) AS Total_Sales,
    SUM(Quantity) AS Total_Qty_Sold,
    SUM(gross_income) AS Total_Profit,
    AVG(Rating) AS Avg_Rating
FROM dbo.supermarket_sales
GROUP BY Product_line
ORDER BY Total_Sales DESC;
/* is the top-performing category in both sales and profit, but the gap across all six product lines is relatively small 
(49K–56K). No category is significantly underperforming. Notably,
"Home and lifestyle" has the lowest average rating (6.83) despite mid-range sales —
worth investigating whether product quality or customer experience in this category needs attention.*/

-- Question 3: How do sales differ by gender and customer type?
SELECT Gender, Customer_type,
    SUM(Total) AS Total_Sales,
    AVG(Total) AS Avg_Spend_Per_Invoice,
    COUNT(*) AS Num_Invoices
FROM dbo.supermarket_sales
GROUP BY Gender, Customer_type
ORDER BY Total_Sales DESC;

/*Female members generate the highest total sales (88,146) and the highest average spend per invoice (337.7),
making them the most valuable customer segment. Interestingly, male "Normal" customers have the lowest average spend 
(305) despite a similar number of invoices to other groups —
suggesting a potential opportunity to convert them into members through loyalty incentives.*/



--4): Which payment method is most used and generates the most sales?
SELECT Payment,
    COUNT(*) AS Num_Transactions,
    SUM(Total) AS Total_Sales,
    AVG(Total) AS Avg_Transaction_Value
FROM dbo.supermarket_sales
GROUP BY Payment
ORDER BY Total_Sales DESC;
/*Cash and Ewallet are used almost equally (344 vs 345 transactions),
with Cash slightly ahead in total sales (112,206 vs 109,993).
Credit card has the fewest transactions and lowest total sales,
but its average transaction value (324) is close to Cash's (326) —
indicating no single payment method dominates customer preference,
which is useful for balanced payment infrastructure planning.*/

--5: What are the peak sales hours and days of the week?
SELECT 
    DATEPART(HOUR, Time) AS Sale_Hour,
    DATENAME(WEEKDAY, Date) AS Day_Name,
    SUM(Total) AS Total_Sales,
    COUNT(*) AS Num_Transactions
FROM dbo.supermarket_sales
GROUP BY DATEPART(HOUR, Time), DATENAME(WEEKDAY, Date)
ORDER BY Total_Sales DESC;
/*Sales peak around 7 PM (19:00) on both Tuesdays and Saturdays, with 7 PM Tuesday generating the highest single-slot
revenue (9,198). Afternoon hours (1–3 PM) and early evening (6–7 PM) consistently show strong performance across multiple days,
suggesting staffing and promotions should be concentrated around these peak windows.*/



-- 6): What is the average order value per branch and customer type?
SELECT Branch, Customer_type,
    AVG(Total) AS Avg_Order_Value,
    COUNT(*) AS Num_Invoices
FROM dbo.supermarket_sales
GROUP BY Branch, Customer_type
ORDER BY Avg_Order_Value DESC;
/*Branch C consistently has the highest average order value for both Normal (337.7) and Member (336.6) customers,
confirming the earlier finding that Branch C drives higher-value transactions despite fewer invoices. Interestingly,
membership status doesn't always increase spend —in Branch C, Normal customers slightly outspend Members,
unlike branches A and B where Members spend more.*/

-- 7): What is the most profitable product line in each branch?
WITH Branch_Product_Profit AS (
    SELECT Branch, Product_line,
        SUM(gross_income) AS Total_Profit,
        RANK() OVER (PARTITION BY Branch ORDER BY SUM(gross_income) DESC) AS Profit_Rank
    FROM dbo.supermarket_sales
    GROUP BY Branch, Product_line
)
SELECT Branch, Product_line, Total_Profit
FROM Branch_Product_Profit
WHERE Profit_Rank = 1;
/*Each branch has a different top-performing category — Branch A leads with "Home and lifestyle" (1,067),
Branch B with "Sports and travel" (952), and Branch C with "Food and beverages" (1,132), which is also the overall
best-selling category citywide. This shows customer preferences vary by location,
suggesting branch-specific inventory and marketing strategies would outperform a one-size-fits-all approach.*/

--8): Is there a relationship between product rating and sales performance?
SELECT Product_line,
    AVG(Rating) AS Avg_Rating,
    SUM(Total) AS Total_Sales,
    SUM(Quantity) AS Total_Qty_Sold
FROM dbo.supermarket_sales
GROUP BY Product_line
ORDER BY Avg_Rating DESC;
/*There's no strong correlation between rating and sales performance. 
"Food and beverages" has both the highest average rating (7.11) and highest sales, but "Health and beauty" 
has a similarly high rating (7.00) yet the lowest sales (49,193) and lowest quantity sold (854).
This suggests rating alone isn't a reliable predictor of sales —
other factors like pricing or demand seasonality likely play a bigger role.*/


--9): What is the tax contribution as a percentage of total sales per branch?
SELECT Branch,
    SUM(Tax_5) AS Total_Tax,
    SUM(Total) AS Total_Sales,
    ROUND(SUM(Tax_5) * 100.0 / SUM(Total), 2) AS Tax_Percentage
FROM dbo.supermarket_sales
GROUP BY Branch
ORDER BY Tax_Percentage DESC;
/*Tax percentage is identical across all branches (4.76%), which makes sense since tax is calculated as a fixed 5% 
rate applied consistently to every transaction (cogs-based), not something that varies by branch behavior.
This confirms the tax structure is uniform and isn't a useful differentiator between branches — 
worth noting in the report as a "no variation" finding rather than a meaningful insight.*/

--10): Which salesperson (BD_Name) generates the highest total sales?
SELECT BD_Name,
    COUNT(*) AS Num_Invoices,
    SUM(Total) AS Total_Sales,
    SUM(gross_income) AS Total_Profit,
    AVG(Total) AS Avg_Sale_Value
FROM dbo.supermarket_sales
GROUP BY BD_Name
ORDER BY Total_Sales DESC;
/*Samy leads by far in total sales (127,907) and profit, but this is expected given he handled more
than double the invoices of most other salespeople (373 vs ~300). Samira stands out differently —
with only 19 invoices, she has by far the highest average sale value (435.8), significantly above everyone else. 
This could mean Samira handles fewer but higher-value customers, or that her invoice count is unusually low
(worth checking why — recent hire, part-time, or a data entry issue).*/















