"""Run every query in a .sql file and print the results as tables.

Example: python run_sql.py queries/01_basics.sql
"""
import sqlite3
import sys
from pathlib import Path

DATABASE = Path(__file__).resolve().parent / "aml_alerts.db"
MAX_ROWS = 20


def print_table(headers, rows):
    table = [headers] + [["NULL" if v is None else str(v) for v in row] for row in rows]
    widths = [max(len(line[i]) for line in table) for i in range(len(headers))]
    for number, line in enumerate(table):
        print("  ".join(value.ljust(width) for value, width in zip(line, widths)))
        if number == 0:
            print("  ".join("-" * width for width in widths))


def main():
    if len(sys.argv) != 2:
        sys.exit("Usage: python run_sql.py queries/01_basics.sql")
    if not DATABASE.exists():
        sys.exit("aml_alerts.db not found. Run python load_data.py first.")

    text = Path(sys.argv[1]).read_text(encoding="utf-8")
    connection = sqlite3.connect(DATABASE)
    for query in text.split(";"):
        lines = query.strip().splitlines()
        if not any(line.strip() and not line.strip().startswith("--") for line in lines):
            continue
        for line in lines:
            if line.startswith("--"):
                print(line[2:].strip())
        cursor = connection.execute(query)
        headers = [column[0] for column in cursor.description]
        rows = cursor.fetchall()
        print_table(headers, rows[:MAX_ROWS])
        if len(rows) > MAX_ROWS:
            print(f"... {len(rows) - MAX_ROWS} more rows")
        print()
    connection.close()


if __name__ == "__main__":
    main()