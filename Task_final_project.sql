SELECT * FROM Transactions;
SELECT * FROM Customers;

# список клиентов с непрерывной историей за год, то есть каждый месяц на регулярной основе без пропусков за указанный годовой период, 
# средний чек за период с 01.06.2015 по 01.06.2016, средняя сумма покупок за месяц, количество всех операций по клиенту за период
SELECT
	ID_client, 
    SUM(Sum_payment) / 12 AS avg_month_payment,
    COUNT(*) AS total_operations
FROM Transactions
WHERE date_new >= '2015-06-01' AND date_new < '2016-06-01'
GROUP BY ID_client
HAVING COUNT(DISTINCT DATE_FORMAT(date_new, '%Y-%m')) = 12;

# средняя сумма чека в месяц
SELECT
	DATE_FORMAT(date_new, '%Y-%m') AS month,
    AVG(Sum_payment) AS avg_check
FROM Transactions
WHERE date_new >= '2015-06-01' AND date_new < '2016-06-01'
GROUP BY month 
ORDER BY month;

# среднее количество операций в месяц;
SELECT
	DATE_FORMAT(date_new, '%Y-%m') AS month,
    COUNT(*)/COUNT(DISTINCT ID_client) AS avg_transactions
FROM Transactions
WHERE date_new >= '2015-06-01' AND date_new < '2016-06-01'
GROUP BY month 
ORDER BY month;

# количество клиентов, которые совершали операции
SELECT
	DATE_FORMAT(date_new, '%Y-%m') AS month,
    COUNT(DISTINCT ID_client) AS number_of_clients
FROM Transactions
WHERE date_new >= '2015-06-01' AND date_new < '2016-06-01'
GROUP BY month 
ORDER BY month;

# долю от общего количества операций за год и долю в месяц от общей суммы операций;
SET @total_ops = (
	SELECT COUNT(*)
    FROM Transactions
    WHERE date_new >= '2015-06-01' AND date_new < '2016-06-01');
SET @total_sum = (
	SELECT SUM(sum_payment)
    FROM Transactions
    WHERE date_new >= '2015-06-01' AND date_new < '2016-06-01');
SELECT 
	DATE_FORMAT(date_new, '%Y-%m') AS month,
    COUNT(*) AS operations,
    SUM(sum_payment) AS total_sum,
    COUNT(*) / @total_ops AS ops_share,
    SUM(sum_payment) / @total_sum AS sum_share
FROM transactions
WHERE date_new >= '2015-06-01' AND date_new < '2016-06-01'
GROUP BY month  
ORDER BY month;

# вывести % соотношение M/F/NA в каждом месяце с их долей затрат;
SELECT 
	DATE_FORMAT(t.date_new, '%Y-%m') AS month,
    COALESCE(c.Gender, 'NA') AS gender,
    COUNT(*)/SUM(COUNT(*)) OVER (PARTITION BY DATE_FORMAT(t.date_new, '%Y-%m')) AS percent_operations,
    SUM(t.Sum_payment)/SUM(SUM(t.SUM_payment)) OVER (PARTITION BY DATE_FORMAT(t.date_new, '%Y-%m')) AS spend_share
FROM Transactions t 
LEFT JOIN Customers c ON t.ID_client = c.Id_client
WHERE t.date_new >= '2015-06-01' AND t.date_new < '2016-06-01'
GROUP BY month, gender
ORDER BY month, gender;

# возрастные группы клиентов с шагом 10 лет и отдельно клиентов, у которых нет данной информации, с параметрами сумма и количество операций за весь период, и поквартально - средние показатели и %.
SELECT
	CASE
		WHEN c.age IS NULL THEN 'NA'
        ELSE CONCAT(FLOOR(c.age/10) * 10, '-', FLOOR(c.age/10) * 10 + 9)
	END AS age_group,
    COUNT(*) AS operations,
    SUM(t.Sum_payment) AS total_sum
FROM Transactions t 
LEFT JOIN Customers c ON t.ID_client = c.Id_client
WHERE t.date_new >= '2015-06-01' AND t.date_new < '2016-06-01'
GROUP BY age_group
ORDER BY age_group;
    
    
    

