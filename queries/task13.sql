SELECT
    S.siteName AS siteName,
    CONCAT(G.firstName, ' ', G.lastName) AS gardener,
    W.addedAt AS addedAt,
    1 + (
        SELECT COUNT(*)
        FROM WaitingList W2
        WHERE W2.siteId = W.siteId
          AND (
              W2.addedAt < W.addedAt
              OR (
                  W2.addedAt = W.addedAt
                  AND W2.gardenerId < W.gardenerId
              )
          )
    ) AS queuePosition
FROM WaitingList W
JOIN Site S ON S.siteId = W.siteId
JOIN Gardener G ON G.gardenerId = W.gardenerId
ORDER BY S.siteName, queuePosition;