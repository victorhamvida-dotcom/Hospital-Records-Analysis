--CHECKPOINT
USE hospital_db;
GO
CHECKPOINT;
GO


-- documentaion part
USE hospital_db;
GO

SELECT 
    COLUMN_NAME,
    DATA_TYPE,
    CHARACTER_MAXIMUM_LENGTH,
    NUMERIC_PRECISION,
    NUMERIC_SCALE,
    IS_NULLABLE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'encounters'
ORDER BY ORDINAL_POSITION;

USE hospital_db;
GO

SELECT 'patients'      AS TableName, COUNT(*) AS [Row_Count] FROM dbo.patients
UNION ALL SELECT 'encounters',    COUNT(*) FROM dbo.encounters
UNION ALL SELECT 'payers',        COUNT(*) FROM dbo.payers
UNION ALL SELECT 'procedures',    COUNT(*) FROM dbo.procedures
UNION ALL SELECT 'organizations', COUNT(*) FROM dbo.organizations;

SELECT 
    COUNT(*) AS EncounterCount,
    AVG(TOTAL_CLAIM_COST) AS AvgCost,
    SUM(TOTAL_CLAIM_COST) AS TotalCost
FROM dbo.encounters
WHERE REASONDESCRIPTION = 'Normal pregnancy';


USE hospital_db;
GO

-- 1. Duplicates: patients
SELECT COUNT(*) AS TotalRows FROM dbo.patients;
SELECT COUNT(*) AS DistinctRows FROM (SELECT DISTINCT * FROM dbo.patients) d;

-- 2. Missing values: patients
SELECT
    SUM(CASE WHEN BIRTHDATE IS NULL THEN 1 ELSE 0 END) AS Missing_BirthDate,
    SUM(CASE WHEN GENDER    IS NULL THEN 1 ELSE 0 END) AS Missing_Gender,
    SUM(CASE WHEN RACE      IS NULL THEN 1 ELSE 0 END) AS Missing_Race,
    SUM(CASE WHEN ETHNICITY IS NULL THEN 1 ELSE 0 END) AS Missing_Ethnicity
FROM dbo.patients;

-- 3. Missing values: encounters
SELECT
    SUM(CASE WHEN START   IS NULL THEN 1 ELSE 0 END) AS Missing_start,
    SUM(CASE WHEN STOP    IS NULL THEN 1 ELSE 0 END) AS Missing_stop,
    SUM(CASE WHEN PAYER   IS NULL THEN 1 ELSE 0 END) AS Missing_payer,
    SUM(CASE WHEN PATIENT IS NULL THEN 1 ELSE 0 END) AS Missing_patient
FROM dbo.encounters;

-- 4. Missing values: procedures
SELECT
    SUM(CASE WHEN START       IS NULL THEN 1 ELSE 0 END) AS Missing_start,
    SUM(CASE WHEN STOP        IS NULL THEN 1 ELSE 0 END) AS Missing_stop,
    SUM(CASE WHEN CODE        IS NULL THEN 1 ELSE 0 END) AS Missing_code,
    SUM(CASE WHEN DESCRIPTION IS NULL THEN 1 ELSE 0 END) AS Missing_description
FROM dbo.procedures;

-- 5. Outliers: costs
SELECT COUNT(*) AS Negative_Base_Encounter_Cost FROM dbo.encounters WHERE BASE_ENCOUNTER_COST < 0;
SELECT COUNT(*) AS Negative_Total_Claim_Cost    FROM dbo.encounters WHERE TOTAL_CLAIM_COST < 0;
SELECT COUNT(*) AS Possible_Error               FROM dbo.encounters WHERE PAYER_COVERAGE > TOTAL_CLAIM_COST;
SELECT COUNT(*) AS Negative_Base_Cost           FROM dbo.procedures WHERE BASE_COST < 0;

-- 6. Consistency: dates
SELECT COUNT(*) AS Invalid_Date  FROM dbo.encounters WHERE STOP < START;
SELECT COUNT(*) AS Invalid_Death FROM dbo.patients WHERE DEATHDATE IS NOT NULL AND DEATHDATE < BIRTHDATE;

USE hospital_db;
GO

-- Age groups
SELECT
    CASE
        WHEN DATEDIFF(YEAR, BIRTHDATE, '2022-12-31') < 18 THEN '0-17'
        WHEN DATEDIFF(YEAR, BIRTHDATE, '2022-12-31') BETWEEN 18 AND 34 THEN '18-34'
        WHEN DATEDIFF(YEAR, BIRTHDATE, '2022-12-31') BETWEEN 35 AND 49 THEN '35-49'
        WHEN DATEDIFF(YEAR, BIRTHDATE, '2022-12-31') BETWEEN 50 AND 64 THEN '50-64'
        ELSE '65+'
    END AS Age_Group,
    COUNT(*) AS PatientCount
FROM dbo.patients
WHERE BIRTHDATE IS NOT NULL
GROUP BY
    CASE
        WHEN DATEDIFF(YEAR, BIRTHDATE, '2022-12-31') < 18 THEN '0-17'
        WHEN DATEDIFF(YEAR, BIRTHDATE, '2022-12-31') BETWEEN 18 AND 34 THEN '18-34'
        WHEN DATEDIFF(YEAR, BIRTHDATE, '2022-12-31') BETWEEN 35 AND 49 THEN '35-49'
        WHEN DATEDIFF(YEAR, BIRTHDATE, '2022-12-31') BETWEEN 50 AND 64 THEN '50-64'
        ELSE '65+'
    END
ORDER BY Age_Group;

-- Gender
SELECT GENDER, COUNT(*) AS PatientCount
FROM dbo.patients WHERE GENDER IS NOT NULL GROUP BY GENDER;

-- Race
SELECT RACE, COUNT(*) AS PatientCount
FROM dbo.patients WHERE RACE IS NOT NULL GROUP BY RACE ORDER BY PatientCount DESC;

-- Ethnicity
SELECT ETHNICITY, COUNT(*) AS PatientCount
FROM dbo.patients WHERE ETHNICITY IS NOT NULL GROUP BY ETHNICITY ORDER BY PatientCount DESC;



USE hospital_db;
GO

-- Total claim cost by payer
SELECT
    p.NAME AS Payer_Name,
    ROUND(SUM(e.TOTAL_CLAIM_COST), 2) AS Total_Claim_Cost,
    COUNT(e.Id) AS Encounter_Count,
    ROUND(AVG(e.TOTAL_CLAIM_COST), 2) AS Avg_Claim_Per_Encounter
FROM dbo.encounters e
JOIN dbo.payers p ON e.PAYER = p.Id
GROUP BY p.NAME
ORDER BY Total_Claim_Cost DESC;

-- Coverage % + OOP by payer
SELECT
    p.NAME AS Payer_Name,
    ROUND(AVG(100.0 * e.PAYER_COVERAGE / NULLIF(e.TOTAL_CLAIM_COST, 0)), 2) AS Avg_Coverage_Percentage,
    ROUND(AVG(e.TOTAL_CLAIM_COST - e.PAYER_COVERAGE), 2) AS Avg_Out_Of_Pocket_Cost
FROM dbo.encounters e
JOIN dbo.payers p ON e.PAYER = p.Id
GROUP BY p.NAME
ORDER BY Avg_Coverage_Percentage DESC;


USE hospital_db;
GO

-- Top 10 procedures by count
SELECT TOP 10
    DESCRIPTION AS Procedure_Name,
    COUNT(*) AS Procedure_Count
FROM dbo.procedures
GROUP BY DESCRIPTION
ORDER BY Procedure_Count DESC;

-- Top 10 most expensive procedures (avg cost, count > 5)
SELECT TOP 10
    DESCRIPTION AS Procedure_Name,
    AVG(BASE_COST) AS Avg_Procedure_Cost,
    COUNT(*) AS Procedure_Count
FROM dbo.procedures
WHERE BASE_COST IS NOT NULL
GROUP BY DESCRIPTION
HAVING COUNT(*) > 5
ORDER BY Avg_Procedure_Cost DESC;