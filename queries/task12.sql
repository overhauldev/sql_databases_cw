SELECT
    S.siteName AS siteName,
    P.plotCode AS plotCode,
    I.inspectedOn AS inspectedOn
FROM Inspection I
JOIN Plot P ON P.plotId = I.plotId
JOIN Site S ON S.siteId = P.siteId
WHERE I.grade = 'poor'
  AND I.inspectedOn = (
      SELECT MAX(I2.inspectedOn)
      FROM Inspection I2
      WHERE I2.plotId = I.plotId
  )
ORDER BY S.siteName, P.plotCode;