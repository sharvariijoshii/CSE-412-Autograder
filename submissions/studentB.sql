-- Problem 1 (wrong: no filter on acctbal < 0)
SELECT s_name, s_address, s_phone, s_acctbal
FROM supplier
ORDER BY s_acctbal ASC;

-- Problem 2 (correct, different alias)
SELECT DISTINCT s_nationkey AS "Nation"
FROM supplier
WHERE s_acctbal > 5000;

-- Problem 3 (correct, reordered columns)
SELECT COUNT(DISTINCT ps_partkey), ps_suppkey
FROM partsupp
GROUP BY ps_suppkey
ORDER BY ps_suppkey;

-- Problem 4 (wrong: flipped filter)
SELECT COUNT(*) 
FROM part
WHERE p_retailprice < 2000;

-- Problem 5 (correct, no ORDER BY — unordered allowed so OK)
SELECT p_name
FROM part
WHERE p_retailprice = (SELECT MAX(p_retailprice) FROM part);

-- Problem 6 (correct, missing ORDER BY — OK since golden has ORDER BY → enforced ordering → mismatch)
SELECT DISTINCT s.s_address
FROM supplier s
JOIN partsupp ps ON ps.ps_suppkey = s.s_suppkey
JOIN part p ON p.p_partkey = ps.ps_partkey
WHERE p.p_name = 'goldenrod lavender spring chocolate lace';

-- Problem 7 (wrong: forgot WHERE condition)
SELECT n.n_name
FROM nation n
JOIN region r ON r.r_regionkey = n.n_regionkey;

-- Problem 8 (correct, different alias names)
SELECT s.s_name AS "Supp", COUNT(DISTINCT ps.ps_partkey) AS "PartsCount"
FROM supplier s
JOIN partsupp ps ON ps.ps_suppkey = s.s_suppkey
WHERE s.s_acctbal < 0
GROUP BY s.s_name
ORDER BY "PartsCount" DESC, "Supp";

-- Problem 9 (correct, no alias, should still pass)
SELECT s.s_nationkey, COUNT(*)
FROM partsupp ps
JOIN supplier s ON s.s_suppkey = ps.ps_suppkey
GROUP BY s.s_nationkey
ORDER BY s.s_nationkey;

-- Problem 10 (wrong: missing filter on acctbal < 0)
SELECT s.s_nationkey, COUNT(DISTINCT ps.ps_partkey)
FROM partsupp ps
JOIN supplier s ON s.s_suppkey = ps.ps_suppkey
GROUP BY s.s_nationkey
ORDER BY s.s_nationkey;

-- Problem 11 (correct)
SELECT s.s_name
FROM supplier s
JOIN partsupp ps ON ps.ps_suppkey = s.s_suppkey
GROUP BY s.s_name
HAVING COUNT(DISTINCT ps.ps_partkey) >= 2
ORDER BY s.s_name;

-- Problem 12 (wrong: HAVING < 2 instead of >= 2)
SELECT p.p_name
FROM part p
JOIN partsupp ps ON ps.ps_partkey = p.p_partkey
JOIN supplier s  ON s.s_suppkey   = ps.ps_suppkey
GROUP BY p.p_name
HAVING COUNT(DISTINCT s.s_nationkey) < 2
ORDER BY p.p_name;

-- Problem 13 (correct, no ORDER BY — should mismatch since golden has ORDER BY)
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
JOIN max_cnt m ON pc.cnt = m.m;

-- Problem 14 (wrong: forgot WHERE filter on part name)
WITH qty_by_nation AS (
    SELECT s.s_nationkey, SUM(ps.ps_availqty)
    FROM part p
    JOIN partsupp ps ON ps.ps_partkey = p.p_partkey
    JOIN supplier s  ON s.s_suppkey   = ps.ps_suppkey
    GROUP BY s.s_nationkey
), max_qty AS (
    SELECT MAX(sum) FROM qty_by_nation
)
SELECT qbn.s_nationkey
FROM qty_by_nation qbn
JOIN max_qty mq ON qbn.sum = mq.max;

-- Problem 15 (wrong: using UNION instead of INTERSECT)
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
    UNION
    SELECT ps_partkey FROM parts_n12
)
SELECT p.p_name
FROM both_parts bp
JOIN part p ON p.p_partkey = bp.ps_partkey
ORDER BY p.p_name;
