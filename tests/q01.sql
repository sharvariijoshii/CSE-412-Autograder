\pset format csv
\pset tuples_only on
\pset pager off
SELECT
s_name AS "SupplierName",
s_address AS "Address",
s_phone AS "Phone"
FROM supplier
WHERE s_acctbal < 0
ORDER BY s_acctbal ASC;