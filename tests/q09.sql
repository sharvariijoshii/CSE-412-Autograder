SELECT s.s_nationkey AS "SupplierNationKey",
         COUNT(*) AS "NumParts"
  FROM partsupp ps
  JOIN supplier s ON s.s_suppkey = ps.ps_suppkey
  GROUP BY s.s_nationkey
  ORDER BY "SupplierNationKey"