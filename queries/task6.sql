SELECT
    CONCAT(lastName, ', ', LEFT(firstName, 1), '.') AS gardener,
    TIMESTAMPDIFF(YEAR, joinedOn, CURDATE()) AS yearsMember
FROM Gardener
WHERE phone IS NULL
ORDER BY lastName, firstName;