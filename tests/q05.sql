SELECT p_name AS "PartName"
  FROM part
  WHERE p_retailprice = (SELECT MAX(p_retailprice) FROM part)
  ORDER BY p_name