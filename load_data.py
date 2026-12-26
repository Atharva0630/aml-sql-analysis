"""Load the AML alerts CSV into a SQLite database (run once, safe to repeat)."""
import csv
import sqlite3
from pathlib import Path

FOLDER = Path(__file__).resolve().parent
CSV_FILE = FOLDER / "data" / "hi_small_alerts.csv"
DATABASE = FOLDER / "aml_alerts.db"

# Columns that are numbers. Every other column is stored as text.
REAL_COLUMNS = {
    "amount_usd", "risk_score", "est_probability", "model_score",
    "payment_format_impact", "reason_1_impact", "reason_2_impact", "reason_3_impact",
}
INTEGER_COLUMNS = {"is_laundering"}


def column_type(name):
    if name in REAL_COLUMNS:
        return "REAL"
    if name in INTEGER_COLUMNS:
        return "INTEGER"
    return "TEXT"


def main():
    with open(CSV_FILE, newline="", encoding="utf-8") as file:
        reader = csv.reader(file)
        header = next(reader)
        # An empty cell becomes NULL, the SQL word for "no value"
        rows = [[value if value != "" else None for value in row] for row in reader]

    columns = ", ".join(f'"{name}" {column_type(name)}' for name in header)
    marks = ", ".join("?" for _ in header)

    connection = sqlite3.connect(DATABASE)
    with connection:
        connection.execute("DROP TABLE IF EXISTS alerts")
        connection.execute(f"CREATE TABLE alerts ({columns})")
        connection.executemany(f"INSERT INTO alerts VALUES ({marks})", rows)

    print("Alerts loaded:", connection.execute("SELECT COUNT(*) FROM alerts").fetchone()[0])
    query = """
        SELECT risk_tier, COUNT(*), SUM(is_laundering)
        FROM alerts
        GROUP BY risk_tier
        ORDER BY risk_tier
    """
    for tier, alerts, laundering in connection.execute(query):
        print(f"{tier}: {alerts} alerts, {laundering} laundering")
    connection.close()


if __name__ == "__main__":
    main()