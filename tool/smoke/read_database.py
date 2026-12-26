"""Tells what a database of the app has, in one line, also about what goes wrong.

Usage: python -I tool/smoke/read_database.py <file>
It never creates the file. The moment of the first category tells one database from
another.
"""

import pathlib
import sqlite3
import sys

try:
    address = pathlib.Path(sys.argv[1]).absolute().as_uri() + '?mode=ro'
    database = sqlite3.connect(address, uri=True)
    created = [moment for moment, in database.execute(
        'SELECT created_at FROM categories ORDER BY position')]
    check = database.execute('PRAGMA quick_check').fetchone()[0]
    first = created[0] if created else 'nothing'
    print(f'{len(created)} categories, the first of {first}, check {check}')
except Exception as error:
    print(f'not read: {error}')
