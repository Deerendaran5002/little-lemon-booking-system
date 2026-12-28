# Little Lemon booking and data analysis

## Contents
- `sql/little_lemon.sql`: MySQL 8 schema and all five required procedures.
- `python/booking_client.py`: Python client that calls the procedures with transaction rollback on failure.
- `data/little_lemon_orders.csv`: CSV export of the supplied workbook's Orders sheet (21,000 data rows).
- `reports/`: analysis notes and PNG report images.
- `ER_diagram.png`: booking database relationships.

## Run the booking database
1. In MySQL Workbench, open and run `sql/little_lemon.sql`.
2. Create a Python environment and install `mysql-connector-python`.
3. Set `MYSQL_HOST`, `MYSQL_USER`, `MYSQL_PASSWORD` and optionally `MYSQL_PORT` / `MYSQL_DATABASE`.
4. Run `python python/booking_client.py`. The example calls `GetMaxQuantity`; the other procedure signatures are visible in the SQL and commented example.

`ManageBooking(id)` returns a booking with customer and table details. `UpdateBooking(id,date,time,guests)` changes an active booking. `AddBooking(customer_id,table_id,date,time,guests)` creates a booking. `CancelBooking(id)` marks it cancelled, preserving its history. A unique table/date/time key prevents double booking. MySQL constraints and procedure checks enforce capacity.

## Tableau analysis
Connect Tableau to `data/little_lemon_orders.csv` (or load it into a MySQL `Orders` table) and use these worksheets:
- Sales by cuisine: `Cuisine Name` on rows, `SUM(Sales)` on columns.
- Orders by month: `Order Date` at month granularity, `COUNTD(Order ID)`.
- Sales by country: `Country` and `SUM(Sales)`, with a country map.
- Top menu items: `Course Name`, `SUM(Quantity)`; sort descending and filter to top 10.
- Key indicators: total sales, order count, and average order value.

Suggested dashboard: place the three key indicators across the top, monthly order trend below, and cuisine and country views side by side. Add date and country filters. Currency units are not specified in the source file, so label sales values as source units.

The supplied file is retained as a clean CSV data source, but a native Tableau `.twb/.twbx` workbook cannot be authored or validated in this environment. Open the CSV in Tableau and save the workbook there to complete that submission item.
