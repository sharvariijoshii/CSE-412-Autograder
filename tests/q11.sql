SELECT s.s_name AS "SupplierName"
  FROM supplier s
  JOIN partsupp ps ON ps.ps_suppkey = s.s_suppkey
  GROUP BY s.s_name
  HAVING COUNT(DISTINCT ps.ps_partkey) >= 2
  ORDER BY s.s_name