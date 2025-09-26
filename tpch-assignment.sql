\pset format csv
\pset tuples_only on
\pset pager off

-- Q01
\COPY (
  SELECT s_name AS "SupplierName",
         s_address AS "Address",
         s_phone AS "Phone",
         s_acctbal AS "AccountBalance"
  FROM supplier
  WHERE s_acctbal < 0
  ORDER BY s_acctbal ASC
) TO '/Users/sharvarijoshi/Documents/tpch-tests/expected/q01.csv' CSV HEADER;

-- Q02
\COPY (
  SELECT DISTINCT s_nationkey AS "NationKey"
  FROM supplier
  WHERE s_acctbal > 5000
) TO '/Users/sharvarijoshi/Documents/tpch-tests/expected/q02.csv' CSV HEADER;

-- Q03
\COPY (
  SELECT ps_suppkey AS "SupplierKey",
         COUNT(DISTINCT ps_partkey) AS "NumParts"
  FROM partsupp
  GROUP BY ps_suppkey
  ORDER BY ps_suppkey
) TO '/Users/sharvarijoshi/Documents/tpch-tests/expected/q03.csv' CSV HEADER;

-- Q04
\COPY (
  SELECT COUNT(*) AS "NumPartsPriceGT2000"
  FROM part
  WHERE p_retailprice > 2000
) TO '/Users/sharvarijoshi/Documents/tpch-tests/expected/q04.csv' CSV HEADER;

-- Q05
\COPY (
  SELECT p_name AS "PartName"
  FROM part
  WHERE p_retailprice = (SELECT MAX(p_retailprice) FROM part)
  ORDER BY p_name
) TO '/Users/sharvarijoshi/Documents/tpch-tests/expected/q05.csv' CSV HEADER;

-- Q06
\COPY (
  SELECT DISTINCT s.s_address AS "SupplierAddress"
  FROM supplier s
  JOIN partsupp ps ON ps.ps_suppkey = s.s_suppkey
  JOIN part p      ON p.p_partkey = ps.ps_partkey
  WHERE p.p_name = 'goldenrod lavender spring chocolate lace'
  ORDER BY s.s_address
) TO '/Users/sharvarijoshi/Documents/tpch-tests/expected/q06.csv' CSV HEADER;

-- Q07
\COPY (
  SELECT n.n_name AS "NationName"
  FROM nation n
  JOIN region r ON r.r_regionkey = n.n_regionkey
  WHERE r.r_name = 'ASIA'
  ORDER BY n.n_name
) TO '/Users/sharvarijoshi/Documents/tpch-tests/expected/q07.csv' CSV HEADER;

-- Q08
\COPY (
  SELECT s.s_name AS "SupplierName",
         COUNT(DISTINCT ps.ps_partkey) AS "NumParts"
  FROM supplier s
  JOIN partsupp ps ON ps.ps_suppkey = s.s_suppkey
  WHERE s.s_acctbal < 0
  GROUP BY s.s_name
  ORDER BY "NumParts" DESC, "SupplierName"
) TO '/Users/sharvarijoshi/Documents/tpch-tests/expected/q08.csv' CSV HEADER;

-- Q09
\COPY (
  SELECT s.s_nationkey AS "SupplierNationKey",
         COUNT(*) AS "NumParts"
  FROM partsupp ps
  JOIN supplier s ON s.s_suppkey = ps.ps_suppkey
  GROUP BY s.s_nationkey
  ORDER BY "SupplierNationKey"
) TO '/Users/sharvarijoshi/Documents/tpch-tests/expected/q09.csv' CSV HEADER;

-- Q10
\COPY (
  SELECT s.s_nationkey AS "SupplierNationKey",
         COUNT(DISTINCT ps.ps_partkey) AS "NumParts"
  FROM partsupp ps
  JOIN supplier s ON s.s_suppkey = ps.ps_suppkey
  WHERE s.s_acctbal < 0
  GROUP BY s.s_nationkey
  ORDER BY "SupplierNationKey"
) TO '/Users/sharvarijoshi/Documents/tpch-tests/expected/q10.csv' CSV HEADER;

-- Q11
\COPY (
  SELECT s.s_name AS "SupplierName"
  FROM supplier s
  JOIN partsupp ps ON ps.ps_suppkey = s.s_suppkey
  GROUP BY s.s_name
  HAVING COUNT(DISTINCT ps.ps_partkey) >= 2
  ORDER BY s.s_name
) TO '/Users/sharvarijoshi/Documents/tpch-tests/expected/q11.csv' CSV HEADER;

-- Q12
\COPY (
  SELECT p.p_name AS "PartName"
  FROM part p
  JOIN partsupp ps ON ps.ps_partkey = p.p_partkey
  JOIN supplier s  ON s.s_suppkey   = ps.ps_suppkey
  GROUP BY p.p_name
  HAVING COUNT(DISTINCT s.s_nationkey) >= 2
  ORDER BY p.p_name
) TO '/Users/sharvarijoshi/Documents/tpch-tests/expected/q12.csv' CSV HEADER;

-- Q13
\COPY (
  WITH part_counts AS (
    SELECT s.s_suppkey, s.s_name, COUNT(DISTINCT ps.ps_partkey) AS cnt
    FROM supplier s
    JOIN partsupp ps ON ps.ps_suppkey = s.s_suppkey
    GROUP BY s.s_suppkey, s.s_name
  ),
  max_cnt AS (
    SELECT MAX(cnt) AS m FROM part_counts
  )
  SELECT pc.s_name AS "SupplierName"
  FROM part_counts pc
  JOIN max_cnt m ON pc.cnt = m.m
  ORDER BY pc.s_name
) TO '/Users/sharvarijoshi/Documents/tpch-tests/expected/q13.csv' CSV HEADER;

-- Q14
\COPY (
  WITH qty_by_nation AS (
    SELECT s.s_nationkey AS nationkey,
           SUM(ps.ps_availqty) AS total_availqty
    FROM part p
    JOIN partsupp ps ON ps.ps_partkey = p.p_partkey
    JOIN supplier s  ON s.s_suppkey   = ps.ps_suppkey
    WHERE p.p_name = 'blush thistle blue yellow saddle'
    GROUP BY s.s_nationkey
  ),
  max_qty AS (
    SELECT MAX(total_availqty) AS mx FROM qty_by_nation
  )
  SELECT qbn.nationkey AS "NationKey"
  FROM qty_by_nation qbn
  JOIN max_qty mq ON qbn.total_availqty = mq.mx
  ORDER BY qbn.nationkey
) TO '/Users/sharvarijoshi/Documents/tpch-tests/expected/q14.csv' CSV HEADER;

-- Q15
\COPY (
  WITH parts_n6 AS (
    SELECT DISTINCT ps.ps_partkey
    FROM partsupp ps
    JOIN supplier s ON s.s_suppkey = ps.ps_suppkey
    WHERE s.s_nationkey = 6
  ),
  parts_n12 AS (
    SELECT DISTINCT ps.ps_partkey
    FROM partsupp ps
    JOIN supplier s ON s.s_suppkey = ps.ps_suppkey
    WHERE s.s_nationkey = 12
  ),
  both_parts AS (
    SELECT ps_partkey FROM parts_n6
    INTERSECT
    SELECT ps_partkey FROM parts_n12
  )
  SELECT p.p_name AS "PartName"
  FROM both_parts bp
  JOIN part p ON p.p_partkey = bp.ps_partkey
  ORDER BY p.p_name
) TO '/Users/sharvarijoshi/Documents/tpch-tests/expected/q15.csv' CSV HEADER;

