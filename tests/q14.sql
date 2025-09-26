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