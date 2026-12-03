SELECT
    Site.siteName AS siteName,
    COUNT(
        CASE
            WHEN Plot.status = 'available' THEN Plot.plotId
        END
    ) AS availablePlots
FROM Site
LEFT JOIN Plot ON Plot.siteId = Site.siteId
GROUP BY Site.siteId, Site.siteName
ORDER BY Site.siteName;

-- Why LEFT JOIN instead of JOIN?
-- JOIN would exclude sites with no matching plots.
-- LEFT JOIN keeps every site, even if it has no plots.