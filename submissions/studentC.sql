
-- Q01: Suppliers with negative account balance (ordered by balance asc)
SELECT s_name AS name, s_address AS address, s_phone AS phone
FROM supplier
WHERE s_acctbal < 0
ORDER BY s_acctbal ASC;


-- Q02: Distinct nation keys of suppliers with account balance > 5000
SELECT DISTINCT s_nationkey
FROM supplier
WHERE s_acctbal > 5000;

-- Q03: Number of DISTINCT parts supplied by each supplier
SELECT ps_suppkey AS "SupplierKey",
       COUNT(DISTINCT ps_partkey) AS "NumParts"
FROM partsupp
GROUP BY ps_suppkey;

-- Q04: Total number of parts with retail price > 2000
SELECT COUNT(*) AS count_parts_over_2000
FROM part
WHERE p_retailprice > 2000;

-- Q05: Name(s) of distinct part(s) with the HIGHEST retail price
SELECT p_name
FROM part
WHERE p_retailprice = (SELECT MAX(p_retailprice) FROM part);

-- Q06: Addresses of suppliers who supply part named 'goldenrod lavender spring chocolate lace'
SELECT DISTINCT s.s_address
FROM supplier s
JOIN partsupp ps ON ps.ps_suppkey = s.s_suppkey
JOIN part p ON p.p_partkey = ps.ps_partkey
WHERE p.p_name = 'goldenrod lavender spring chocolate lace';

-- Q07: Names of nations belonging to Region 'ASIA'
SELECT n.n_name
FROM nation n
JOIN region r ON r.r_regionkey = n.n_regionkey
WHERE r.r_name = 'ASIA';

-- Q08: For suppliers with s_acctbal < 0, count DISTINCT parts they supply
SELECT s.s_name AS "SupplierName",
       COUNT(DISTINCT ps.ps_partkey) AS "NumParts"
FROM supplier s
JOIN partsupp ps ON ps.ps_suppkey = s.s_suppkey
WHERE s.s_acctbal < 0
GROUP BY s.s_name;

-- Q09: Total number of DISTINCT parts supplied from each nation
SELECT s.s_nationkey AS "SupplierNationKey",
       COUNT(DISTINCT ps.ps_partkey) AS "NumParts"
FROM supplier s
JOIN partsupp ps ON ps.ps_suppkey = s.s_suppkey
GROUP BY s.s_nationkey
ORDER BY s.s_nationkey;

-- Q10: Total number of DISTINCT parts supplied by suppliers with s_acctbal < 0 from each nation
SELECT s.s_nationkey AS "SupplierNationKey",
       COUNT(DISTINCT ps.ps_partkey) AS "NumParts"
FROM supplier s
JOIN partsupp ps ON ps.ps_suppkey = s.s_suppkey
WHERE s.s_acctbal < 0
GROUP BY s.s_nationkey
ORDER BY s.s_nationkey;

-- Q11: Distinct supplier NAMES who have supplied at least two DISTINCT parts
SELECT s.s_name
FROM supplier s
JOIN partsupp ps ON ps.ps_suppkey = s.s_suppkey
GROUP BY s.s_name
HAVING COUNT(DISTINCT ps.ps_partkey) >= 2;

-- Q12: Distinct PART NAMES supplied by suppliers from at least TWO DISTINCT nations
SELECT p.p_name
FROM part p
JOIN partsupp ps ON ps.ps_partkey = p.p_partkey
JOIN supplier s ON s.s_suppkey = ps.ps_suppkey
GROUP BY p.p_partkey, p.p_name
HAVING COUNT(DISTINCT s.s_nationkey) >= 2;

-- Q13: Names of suppliers who supply the LARGEST number of DISTINCT parts
WITH counts AS (
  SELECT s.s_suppkey, s.s_name, COUNT(DISTINCT ps.ps_partkey) AS num_parts
  FROM supplier s
  JOIN partsupp ps ON ps.ps_suppkey = s.s_suppkey
  GROUP BY s.s_suppkey, s.s_name
),
max_c AS (
  SELECT MAX(num_parts) AS max_parts FROM counts
)
SELECT c.s_name
FROM counts c, max_c
WHERE c.num_parts = max_c.max_parts;

-- Q14: Nation key(s) where suppliers supply the HIGHEST TOTAL available quantity
WITH qty_by_nation AS (
  SELECT s.s_nationkey,
         SUM(ps.ps_availqty) AS total_qty
  FROM supplier s
  JOIN partsupp ps ON ps.ps_suppkey = s.s_suppkey
  JOIN part p ON p.p_partkey = ps.ps_partkey
  WHERE p.p_name = 'blush thistle blue yellow saddle'
  GROUP BY s.s_nationkey
),
mx AS (SELECT MAX(total_qty) AS m FROM qty_by_nation)
SELECT q.s_nationkey
FROM qty_by_nation q, mx
WHERE q.total_qty = mx.m;

-- Q15: Distinct PART NAMES supplied from BOTH nations 6 and 12
SELECT p.p_name
FROM part p
JOIN partsupp ps ON ps.ps_partkey = p.p_partkey
JOIN supplier s ON s.s_suppkey = ps.ps_suppkey
GROUP BY p.p_partkey, p.p_name
HAVING COUNT(DISTINCT CASE WHEN s.s_nationkey IN (6,12) THEN s.s_nationkey END) = 2;