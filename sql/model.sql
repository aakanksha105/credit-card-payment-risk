-- Monthly observations are snapshots of the same clients, ordered April to September.
CREATE VIEW monthly AS
SELECT id, 1 AS month, pay_6 AS status, bill_amt6 AS bill, pay_amt6 AS payment FROM clients
UNION ALL SELECT id, 2, pay_5, bill_amt5, pay_amt5 FROM clients
UNION ALL SELECT id, 3, pay_4, bill_amt4, pay_amt4 FROM clients
UNION ALL SELECT id, 4, pay_3, bill_amt3, pay_amt3 FROM clients
UNION ALL SELECT id, 5, pay_2, bill_amt2, pay_amt2 FROM clients
UNION ALL SELECT id, 6, pay_0, bill_amt1, pay_amt1 FROM clients;
CREATE VIEW behavior AS
WITH history AS (
  SELECT id, SUM(status >= 1) AS late_months, MAX(status) AS worst_status,
         MAX(CASE WHEN month = 6 THEN status END) AS september,
         MIN(CASE WHEN status >= 1 THEN month END) AS first_observed_late,
         MAX(CASE WHEN month = 6 THEN bill END) AS september_bill,
         MAX(CASE WHEN month = 6 THEN payment END) AS september_payment
  FROM monthly GROUP BY id
)
SELECT c.id, c.default_flag, c.limit_bal, h.late_months, h.worst_status, h.september,
       h.first_observed_late, h.september_bill, h.september_payment,
       CASE WHEN h.september_bill <= 0 THEN 'No positive bill'
            WHEN 1.0 * h.september_bill / c.limit_bal < 0.30 THEN 'Below 30%'
            WHEN 1.0 * h.september_bill / c.limit_bal < 0.80 THEN '30% to <80%'
            ELSE '80% or higher' END AS utilization
FROM clients c JOIN history h USING (id);
