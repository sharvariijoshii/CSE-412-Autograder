SELECT ps_suppkey AS "SupplierKey",
         COUNT(DISTINCT ps_partkey) AS "NumParts"
  FROM partsupp
  GROUP BY ps_suppkey
  ORDER BY ps_suppkey