-- ############################################################################
-- ###  G6031 Databases: Coursework 2026-27                                 ###
-- ###  Answer file                                                         ###
-- ############################################################################
--
-- How to use this file
--   * Put each answer between the two marker lines of its task, replacing
--     the line that says "-- Write your Task n answer here".
--   * Give exactly ONE SQL statement per task, ending with a semicolon.
--   * Do NOT change, move or delete any of the marker lines
--     (the lines starting  -- <<<  or ending  >>> ). They drive the testing.
--   * Do NOT include cwk_setup.sql, waitinglist_data.sql, test data or any
--     other statements. Leave the space empty if you cannot answer a task.
--   * You MAY add your own comments (lines starting with --) inside a task.
--   * Before submitting, rename this file to include your candidate number,
--     for example 234567_cwk_answers.sql.
--
-- The next line turns off safe-update mode for your session to stop HeidiSQL
-- asking for confirmation after some statements. Leave it in place.
SET SQL_SAFE_UPDATES = 0;

-- ############################################################################
-- ####  PART A: TABLE DEFINITION AND CHANGES (24 marks)                   ####
-- ############################################################################

-- ############################################################################
-- ###  TASK 1   (10 marks)   Create the WaitingList table                  ###
-- ################## INSERT YOUR TASK 1 CODE BELOW THIS LINE ############# >>>

-- Write your Task 1 answer here (you can overwrite this comment line)

CREATE TABLE WaitingList (
    gardenerId SMALLINT UNSIGNED NOT NULL,
    siteId TINYINT UNSIGNED NOT NULL,
    addedAt DATETIME NOT NULL,
    preferredSize ENUM('half', 'full', 'either')
        NOT NULL DEFAULT 'either',
    notes VARCHAR(200),

    PRIMARY KEY (gardenerId, siteId),

    CONSTRAINT fk_wl_gardener
        FOREIGN KEY (gardenerId)
        REFERENCES Gardener (gardenerId)
        ON DELETE CASCADE,

    CONSTRAINT fk_wl_site
        FOREIGN KEY (siteId)
        REFERENCES Site (siteId)
        ON DELETE RESTRICT
);

-- <<< ######################## END OF TASK 1 CODE ############################
-- ###  TASK 2   (4 marks)   Add a concession column                        ###
-- ################## INSERT YOUR TASK 2 CODE BELOW THIS LINE ############# >>>

-- Write your Task 2 answer here (you can overwrite this comment line)

ALTER TABLE Gardener
ADD COLUMN concession ENUM('none', 'senior', 'student')
NOT NULL DEFAULT 'none';

-- <<< ######################## END OF TASK 2 CODE ############################
-- ###  TASK 3   (5 marks)   Raise rents at sites with water                ###
-- ################## INSERT YOUR TASK 3 CODE BELOW THIS LINE ############# >>>

-- Write your Task 3 answer here (you can overwrite this comment line)

UPDATE Plot
SET annualRentPence = ROUND(annualRentPence * 1.04)
WHERE siteId IN (
    SELECT siteId
    FROM Site
    WHERE hasWater = TRUE
);

-- <<< ######################## END OF TASK 3 CODE ############################
-- ###  TASK 4   (5 marks)   Remove waiting-list entries no longer needed   ###
-- ################## INSERT YOUR TASK 4 CODE BELOW THIS LINE ############# >>>

-- Write your Task 4 answer here (you can overwrite this comment line)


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
-- <<< ######################## END OF TASK 4 CODE ############################
-- ####  PART B: QUERIES (76 marks)                                        ####
-- ############################################################################

-- ############################################################################
-- ###  TASK 5   (6 marks)   Available plots                                ###
-- ################## INSERT YOUR TASK 5 CODE BELOW THIS LINE ############# >>>

-- Write your Task 5 answer here (you can overwrite this comment line)

SELECT
    Site.siteName AS siteName,
    Plot.plotCode AS plotCode,
    Plot.sizeSqm AS sizeSqm,
    ROUND(Plot.annualRentPence / 100, 2) AS rentPounds
FROM Plot
JOIN Site ON Plot.siteId = Site.siteId
WHERE Plot.status = 'available'
ORDER BY Site.siteName, Plot.annualRentPence, Plot.plotCode;

-- <<< ######################## END OF TASK 5 CODE ############################
-- ###  TASK 6   (7 marks)   Gardeners with no phone number                 ###
-- ################## INSERT YOUR TASK 6 CODE BELOW THIS LINE ############# >>>

-- Write your Task 6 answer here (you can overwrite this comment line)

SELECT
    CONCAT(lastName, ', ', LEFT(firstName, 1), '.') AS gardener,
    TIMESTAMPDIFF(YEAR, joinedOn, CURDATE()) AS yearsMember
FROM Gardener
WHERE phone IS NULL
ORDER BY lastName, firstName;
-- <<< ######################## END OF TASK 6 CODE ############################
-- ###  TASK 7   (7 marks)   Busy sites                                     ###
-- ################## INSERT YOUR TASK 7 CODE BELOW THIS LINE ############# >>>

-- Write your Task 7 answer here (you can overwrite this comment line)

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

-- <<< ######################## END OF TASK 7 CODE ############################
-- ###  TASK 8   (7 marks)   Available plots per site                       ###
-- ################## INSERT YOUR TASK 8 CODE BELOW THIS LINE ############# >>>

-- Write your Task 8 answer here (you can overwrite this comment line)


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

-- <<< ######################## END OF TASK 8 CODE ############################
-- ###  TASK 9   (7 marks)   Mentors                                        ###
-- ################## INSERT YOUR TASK 9 CODE BELOW THIS LINE ############# >>>

-- Write your Task 9 answer here (you can overwrite this comment line)

SELECT
    CONCAT(G.firstName, ' ', G.lastName) AS gardener,
    COALESCE(
        CONCAT(M.firstName, ' ', M.lastName),
        'none'
    ) AS mentor
FROM Gardener G
LEFT JOIN Gardener M ON G.mentorId = M.gardenerId
ORDER BY G.lastName, G.firstName;

-- <<< ######################## END OF TASK 9 CODE ############################
-- ###  TASK 10   (7 marks)   Waiting, but never a tenant                   ###
-- ################## INSERT YOUR TASK 10 CODE BELOW THIS LINE ############ >>>

-- Write your Task 10 answer here (you can overwrite this comment line)
SELECT DISTINCT
    G.email AS email
FROM Gardener G
JOIN WaitingList W ON W.gardenerId = G.gardenerId
WHERE NOT EXISTS (
    SELECT 1
    FROM Tenancy T
    WHERE T.gardenerId = G.gardenerId
);


-- <<< ######################## END OF TASK 10 CODE ###########################
-- ###  TASK 11   (8 marks)   Large payments                                ###
-- ################## INSERT YOUR TASK 11 CODE BELOW THIS LINE ############ >>>

-- Write your Task 11 answer here (you can overwrite this comment line)
SELECT
    S.siteName AS siteName,
    P.plotCode AS plotCode,
    Pay.paidOn AS paidOn,
    ROUND(Pay.amountPence / 100, 2) AS amountPounds
FROM Payment Pay
JOIN Tenancy T ON T.tenancyId = Pay.tenancyId
JOIN Plot P ON P.plotId = T.plotId
JOIN Site S ON S.siteId = P.siteId
WHERE YEAR(Pay.paidOn) = YEAR(CURDATE())
  AND Pay.amountPence > (
      SELECT AVG(amountPence)
      FROM Payment
      WHERE YEAR(paidOn) = YEAR(CURDATE())
  )
ORDER BY Pay.amountPence DESC, Pay.paidOn, S.siteName, P.plotCode;
-- <<< ######################## END OF TASK 11 CODE ###########################
-- ###  TASK 12   (9 marks)   Plots last graded poor                        ###
-- ################## INSERT YOUR TASK 12 CODE BELOW THIS LINE ############ >>>

-- Write your Task 12 answer here (you can overwrite this comment line)
SELECT
    S.siteName AS siteName,
    P.plotCode AS plotCode,
    I.inspectedOn AS inspectedOn
FROM Inspection I
JOIN Plot P ON P.plotId = I.plotId
JOIN Site S ON S.siteId = P.siteId
WHERE I.grade = 'poor'
  AND I.inspectedOn = (
      SELECT MAX(I2.inspectedOn)
      FROM Inspection I2
      WHERE I2.plotId = I.plotId
  )
ORDER BY S.siteName, P.plotCode;


-- <<< ######################## END OF TASK 12 CODE ###########################
-- ###  TASK 13   (9 marks)   Waiting-list positions                        ###
-- ################## INSERT YOUR TASK 13 CODE BELOW THIS LINE ############ >>>

-- Write your Task 13 answer here (you can overwrite this comment line)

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
/* Affected rows: 0  Found rows: 9  Warnings: 0  Duration for 1 query: 0.016 sec. */

-- <<< ######################## END OF TASK 13 CODE ###########################
-- ###  TASK 14   (9 marks)   Most volunteer hours                          ###
-- ################## INSERT YOUR TASK 14 CODE BELOW THIS LINE ############ >>>

-- Write your Task 14 answer here (you can overwrite this comment line)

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

-- <<< ######################## END OF TASK 14 CODE ###########################
-- ###  END OF ANSWER FILE                                                  ###
-- ############################################################################
