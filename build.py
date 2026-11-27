"""Rebuild the SQL tables and query outputs from the included data extracts."""
import csv
import sqlite3
from pathlib import Path

ROOT = Path(__file__).resolve().parent

def load(db, path, table, integer_columns=()):
    with path.open(newline='') as handle:
        rows = csv.reader(handle)
        columns = next(rows)
        schema = ', '.join(f'"{col}" {"INTEGER" if col in integer_columns else "TEXT"}' for col in columns)
        db.execute(f'CREATE TABLE {table} ({schema})')
        db.executemany(f'INSERT INTO {table} VALUES ({",".join("?" for _ in columns)})', rows)

def export(db, sql, path):
    result = db.execute(sql)
    with path.open('w', newline='') as handle:
        writer = csv.writer(handle)
        writer.writerow([col[0] for col in result.description])
        writer.writerows(result)

def build():
    finance = ROOT
    with sqlite3.connect(':memory:') as db:
        with (finance / 'data' / 'credit-input.csv').open() as handle:
            columns = next(csv.reader(handle))
        load(db, finance / 'data' / 'credit-input.csv', 'clients', columns)
        db.executescript((finance / 'sql' / 'model.sql').read_text())
        assert db.execute('SELECT COUNT(*), COUNT(DISTINCT id), SUM(default_flag), MIN(limit_bal) > 0 FROM clients').fetchone() == (30000,30000,6636,1)
        assert db.execute('SELECT COUNT(*) FROM monthly').fetchone()[0] == 180000
        results = finance / 'results'
        results.mkdir(exist_ok=True)
        queries = (finance / 'sql' / 'questions.sql').read_text().strip().split(';')
        for index, sql in enumerate(filter(str.strip, queries), 1):
            export(db, sql, results / f'{index:02d}.csv')


if __name__ == '__main__':
    build()
