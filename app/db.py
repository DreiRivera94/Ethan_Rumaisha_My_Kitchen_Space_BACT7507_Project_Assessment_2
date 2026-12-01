"""One MySQL connection per HTTP request; SQL parameters prevent injection."""
import mysql.connector
from flask import current_app, g


def connection():
    """Open the local MySQL database lazily and reuse it for this request."""
    if 'mysql_connection' not in g:
        g.mysql_connection = mysql.connector.connect(
            host=current_app.config['DB_HOST'], port=current_app.config['DB_PORT'],
            user=current_app.config['DB_USER'], password=current_app.config['DB_PASSWORD'],
            database=current_app.config['DB_NAME'], connection_timeout=5,
        )
    return g.mysql_connection


def close_connection(_error=None):
    """Always close request-scoped connections, including after exceptions."""
    conn = g.pop('mysql_connection', None)
    if conn is not None:
        conn.close()


def all_rows(sql, params=()):
    """Fetch dictionary rows so callers do not depend on column positions."""
    cursor = connection().cursor(dictionary=True)
    try:
        cursor.execute(sql, params)
        return cursor.fetchall()
    finally:
        cursor.close()


def one_row(sql, params=()):
    """Fetch a single row, or None if the query finds nothing."""
    cursor = connection().cursor(dictionary=True)
    try:
        cursor.execute(sql, params)
        return cursor.fetchone()
    finally:
        cursor.close()


def execute(sql, params=()):
    """Execute one parameterized write and return its inserted ID."""
    cursor = connection().cursor()
    try:
        cursor.execute(sql, params)
        return cursor.lastrowid
    finally:
        cursor.close()
