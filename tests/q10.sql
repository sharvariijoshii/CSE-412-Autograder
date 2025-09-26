SELECT s.s_nationkey AS "SupplierNationKey",
         COUNT(DISTINCT ps.ps_partkey) AS "NumParts"
  FROM partsupp ps
  JOIN supplier s ON s.s_suppkey = ps.ps_suppkey
  WHERE s.s_acctbal < 0
  GROUP BY s.s_nationkey
  ORDER BY "SupplierNationKey"