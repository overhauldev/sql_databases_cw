SELECT
    Site.siteName AS siteName,
    COUNT(*) AS activeTenancies
FROM Site
JOIN Plot ON Plot.siteId = Site.siteId
JOIN Tenancy ON Tenancy.plotId = Plot.plotId
WHERE Tenancy.startDate <= CURDATE()
  AND (Tenancy.endDate >= CURDATE()
       OR Tenancy.endDate IS NULL)
GROUP BY Site.siteId, Site.siteName
HAVING COUNT(*) >= 3;

