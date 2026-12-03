DELETE FROM WaitingList
WHERE EXISTS (
    SELECT 1
    FROM Tenancy
    JOIN Plot ON Tenancy.plotId = Plot.plotId
    WHERE Tenancy.gardenerId = WaitingList.gardenerId
      AND Plot.siteId = WaitingList.siteId
      AND Tenancy.startDate <= CURDATE()
      AND (Tenancy.endDate >= CURDATE()
           OR Tenancy.endDate IS NULL)
);