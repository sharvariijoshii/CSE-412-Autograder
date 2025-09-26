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