SELECT DISTINCT s.s_address AS "SupplierAddress"
  FROM supplier s
  JOIN partsupp ps ON ps.ps_suppkey = s.s_suppkey
  JOIN part p      ON p.p_partkey = ps.ps_partkey
  WHERE p.p_name = 'goldenrod lavender spring chocolate lace'
  ORDER BY s.s_address