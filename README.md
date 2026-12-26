# AML Alert Analysis with SQL

SQL analysis of 10,307 anti-money-laundering alerts, written from the point of view of an analyst who has to decide where an investigation team should look first.

The alerts come from my [AML detection platform](https://github.com/Atharva0630/real-time-aml-detection-platform), which scored 862,792 payments from two days (9 and 10 September 2022).

## Main findings

| Question | Finding |
|---|---|
| Which tier deserves attention first? | High: 50.6% of its alerts are laundering, against 2.6% in Medium |
| Is a total amount a good summary? | No. One alert holds 68.4% of all the money in the High tier |
| Do accounts with many alerts launder more? | Not always. The account with the most alerts (75) has no laundering |
| Which amounts are riskiest? | $10K to $100K: 21.8% laundering, against 5.1% for $1K to $10K |
| Can SQL find layering? | Yes. In 34 of 42 pass-through pairs (81%), both payments are laundering |

**One chain found with a self join:** about $15,000 moved through three accounts in 11 hours, in four payments. All four are laundering.

## Queries

| File | Questions | SQL used |
|---|---|---|
| `queries/01_basics.sql` | Q1 to Q5 | `GROUP BY`, `WHERE`, subquery |
| `queries/02_accounts.sql` | Q6 to Q8 | `HAVING`, `COUNT(DISTINCT)`, `CASE` |
| `queries/03_advanced.sql` | Q9 to Q13 | CTEs, `ROW_NUMBER`, running total, `LAG`, self join |
| `queries/04_findings.sql` | Q14 to Q16 | The numbers behind the findings |

`queries/practice.sql` holds three extra exercises.

## Run it

Only Python is needed. There is nothing to install.

```bash
python load_data.py
python run_sql.py queries/01_basics.sql
```

## Limits

- The data is simulated, so the findings describe this dataset and not a real bank.
- `is_laundering` is the true answer from the simulation. It is used only to check how good a rule is. A real analyst would not have it.
- The table holds only alerts, not all payments. A chain is found only if every payment in it raised an alert.

## Data

The alerts are derived from IBM's synthetic AML transactions (Altman et al., 2023), released under the CDLA-Sharing-1.0 licence.