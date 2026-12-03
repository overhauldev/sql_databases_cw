SELECT
    S.siteName AS siteName,
    SUM(
        CASE
            WHEN A.gardenerId IS NOT NULL THEN WP.hours
            ELSE 0
        END
    ) AS totalHours
FROM Site S
-- We start with the Site table because we need to calculate a total for each site.
LEFT JOIN WorkParty WP    -- This connects each site to its work parties.
    ON WP.siteId = S.siteId
    AND WP.eventDate >= DATE_SUB(CURDATE(), INTERVAL 1 YEAR)
    AND WP.eventDate <= CURDATE()
LEFT JOIN Attendance A
    ON A.eventId = WP.eventId
GROUP BY S.siteId, S.siteName
HAVING totalHours = (
    SELECT MAX(siteHours)
    FROM (
        SELECT
            S2.siteId,
            SUM(
                CASE
                    WHEN A2.gardenerId IS NOT NULL THEN WP2.hours
                    ELSE 0
                END
            ) AS siteHours
        FROM Site S2
        LEFT JOIN WorkParty WP2
            ON WP2.siteId = S2.siteId
            AND WP2.eventDate >= DATE_SUB(CURDATE(), INTERVAL 1 YEAR)
            AND WP2.eventDate <= CURDATE()
        LEFT JOIN Attendance A2
            ON A2.eventId = WP2.eventId
        GROUP BY S2.siteId
    ) AS siteTotals
)
ORDER BY S.siteName;