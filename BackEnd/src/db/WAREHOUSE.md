# Data Warehouse and Business Intelligence

`warehouse.sql` defines a small PostgreSQL star schema for read-only management BI.
The fact grain is one UTC calendar day, service, and order status. Dimensions are
date and service. The aggregate excludes personal identifiers.

For the academic project, populate the operational tables with fictional sample
records only. Manager BI labels the output as simulated; the commission rates are
illustrative and must not be used for real settlement.

## Initial setup and refresh

Apply `warehouse.sql` after the operational schema is installed. Refresh a date
range after operational order/payment updates, for example:

```sql
CALL analytics.refresh_order_daily(DATE '2026-01-01', CURRENT_DATE);
```

The procedure is idempotent for the selected date range. The backend scheduler
refreshes today and the previous 42 UTC days at startup and every hour while
the server is running, covering a 21-day current period and its previous-period comparison. The Manager endpoint reads `analytics.v_order_performance` and
supports day/week/month aggregation plus service and date filters.

## Metric rules

- Completed and paid orders require `COMPLETED`/`DELIVERED` and paid amount at
  least equal to the recorded order total.
- Commission base is the ride total for OJEK/MOBIL and `deliveryFare` for FOOD/
  DELIVERY. Food menu value is excluded.
- Commission and Driver gross earnings are rounded per order at 15% and 85%.
- This is BI reporting. It does not perform settlement or issue payouts.
- Dashboard data remains unavailable until the warehouse SQL is applied and the
  ETL procedure has populated the requested date range.
