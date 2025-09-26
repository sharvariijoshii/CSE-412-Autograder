-- Problem 1
SELECT s_name AS "Name", s_address AS "Addr", s_phone AS "PhoneNum", s_acctbal AS "Balance"
FROM supplier
WHERE s_acctbal < 0
ORDER BY s_acctbal ASC;

-- Problem 2
SELECT DISTINCT s_nationkey
FROM supplier
WHERE s_acctbal > 5000;

-- Problem 3
SELECT ps_suppkey, COUNT(DISTINCT ps_partkey)
FROM partsupp
GROUP BY ps_suppkey
ORDER BY ps_suppkey;

-- Problem 4
SELECT COUNT(*) 
FROM part
WHERE p_retailprice > 2000;

-- Problem 5
SELECT p_name 
FROM part
WHERE p_retailprice = (SELECT MAX(p_retailprice) FROM part)
ORDER BY p_name;

-- Problem 6
SELECT DISTINCT s.s_address
FROM supplier s
JOIN partsupp ps ON ps.ps_suppkey = s.s_suppkey
JOIN part p ON p.p_partkey = ps.ps_partkey
WHERE p.p_name = 'goldenrod lavender spring chocolate lace';
-- Intentionally missing ORDER BY (unordered allowed test)

-- Problem 7
SELECT n.n_name
FROM nation n
JOIN region r ON r.r_regionkey = n.n_regionkey
WHERE r.r_name = 'ASIA';
-- Missing ORDER BY here (should mismatch, since golden has ORDER BY)

-- Problem 8
SELECT s.s_name, COUNT(DISTINCT ps.ps_partkey)
FROM supplier s
JOIN partsupp ps ON ps.ps_suppkey = s.s_suppkey
WHERE s.s_acctbal < 0
GROUP BY s.s_name
ORDER BY COUNT(DISTINCT ps.ps_partkey) DESC, s.s_name;

-- Problem 9
SELECT s.s_nationkey, COUNT(*)
FROM partsupp ps
JOIN supplier s ON s.s_suppkey = ps.ps_suppkey
GROUP BY s.s_nationkey
ORDER BY s.s_nationkey;

-- Problem 10
SELECT s.s_nationkey, COUNT(DISTINCT ps.ps_partkey)
FROM partsupp ps
JOIN supplier s ON s.s_suppkey = ps.ps_suppkey
WHERE s.s_acctbal < 0
GROUP BY s.s_nationkey
ORDER BY s.s_nationkey;

-- Problem 11
SELECT s.s_name
FROM supplier s
JOIN partsupp ps ON ps.ps_suppkey = s.s_suppkey
GROUP BY s.s_name
HAVING COUNT(DISTINCT ps.ps_partkey) >= 2
ORDER BY s.s_name;

-- Problem 12
SELECT p.p_name
FROM part p
JOIN partsupp ps ON ps.ps_partkey = p.p_partkey
JOIN supplier s  ON s.s_suppkey   = ps.ps_suppkey
GROUP BY p.p_name
HAVING COUNT(DISTINCT s.s_nationkey) >= 2;
-- Missing ORDER BY (unordered allowed test)

-- Problem 13
WITH part_counts AS (
    SELECT s.s_suppkey, s.s_name, COUNT(DISTINCT ps.ps_partkey) AS cnt
    FROM supplier s
    JOIN partsupp ps ON ps.ps_suppkey = s.s_suppkey
    GROUP BY s.s_suppkey, s.s_name
), max_cnt AS (
    SELECT MAX(cnt) AS m FROM part_counts
)
SELECT pc.s_name
FROM part_counts pc
JOIN max_cnt m ON pc.cnt = m.m
ORDER BY pc.s_name;

-- Problem 14
WITH qty_by_nation AS (
    SELECT s.s_nationkey, SUM(ps.ps_availqty)
    FROM part p
    JOIN partsupp ps ON ps.ps_partkey = p.p_partkey
    JOIN supplier s  ON s.s_suppkey   = ps.ps_suppkey
    WHERE p.p_name = 'blush thistle blue yellow saddle'
    GROUP BY s.s_nationkey
), max_qty AS (
    SELECT MAX(sum) FROM qty_by_nation
)
SELECT qbn.s_nationkey
FROM qty_by_nation qbn
JOIN max_qty mq ON qbn.sum = mq.max;

-- Problem 15
WITH parts_n6 AS (
    SELECT DISTINCT ps.ps_partkey
    FROM partsupp ps
    JOIN supplier s ON s.s_suppkey = ps.ps_suppkey
    WHERE s.s_nationkey = 6
), parts_n12 AS (
    SELECT DISTINCT ps.ps_partkey
    FROM partsupp ps
    JOIN supplier s ON s.s_suppkey = ps.ps_suppkey
    WHERE s.s_nationkey = 12
), both_parts AS (
    SELECT ps_partkey FROM parts_n6
    INTERSECT
    SELECT ps_partkey FROM parts_n12
)
SELECT p.p_name
FROM both_parts bp
JOIN part p ON p.p_partkey = bp.ps_partkey
ORDER BY p.p_name;
