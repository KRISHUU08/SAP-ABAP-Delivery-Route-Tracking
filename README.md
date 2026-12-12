# Delivery Route Tracking Report (SAP ABAP)

A classical ABAP report that tracks deliveries by date, route and status. It joins driver, route and delivery data, shows colour-coded results with a summary, and opens full delivery details on double-click.

## Business Problem

In my previous role as a Routing Coordinator at a home delivery company, driver, vehicle and delivery records were maintained in Excel. Finding "which deliveries are pending on a given route?" meant searching manually. This project solves the same problem in SAP: the data is stored in custom tables and a report filters and summarizes it in seconds.

## Features

- Selection screen with filters for **delivery date**, **route ID** and **status**
- **INNER JOIN** of three custom tables in one database call
- Status shown as text (Pending / Delivered / Failed) with **colour coding**
- **Summary** at the end: total, pending, delivered and failed counts
- **Interactive list:** double-click a delivery to see customer, address, driver name and phone, plus all deliveries of that driver
- Reusable **function module** that returns a driver's deliveries and count, and raises an exception for an unknown driver

## Data Model

| Table | Description | Fields |
|---|---|---|
| `ZDRIVER_KRISH` | Driver master | MANDT (key), DRIVER_ID (key), DRIVER_NAME, PHONE_NO, VEHICLE_NO |
| `ZROUTE_KRISH` | Route master | MANDT (key), ROUTE_ID (key), ROUTE_NAME, AREA |
| `ZDELIVERY_KRISH` | Deliveries | MANDT (key), DELIVERY_ID (key), DRIVER_ID, ROUTE_ID, DEL_DATE, CUSTOMER, ADDRESS, STATUS |

- `ZDELIVERY_KRISH-DRIVER_ID` has a **foreign key** to `ZDRIVER_KRISH`
- `ZDELIVERY_KRISH-ROUTE_ID` has a **foreign key** to `ZROUTE_KRISH`
- `STATUS` uses a **domain with fixed values**: P = Pending, D = Delivered, F = Failed
- `ZKK_TT_DELIVERY` is a **table type** (line type `ZDELIVERY_KRISH`) used by the function module
- Test data (5 drivers, 4 routes, 20 deliveries) was entered with a **Table Maintenance Generator** (SM30)

## Program Flow

```
Selection screen (date, route, status)
        |
        v
PERFORM get_data         -> INNER JOIN of 3 tables into internal table
PERFORM display_data     -> loop, status text, colours, HIDE
PERFORM display_summary  -> total / pending / delivered / failed
        |
        v
Double-click a row -> AT LINE-SELECTION
        -> SELECT SINGLE for customer, address, driver details
        -> CALL FUNCTION 'ZKK_GET_DRIVER_DELIVERIES'
        -> list of that driver's deliveries and count
```

## Function Module

`ZKK_GET_DRIVER_DELIVERIES`

| Direction | Parameter | Type |
|---|---|---|
| Import | `IV_DRIVER_ID` | `ZDRIVER_KRISH-DRIVER_ID` |
| Export | `EV_COUNT` | `I` |
| Export | `ET_DELIVERIES` | `ZKK_TT_DELIVERY` |
| Exception | `DRIVER_NOT_FOUND` | raised if the driver does not exist |

## ABAP Concepts Used

- ABAP Dictionary: tables, data elements, domain with fixed values, foreign keys, table type, Table Maintenance Generator
- Open SQL: `INNER JOIN`, `SELECT SINGLE`, `SELECT ... INTO TABLE`, `WHERE` with select-options
- Selection screen: `SELECT-OPTIONS`
- Internal tables, work areas, `LOOP`, `CASE`, `SORT`, `DESCRIBE TABLE`
- Classical report output: `WRITE`, `FORMAT COLOR`, `ULINE`
- Interactive reporting: `HIDE`, `AT LINE-SELECTION`
- Modularization: subroutines (`FORM` / `PERFORM`) and a function module with exception handling

## Sample Run

With the test data: **20 deliveries, 6 pending, 9 delivered, 5 failed.**

## Screenshots

| | |
|---|---|
| Driver table | ![Driver table](Screenshots/01_driver_table.png) |
| Route table | ![Route table](Screenshots/02_route_table.png) |
| Delivery table | ![Delivery table](Screenshots/03_delivery_table.png) |
| Foreign key | ![Foreign key](Screenshots/04_foreign_key.png) |
| Selection screen | ![Selection screen](Screenshots/06_selection_screen.png) |
| Report output | ![Output](Screenshots/05_output.png) |
| Delivery details on double-click | ![Details](Screenshots/07_detail.png) |
| Function module test | ![FM test](Screenshots/08_fm_test.png) |

## How to Run

1. Create the three tables and the table type `ZKK_TT_DELIVERY` in SE11 (see Data Model).
2. Create the function module `ZKK_GET_DRIVER_DELIVERIES` in SE37 and paste `function_module.abap`.
3. Create the report `ZK_DELIVERY_REPORT` in SE38 and paste `report.abap`.
4. Add test data in SM30, then run the report with F8.

## Possible Improvements

- Show the output in an ALV grid
- Validate the route ID on the selection screen (`AT SELECTION-SCREEN`)

## Author

Krish Kumar
