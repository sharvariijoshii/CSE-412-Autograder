SELECT n.n_name AS "NationName"
  FROM nation n
  JOIN region r ON r.r_regionkey = n.n_regionkey
  WHERE r.r_name = 'ASIA'
  ORDER BY n.n_name