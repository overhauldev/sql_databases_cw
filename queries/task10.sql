SELECT DISTINCT
    G.email AS email
FROM Gardener G
JOIN WaitingList W ON W.gardenerId = G.gardenerId
WHERE NOT EXISTS (
    SELECT 1
    FROM Tenancy T
    WHERE T.gardenerId = G.gardenerId
);