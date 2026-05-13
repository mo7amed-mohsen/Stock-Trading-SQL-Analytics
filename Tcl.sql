---------------------------------أكتر 5 شركات ربحاً وأكتر 5 خسارة
WITH CTE AS (
    SELECT 
       td.company_id,
    SUM(CASE WHEN type_id = 2 THEN net_amount ELSE 0 END) -
    SUM(CASE WHEN type_id = 1 THEN net_amount ELSE 0 END) AS Net_profit

    from   vw_Transaction_Net td
       
    where td.company_id != 13
    GROUP BY td.company_id
 --   order by Net_profit desc
),

Top5 AS (
    SELECT *,
           ROW_NUMBER() OVER (ORDER BY Net_profit DESC) AS rn
    FROM CTE
),

Last5 AS (
    SELECT *,
           ROW_NUMBER() OVER (ORDER BY Net_profit ASC) AS rn
    FROM CTE
)

SELECT 
    Top5.company_id   AS Top_Company,
    Top5.Net_profit  AS Top_Profit,
    Last5.company_id  AS Last_Company,
    Last5.Net_profit AS Last_Profit
FROM Top5 JOIN Last5
          ON Top5.rn = Last5.rn
WHERE Top5.rn <= 5 OR Last5.rn <= 5;
-----------desion making
--follow trend (Keep Winners → Cut Losers)
--إي اف جي والمصرية للدواجن — أعلى عائد، دي قطاعات مالية وغذائية مستقرة، يستاهلوا زيادة في التخصيص.
--المصرية للاتصالات — سهم دفاعي، ربح كويس مع مخاطرة منخفضة.

--الخاسرين — محتاج تسأل سؤال مهم:

--هل الخسارة بسبب توقيت الدخول الغلط ولا السهم نفسه ضعيف؟


--بلتون القابضة — أعلى خسارة بفارق كبير (-13K) — دي علامة خطر، راجع هل لسه عندك أسهم فيها.
--عامر جروب وكابو — خسارة متوسطة، ممكن تكون خسارة توقيت.
--القلعة للاستشارات — شركة استشارات في سوق متقلب.


-----------أعلى صفقة بيع وأعلى صفقة شراء من حيث القيمة
with cte as (

    SELECT 
    td.transaction_id,
    td.type_id,
    td.total_value,
    td.net_amount
    from   vw_Transaction_Net td
    where td.company_id != 13
) ,
Ranked AS (
    SELECT *,
           ROW_NUMBER() OVER (
               PARTITION BY type_id 
            ORDER BY net_amount DESC
  ) AS rn
    FROM cte
)
SELECT 
    MAX(CASE WHEN type_id = 1 THEN transaction_id END) AS Transaction_buy_id,
    MAX(CASE WHEN type_id = 1 THEN net_amount END)   AS highest_buy,

    MAX(CASE WHEN type_id = 2 THEN transaction_id END) AS Transation_sell_id,
    MAX(CASE WHEN type_id = 2 THEN net_amount END)   AS highest_sell

FROM Ranked
WHERE rn = 1;
--desion making
إي اف جي بتستخدمها كـ Trading سريع مش استثمار — وده يفسر ليه هي أعلى ربح عندك.
الاستراتيجية شغالة بس محتاج stop loss واضح لأن نفس الصفقة ممكن تبقى أعلى خسارة لو السوق اتعكس
--88,92
select * from Transactions AS T  JOIN Transaction_Details AS TD
ON T.transaction_id=TD.transaction_id
where T.transaction_id IN (92,88)


----------- إجمالي العمولات المدفوعة في كل شهر مع صافي الربح في الشهر
SELECT 
    YEAR(transaction_date) AS Year,
    MONTH(transaction_date) AS Month,
    SUM(td.commission_value) AS total_commusion, 
    SUM(CASE WHEN t.type_id = 2 THEN td.net_amount ELSE 0 END) -
    SUM(CASE WHEN t.type_id = 1 THEN td.net_amount ELSE 0 END) AS Net_profit
FROM Transactions as t join  vw_Transaction_Net td
on t.transaction_id=td.transaction_id

where td.company_id!=13
GROUP BY 
    YEAR(transaction_date),
    MONTH(transaction_date)
ORDER BY 
Year,Month;
--١. فبراير علّمك الدرس الأهم:

--أقل صفقات + انتقائية أعلى = ربح أكبر

--٢. العمولة مؤشر خطر:

--لما العمولة ترتفع لـ 26K في شهر واحد — ده علامة إنك بتتداول بعاطفة مش بمنطق.

--٣. الخسارة الكلية لسه موجودة:
--108,086 + (-75,386) + 138,956 = -44,516 إجمالي خسارة
--يعني لسه في المنطقة الحمراء — فبراير كويس بس مش كفاية لتعويض الشهرين.

--الخطوة الجاية 🔍
--عايز تعرف أنهي شركة سببت خسارة ديسمبر ويناير عشان تقرر تتجنبها؟

----------- اجمالي العمولات مع صافي التعاملات 

select 
    SUM(td.commission_value) AS total_commusion,
    SUM(CASE WHEN t.type_id = 2 THEN td.net_amount ELSE 0 END) -
    SUM(CASE WHEN t.type_id = 1 THEN td.net_amount ELSE 0 END) AS Net_profit
FROM Transactions as t join  vw_Transaction_Net td
on t.transaction_id=td.transaction_id
where td.company_id!=13



-------الفترة بين الشراء والبيع لكل شركة — كام يوم احتفظت بالسهم
WITH Buys AS (
    SELECT 
        t.company_id,
        t.transaction_id AS buy_id,
        t.transaction_date AS buy_date,
        td.shares,
        ROW_NUMBER() OVER (
            PARTITION BY t.company_id 
            ORDER BY t.transaction_date, t.transaction_id
        ) AS rn
    FROM Transactions t join Transaction_Details td
    on t.transaction_id=td.transaction_id
    WHERE t.type_id = 1
),
Sells AS (
    SELECT 
        t.company_id,
        t.transaction_id AS sell_id,
        t.transaction_date AS sell_date,
        td.shares,
        ROW_NUMBER() OVER (
            PARTITION BY t.company_id 
            ORDER BY t.transaction_date, t.transaction_id
        ) AS rn
    FROM Transactions t join Transaction_Details td
    on t.transaction_id=td.transaction_id
    WHERE t.type_id = 2
)
SELECT 
    b.company_id,
    b.buy_id,
    s.sell_id,
    b.buy_date,
    s.sell_date,
    DATEDIFF(DAY, b.buy_date, s.sell_date) AS holding_days
FROM Buys b
JOIN Sells s
  ON b.company_id = s.company_id
 AND s.rn = b.rn
ORDER BY  holding_days desc;

 WITH Buys AS ( 
    SELECT 
        t.company_id,
        t.transaction_id AS buy_id,
        t.transaction_date AS buy_date,
        td.shares AS buy_shares,
        ROW_NUMBER() OVER (
            PARTITION BY t.company_id 
            ORDER BY t.transaction_date, t.transaction_id
        ) AS rn
    FROM Transactions t 
    JOIN Transaction_Details td ON t.transaction_id = td.transaction_id
    WHERE t.type_id = 1
),
Sells AS (
    SELECT 
        t.company_id,
        t.transaction_id AS sell_id,
        t.transaction_date AS sell_date,
        td.shares AS sell_shares,
        ROW_NUMBER() OVER (
            PARTITION BY t.company_id 
            ORDER BY t.transaction_date, t.transaction_id
        ) AS rn
    FROM Transactions t 
    JOIN Transaction_Details td ON t.transaction_id = td.transaction_id
    WHERE t.type_id = 2
)
SELECT 
    c.company_id,
    b.buy_id,
    s.sell_id,
    b.buy_date,
    s.sell_date,
    b.buy_shares,
    s.sell_shares,
    DATEDIFF(DAY, b.buy_date, s.sell_date) AS holding_days
FROM Buys b
JOIN Sells s     ON b.company_id = s.company_id
                AND b.rn = s.rn  -- 1:1 matching بالترتيب
JOIN Companies c ON c.company_id = b.company_id
ORDER BY  holding_days desc;

 










SELECT  top 5 t.company_id,
           SUM(CASE WHEN t.type_id = 2 THEN td.total_value ELSE 0 END) -
           SUM(CASE WHEN t.type_id = 1 THEN td.total_value  ELSE 0 END) AS صافي_الربح
from Transactions as t join Transaction_Details as td
on t.transaction_id=td.transaction_id
group by company_id
order by صافي_الربح desc
UNION ALL
SELECT  top 5 t.company_id,
           SUM(CASE WHEN t.type_id = 2 THEN td.total_value ELSE 0 END) -
           SUM(CASE WHEN t.type_id = 1 THEN td.total_value  ELSE 0 END) AS صافي_الخساره
from Transactions as t join Transaction_Details as td
on t.transaction_id=td.transaction_id
group by company_id
order by صافي_الخساره asc



select * from Companies

select *from Transactions as t join Companies as c
on t.company_id=c.company_id join Transaction_Details as td
on t.transaction_id=td.transaction_id









-- إجمالي الـ net_amount لكل شركة
SELECT 
    c.company_name,
    COUNT(t.transaction_id)  AS عدد_الصفقات,
    SUM(td.net_amount)       AS اجمالي_net_amount
FROM Companies AS c
JOIN Transactions AS t  ON c.company_id  = t.company_id
JOIN Transaction_Details AS td ON td.transaction_id = t.transaction_id
GROUP BY c.company_name
ORDER BY اجمالي_net_amount DESC;

SELECT 
    c.company_name,
    SUM(CASE WHEN tt.type_name = 'Sell' THEN a.credit ELSE 0 END) AS اجمالي_البيع,
    SUM(CASE WHEN tt.type_name = 'Buy'  THEN a.debit  ELSE 0 END) AS اجمالي_الشراء,
    SUM(CASE WHEN tt.type_name = 'Sell' THEN a.credit ELSE 0 END) -
    SUM(CASE WHEN tt.type_name = 'Buy'  THEN a.debit  ELSE 0 END) AS صافي_الربح,
    SUM(td.commission_value)                                        AS اجمالي_العمولة
FROM Companies AS c
JOIN Transactions AS t         ON c.company_id      = t.company_id
JOIN Transaction_Types AS tt   ON t.type_id         = tt.type_id
JOIN Transaction_Details AS td ON td.transaction_id = t.transaction_id
JOIN Accounting AS a           ON a.transaction_id  = t.transaction_id
GROUP BY c.company_name
ORDER BY صافي_الربح DESC;


SELECT 
    c.company_name,
    SUM(CASE WHEN tt.type_name = 'Sell' THEN td.total_value ELSE 0 END) AS اجمالي_البيع,
    SUM(CASE WHEN tt.type_name = 'Buy'  THEN td.total_value  ELSE 0 END) AS اجمالي_الشراء,
    SUM(CASE WHEN tt.type_name = 'Sell' THEN td.total_value ELSE 0 END) -
    SUM(CASE WHEN tt.type_name = 'Buy'  THEN td.total_value  ELSE 0 END) AS صافي_الربح,
    SUM(td.commission_value)                                        AS اجمالي_العمولة
FROM Companies AS c
JOIN Transactions AS t         ON c.company_id      = t.company_id
JOIN Transaction_Types AS tt   ON t.type_id         = tt.type_id
JOIN Transaction_Details AS td ON td.transaction_id = t.transaction_id
GROUP BY c.company_name
ORDER BY صافي_الربح DESC;

SELECT 
    c.company_name,
    SUM(CASE WHEN tt.type_name = 'Sell' THEN td.total_value ELSE 0 END) AS اجمالي_البيع,
    SUM(CASE WHEN tt.type_name = 'Buy'  THEN td.total_value ELSE 0 END) AS اجمالي_الشراء,
    SUM(CASE WHEN tt.type_name = 'Sell' THEN td.total_value ELSE 0 END) -
    SUM(CASE WHEN tt.type_name = 'Buy'  THEN td.total_value ELSE 0 END) -
    SUM(td.commission_value)                                              AS صافي_الربح_بعد_العمولة,
    SUM(td.commission_value)                                              AS اجمالي_العمولة
FROM Companies AS c
JOIN Transactions AS t         ON c.company_id      = t.company_id
JOIN Transaction_Types AS tt   ON t.type_id         = tt.type_id
JOIN Transaction_Details AS td ON td.transaction_id = t.transaction_id
GROUP BY c.company_name
ORDER BY صافي_الربح_بعد_العمولة DESC;