SELECT
    CONCAT(G.firstName, ' ', G.lastName) AS gardener,
    COALESCE(
        CONCAT(M.firstName, ' ', M.lastName),
        'none'
    ) AS mentor
FROM Gardener G
LEFT JOIN Gardener M ON G.mentorId = M.gardenerId
ORDER BY G.lastName, G.firstName;