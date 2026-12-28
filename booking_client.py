"""Small MySQL client for the Little Lemon stored procedures.
Set MYSQL_HOST, MYSQL_USER, MYSQL_PASSWORD, MYSQL_DATABASE before running.
"""
import os
import mysql.connector


def connect():
    return mysql.connector.connect(
        host=os.getenv('MYSQL_HOST', 'localhost'),
        port=int(os.getenv('MYSQL_PORT', '3306')),
        user=os.environ['MYSQL_USER'],
        password=os.environ['MYSQL_PASSWORD'],
        database=os.getenv('MYSQL_DATABASE', 'little_lemon'),
    )


def call_procedure(name, args=()):
    # Procedure names are chosen from this fixed allowlist.
    if name not in {'GetMaxQuantity', 'ManageBooking', 'UpdateBooking', 'AddBooking', 'CancelBooking'}:
        raise ValueError('Unsupported procedure')
    conn = connect()
    try:
        cur = conn.cursor(dictionary=True)
        cur.callproc(name, args)
        results = []
        for result in cur.stored_results():
            results.extend(result.fetchall())
        conn.commit()
        return results
    except Exception:
        conn.rollback()
        raise
    finally:
        conn.close()


if __name__ == '__main__':
    print('Largest active party:', call_procedure('GetMaxQuantity'))
    # Example: call_procedure('AddBooking', (1, 3, '2026-06-20', '19:00:00', 3))
