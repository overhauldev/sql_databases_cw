SELECT
    S.siteName AS siteName,
    P.plotCode AS plotCode,
    Pay.paidOn AS paidOn,
    ROUND(Pay.amountPence / 100, 2) AS amountPounds
FROM Payment Pay
JOIN Tenancy T ON T.tenancyId = Pay.tenancyId
JOIN Plot P ON P.plotId = T.plotId
JOIN Site S ON S.siteId = P.siteId
WHERE YEAR(Pay.paidOn) = YEAR(CURDATE())
  AND Pay.amountPence > (
      SELECT AVG(amountPence)
      FROM Payment
      WHERE YEAR(paidOn) = YEAR(CURDATE())
  )
ORDER BY Pay.amountPence DESC, Pay.paidOn, S.siteName, P.plotCode;