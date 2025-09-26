SELECT p.p_name AS "PartName"
  FROM part p
  JOIN partsupp ps ON ps.ps_partkey = p.p_partkey
  JOIN supplier s  ON s.s_suppkey   = ps.ps_suppkey
  GROUP BY p.p_name
  HAVING COUNT(DISTINCT s.s_nationkey) >= 2
  ORDER BY p.p_name