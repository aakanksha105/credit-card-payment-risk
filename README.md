# Credit Card Payment Risk | 18 SQL Business Questions

**Business question.** Which repayment patterns preceded October 2005 default, and how many observed defaults would a simple outreach flag have captured?

[View live Tableau dashboard](https://public.tableau.com/app/profile/aakanksha.bhondve/viz/Credit_Card_Payment_Risk_Tableau_Updated/CreditCardPaymentRiskOverview) · [Download Tableau workbook](tableau/Credit_Card_Payment_Risk_Tableau_Updated.twbx) · [18 SQL questions](sql/questions.sql) · [SQL views](sql/model.sql) · [Query results](results/) · [UCI source](https://doi.org/10.24432/C55S3H)

![Credit Card Payment Risk dashboard showing monthly delinquency, October default rates, and a cohort heatmap](images/dashboard-cohort-heatmap.png)

## Three findings

1. **50.29%** of clients late in September defaulted in October, compared with **13.83%** of clients who were not late in September ([query 02](results/02.csv)).
2. Default increased from **11.71%** among clients with zero observed late months to **70.32%** among clients late in all six observed months ([query 03](results/03.csv)).
3. A September-late flag identified **6,818 of 30,000** clients for review and captured **3,429 of 6,636** October defaults (**51.67%**, [query 18](results/18.csv)).

**Recommendation.** Pilot supportive outreach for recent or repeat late payers, then evaluate reach and repayment outcomes using newer, out-of-time data before operational use.

## Data and methods

I-Cheng Yeh (2009), *Default of Credit Card Clients*, UCI Machine Learning Repository, DOI 10.24432/C55S3H, CC BY 4.0. The included adaptation keeps repayment, balance, credit limit and outcome fields and omits demographic fields. Amounts are in New Taiwan dollars. Each client has six observed months from April–September 2005 and one next-month default label.

SQL reshapes the repayment columns into 180,000 client-month observations. A status of at least 1 denotes late. Cohorts start in the first observed late month and track the share late again at each subsequent observation, including after recovery. Earlier account history is unavailable, so April cohorts may include already-delinquent clients. Credit-limit quartiles can split ties by client ID. Findings are historical associations and derive from a single institution and period.

## Reproduce the analysis

Run `python3 build.py` from the repository root. Python 3 with SQLite window-function support is sufficient. The script reads `data/`, executes the SQL in `sql/`, and rewrites the CSVs in `results/`.

Open the packaged workbook from `tableau/` in Tableau Public or Tableau Desktop. The workbook includes the dashboard's embedded summary extract. The build script regenerates the SQL results.
