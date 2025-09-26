SELECT s.s_name AS "SupplierName",
         COUNT(DISTINCT ps.ps_partkey) AS "NumParts"
  FROM supplier s
  JOIN partsupp ps ON ps.ps_suppkey = s.s_suppkey
  WHERE s.s_acctbal < 0
  GROUP BY s.s_name
  ORDER BY "NumParts" DESC, "SupplierName"