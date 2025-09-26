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