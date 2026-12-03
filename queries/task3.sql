UPDATE Plot
SET annualRentPence = ROUND(annualRentPence * 1.04)
WHERE siteId IN (
    SELECT siteId
    FROM Site
    WHERE hasWater = TRUE
);

