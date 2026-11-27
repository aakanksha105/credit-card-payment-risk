-- 01. What share of clients defaulted the following month?
SELECT COUNT(*) clients, SUM(default_flag) defaults,
       ROUND(100.0*AVG(default_flag),2) default_pct FROM behavior;

-- 02. How does September delinquency relate to default?
SELECT CASE WHEN september >= 1 THEN 'Late' ELSE 'Not late' END segment,
       COUNT(*) clients, SUM(default_flag) defaults, ROUND(100.0*AVG(default_flag),2) default_pct
FROM behavior GROUP BY segment ORDER BY default_pct DESC;

-- 03. How does repeated lateness relate to default?
SELECT late_months, COUNT(*) clients, SUM(default_flag) defaults,
       ROUND(100.0*AVG(default_flag),2) default_pct FROM behavior GROUP BY late_months ORDER BY late_months;

-- 04. Which September utilization bands saw more defaults?
SELECT utilization, COUNT(*) clients, SUM(default_flag) defaults,
       ROUND(100.0*AVG(default_flag),2) default_pct FROM behavior GROUP BY utilization ORDER BY default_pct DESC;

-- 05. Which loan-limit quartiles saw more defaults?
WITH quartiles AS (
  SELECT *, NTILE(4) OVER (ORDER BY limit_bal, id) AS quartile FROM behavior
)
SELECT quartile, MIN(limit_bal) min_limit, MAX(limit_bal) max_limit, COUNT(*) clients,
       ROUND(100.0*AVG(default_flag),2) default_pct FROM quartiles GROUP BY quartile;

-- 06. What was the month-by-month delinquency prevalence?
SELECT month, COUNT(*) clients, SUM(status >= 1) late,
       ROUND(100.0*AVG(status >= 1),2) late_pct FROM monthly GROUP BY month ORDER BY month;

-- 07. How often did late clients return to a non-late status the following month?
WITH transitions AS (
  SELECT *, LAG(status) OVER (PARTITION BY id ORDER BY month) AS previous_status FROM monthly
)
SELECT month, COUNT(*) prior_late, SUM(status < 1) recovered,
       ROUND(100.0*AVG(status < 1),2) recovery_pct
FROM transitions WHERE previous_status >= 1 GROUP BY month ORDER BY month;

-- 08. How frequently did previously non-late clients become late?
WITH transitions AS (
  SELECT *, LAG(status) OVER (PARTITION BY id ORDER BY month) AS previous_status FROM monthly
)
SELECT month, COUNT(*) prior_non_late, SUM(status >= 1) newly_late,
       ROUND(100.0*AVG(status >= 1),2) newly_late_pct
FROM transitions WHERE previous_status < 1 GROUP BY month ORDER BY month;

-- 09. How long does delinquency persist in each first-observed-late cohort?
SELECT b.first_observed_late cohort, m.month - b.first_observed_late months_since,
       COUNT(*) clients, SUM(m.status >= 1) still_or_again_late,
       ROUND(100.0*AVG(m.status >= 1),2) late_pct
FROM behavior b JOIN monthly m USING(id)
WHERE m.month >= b.first_observed_late GROUP BY cohort, months_since ORDER BY cohort, months_since;

-- 10. How does October default vary by first-observed-late cohort?
SELECT COALESCE(CAST(first_observed_late AS TEXT),'Never late') cohort, COUNT(*) clients,
       SUM(default_flag) defaults, ROUND(100.0*AVG(default_flag),2) default_pct
FROM behavior GROUP BY cohort ORDER BY cohort;

-- 11. How does worst observed delinquency severity relate to default?
SELECT MAX(0,worst_status) AS worst_delay, COUNT(*) clients,
       ROUND(100.0*AVG(default_flag),2) default_pct FROM behavior GROUP BY 1 ORDER BY 1;

-- 12. What share of September positive-bill customers made no payment?
SELECT COUNT(*) clients, SUM(september_payment = 0) zero_payment,
       ROUND(100.0*AVG(september_payment = 0),2) zero_payment_pct
FROM behavior WHERE september_bill > 0;

-- 13. Among September positive-bill customers, how did default differ by payment coverage?
WITH bands AS (
  SELECT *, CASE WHEN september_payment = 0 THEN 'Zero'
                 WHEN september_payment < september_bill THEN 'Partial'
                 ELSE 'At least the bill' END AS coverage
  FROM behavior WHERE september_bill > 0
)
SELECT coverage, COUNT(*) clients, SUM(default_flag) defaults,
       ROUND(100.0*AVG(default_flag),2) default_pct FROM bands GROUP BY coverage;

-- 14. How many October defaults had no recorded late month in April–September?
SELECT SUM(late_months=0) defaults_without_late, COUNT(*) defaults,
       ROUND(100.0*AVG(late_months=0),2) pct_of_defaults FROM behavior WHERE default_flag=1;

-- 15. How concentrated were defaults across repeat-lateness segments?
WITH segments AS (SELECT late_months, SUM(default_flag) defaults FROM behavior GROUP BY late_months)
SELECT late_months, defaults, ROUND(100.0*defaults/SUM(defaults) OVER (),2) share_pct,
       ROUND(100.0*SUM(defaults) OVER (ORDER BY late_months DESC)/SUM(defaults) OVER (),2) cumulative_pct
FROM segments ORDER BY late_months DESC;

-- 16. What were average September bills and payments by October outcome?
SELECT default_flag, COUNT(*) clients, ROUND(AVG(september_bill),2) mean_bill_ntd,
       ROUND(AVG(september_payment),2) mean_payment_ntd FROM behavior GROUP BY default_flag;

-- 17. Which sizable intersections of utilization and delinquency merit review?
WITH segments AS (
  SELECT utilization, CASE WHEN september >= 1 THEN 'Late' ELSE 'Not late' END status,
         COUNT(*) clients, SUM(default_flag) defaults, ROUND(100.0*AVG(default_flag),2) default_pct
  FROM behavior GROUP BY utilization, status HAVING COUNT(*) >= 250
)
SELECT DENSE_RANK() OVER (ORDER BY default_pct DESC) rate_rank, *
FROM segments ORDER BY rate_rank, clients DESC;

-- 18. How much historical coverage would a September-late review rule have had?
SELECT SUM(september >= 1) review_clients, SUM((september >= 1) AND default_flag=1) flagged_defaults,
       SUM(default_flag) all_defaults,
       ROUND(100.0*SUM((september >= 1) AND default_flag=1)/SUM(default_flag),2) default_coverage_pct
FROM behavior;
