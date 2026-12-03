SELECT
    Site.siteName AS siteName,
    Plot.plotCode AS plotCode,
    Plot.sizeSqm AS sizeSqm,
    ROUND(Plot.annualRentPence / 100, 2) AS rentPounds
FROM Plot
JOIN Site ON Plot.siteId = Site.siteId
WHERE Plot.status = 'available'
ORDER BY Site.siteName, Plot.annualRentPence, Plot.plotCode;