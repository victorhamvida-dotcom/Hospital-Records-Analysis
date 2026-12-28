Create Database Hospital_Records
--Step 1 — Check what exists (READ ONLY — does not change anything)
USE master;
GO

SELECT name, state_desc
FROM sys.databases
WHERE name IN ('Hospital_Records', 'hospital_db');



 -- Close connections to Hospital_Records (does NOT lose data)
USE master;
GO

ALTER DATABASE [Hospital_Records] SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
GO

-- Rename (does NOT lose data)

USE master;
GO

ALTER DATABASE [Hospital_Records] MODIFY NAME = [hospital_db];
GO

-- Back to normal mode
USE master;
GO

ALTER DATABASE [hospital_db] SET MULTI_USER;
GO

-- Verify
USE master;
GO

SELECT name, state_desc
FROM sys.databases
WHERE name IN ('Hospital_Records', 'hospital_db');
  
Select * FROM encounters;
Select * FROM organizations;
Select * FROM patients;
Select * FROM payers;
Select * FROM procedures;


--DUE TO IMPORTED FLAT FLE WIZARD, ID WAS SET TO ALLOW NULLS
ALTER TABLE dbo.patients ALTER COLUMN id NVARCHAR(100) NOT NULL;
ALTER TABLE dbo.payers ALTER COLUMN id NVARCHAR(100) NOT NULL;
ALTER TABLE dbo.encounters ALTER COLUMN id NVARCHAR(100) NOT NULL;



-- create relationships
ALTER TABLE dbo.patients
ADD CONSTRAINT PK_id_patients PRIMARY KEY (Id);

ALTER TABLE dbo.encounters
ADD CONSTRAINT FK_Patient_encounters
FOREIGN KEY (PATIENT) REFERENCES dbo.patients(id);
--
USE hospital_db;
GO

ALTER TABLE dbo.payers
ADD CONSTRAINT PK_id_payers PRIMARY KEY (id);
GO

ALTER TABLE dbo.encounters
ADD CONSTRAINT PK_id_encounters PRIMARY KEY (id);
GO
--
USE hospital_db;
GO

-- ENCOUNTER > PAYERS 
ALTER TABLE dbo.encounters
ADD CONSTRAINT FK_Payer_encounters
FOREIGN KEY (PAYER) REFERENCES dbo.payers(Id);
GO

-- PROCEDURES > ENCOUNTERS
ALTER TABLE dbo.procedures
ADD CONSTRAINT FK_Encounters_procedures
FOREIGN KEY (ENCOUNTER) REFERENCES dbo.encounters(Id);
GO

--PROCEDURES > PATIENTS
ALTER TABLE dbo.procedures
ADD CONSTRAINT FK_Patients_procedures
FOREIGN KEY (PATIENT) REFERENCES dbo.patients(Id);
GO



USE hospital_db;
GO
--SHOW ALL PRIMMARY KEYS
--PKs
SELECT
	t.name AS TableName,
	c.name AS ColumnName,
	kc.name AS ConstraintName
FROM sys.key_constraints kc
JOIN sys.tables t ON t.object_id = kc.parent_object_id
JOIN sys.index_columns ic ON ic.object_id = kc.parent_object_id AND ic.index_id = kc.unique_index_id
JOIN sys.columns c ON c.object_id = ic.object_id AND c.column_id = ic.column_id
WHERE kc.type = 'PK'
ORDER BY t.name;

--FKs
SELECT 
	fk.name AS ForeignKeyName,
	tp.name AS ParentTable,
	tr.name AS ReferencedTable
FROM sys.foreign_keys fk
JOIN sys.tables tp ON tp.object_id = fk.parent_object_id
JOIN sys.tables tr ON Tr.object_id = fk.referenced_object_id
ORDER BY fk.name;

------
USE hospital_db;
GO

-- Make organizations.Id NOT NULL first (in case it's nullable)
ALTER TABLE dbo.organizations ALTER COLUMN Id NVARCHAR(100) NOT NULL;
GO

-- PK on organizations
ALTER TABLE dbo.organizations
ADD CONSTRAINT PK_id_organizations PRIMARY KEY (Id);
GO

-- FK: encounters.ORGANIZATION -> organizations.Id
ALTER TABLE dbo.encounters
ADD CONSTRAINT FK_Organization_encounters
FOREIGN KEY (ORGANIZATION) REFERENCES dbo.organizations(Id);
GO

----- quick check
----- Because there is only 1 organization in the table, the FK will fail if any encounters.ORGANIZATION value doesn't match that one organization's Id.
SELECT 
    COUNT(*) AS EncountersWithOtherOrg
FROM dbo.encounters e
WHERE e.ORGANIZATION IS NOT NULL
  AND NOT EXISTS (
      SELECT 1 FROM dbo.organizations o WHERE o.Id = e.ORGANIZATION
  );
-----
--DATA QUALITY CHECKS 
-- DUPLICATES IN PATIENTS
USE hospital_db;
GO
SELECT COUNT(*) AS TotalRows FROM dbo.patients;
SELECT COUNT(*) AS DistinctRows FROM (SELECT DISTINCT * FROM dbo.patients) d;

--- patients missing demographics
SELECT
	SUM(CASE WHEN BIRTHDATE IS NULL THEN 1 ELSE 0 END) AS Missing_BirthDate,
	SUM(CASE WHEN GENDER    IS NULL THEN 1 ELSE 0 END) AS Missing_Gender,
    SUM(CASE WHEN RACE      IS NULL THEN 1 ELSE 0 END) AS Missing_Race,
    SUM(CASE WHEN ETHNICITY IS NULL THEN 1 ELSE 0 END) AS Missing_Ethnicity
FROM dbo.patients;

--- MISSING FIELD IN ENCOUNTERS
SELECT
    SUM(CASE WHEN START   IS NULL THEN 1 ELSE 0 END) AS Missing_start,
    SUM(CASE WHEN STOP    IS NULL THEN 1 ELSE 0 END) AS Missing_stop,
    SUM(CASE WHEN PAYER   IS NULL THEN 1 ELSE 0 END) AS Missing_payer,
    SUM(CASE WHEN PATIENT IS NULL THEN 1 ELSE 0 END) AS Missing_patient
FROM dbo.encounters;

--- MISSING  FIELD IN PROCEDURES 
SELECT
    SUM(CASE WHEN START       IS NULL THEN 1 ELSE 0 END) AS Missing_start,
    SUM(CASE WHEN STOP        IS NULL THEN 1 ELSE 0 END) AS Missing_stop,
    SUM(CASE WHEN CODE        IS NULL THEN 1 ELSE 0 END) AS Missing_code,
    SUM(CASE WHEN DESCRIPTION IS NULL THEN 1 ELSE 0 END) AS Missing_description
FROM dbo.procedures;

--- MISSING FIELD IN PAYERS 
SELECT 
    COUNT(*) AS PayerCount,
    SUM(CASE WHEN NAME IS NULL THEN 1 ELSE 0 END) AS Missing_Name
FROM dbo.payers;

-------CHECKING FOR OUTLIERS
-- Negative costs in encounters
USE hospital_db;
GO

SELECT COUNT(*) AS Negative_Base_Encounter_Cost 
FROM dbo.encounters 
WHERE BASE_ENCOUNTER_COST < 0;

SELECT COUNT(*) AS Negative_Total_Claim_Cost 
FROM dbo.encounters 
WHERE TOTAL_CLAIM_COST < 0;

-- Impossible coverage (payer paid more than total claim)
SELECT COUNT(*) AS Possible_Error
FROM dbo.encounters
WHERE PAYER_COVERAGE > TOTAL_CLAIM_COST;
-- Negative procedure costs
SELECT COUNT(*) AS Negative_Base_Cost
FROM dbo.procedures
WHERE BASE_COST < 0;

--- CONCISTENCY CHECK 
--- Invalid encounter dates (STOP < START)
USE hospital_db;
GO

SELECT COUNT(*) AS Invalid_Date
FROM dbo.encounters
WHERE STOP < START;
--Death before birth (DEATHDATE < BIRTHDATE)
SELECT COUNT(*) AS Invalid_DeathDate
FROM dbo.patients
WHERE DEATHDATE IS NOT NULL
  AND DEATHDATE < BIRTHDATE;
-- Encounters after patient death
SELECT COUNT(*) AS Encounter_After_Death
FROM dbo.encounters e
JOIN dbo.patients p ON e.PATIENT = p.Id
WHERE p.DEATHDATE IS NOT NULL
  AND e.START > p.DEATHDATE;

--CHCEK
  USE hospital_db;
GO

SELECT * 
FROM dbo.encounters
WHERE STOP < START;
--- FEATURE ENGINEERING 
-- Patients_Age
USE hospital_db;
GO

ALTER TABLE dbo.encounters ADD Pateint_Age INT;
GO

EXEC sp_rename 'dbo.encounters.Pateint_Age', 'Patients_Age', 'COLUMN';
GO

UPDATE e
SET Patients_Age = DATEDIFF(YEAR, p.BIRTHDATE, e.START)
FROM dbo.encounters e
JOIN dbo.patients p ON e.PATIENT = p.Id;
GO

--- Encounter_Duration
USE hospital_db;
GO

ALTER TABLE dbo.encounters ADD Encounter_Duration INT;
GO

UPDATE dbo.encounters
SET Encounter_Duration = DATEDIFF(MINUTE, START, STOP);
GO

---Out_Of_Pocket_Cost
USE hospital_db;
GO

ALTER TABLE dbo.encounters ADD Out_Of_Pocket_Cost FLOAT;
GO

UPDATE dbo.encounters
SET Out_Of_Pocket_Cost = ROUND(TOTAL_CLAIM_COST - PAYER_COVERAGE, 2);
GO

-- Patient Demographic Analysis (Section I)
--- We analyse the 974 patients by:
--Age distribution & age groups
--Gender
--Race
--Ethnicity
--Marital status
--Geography (State / County / ZIP)
----Age distribution (as of 2022)
USE hospital_db;
GO

SELECT 
    DATEDIFF(YEAR, BIRTHDATE, '2022-12-31') AS Age,
    COUNT(*) AS PatientCount
FROM dbo.patients
WHERE BIRTHDATE IS NOT NULL
GROUP BY DATEDIFF(YEAR, BIRTHDATE, '2022-12-31')
ORDER BY Age;

--Age Group Categorisation
USE hospital_db;
GO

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


--Age Distribution by Year (from encounters)
-- This looks at average, youngest, and oldest patient age per year — using the encounters table.
USE hospital_db;
GO

SELECT
    YEAR(e.START) AS [Year],
    AVG(DATEDIFF(YEAR, p.BIRTHDATE, e.START)) AS AvgAge,
    MIN(DATEDIFF(YEAR, p.BIRTHDATE, e.START)) AS Youngest,
    MAX(DATEDIFF(YEAR, p.BIRTHDATE, e.START)) AS Oldest
FROM dbo.encounters e
JOIN dbo.patients p ON e.PATIENT = p.Id
GROUP BY YEAR(e.START)
ORDER BY [Year];

--Gender Distribution + %
USE hospital_db;
GO

SELECT GENDER, COUNT(*) AS PatientCount
FROM dbo.patients
WHERE GENDER IS NOT NULL
GROUP BY GENDER;

SELECT
    GENDER,
    COUNT(*) AS PatientCount,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM dbo.patients WHERE GENDER IS NOT NULL), 2) AS Percentage
FROM dbo.patients
WHERE GENDER IS NOT NULL
GROUP BY GENDER;


--Race Breakdown
USE hospital_db;
GO

SELECT
    RACE,
    COUNT(*) AS PatientCount,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM dbo.patients WHERE RACE IS NOT NULL), 2) AS Percentage
FROM dbo.patients
WHERE RACE IS NOT NULL
GROUP BY RACE
ORDER BY PatientCount DESC;

-- Ethnicity Breakdown
USE hospital_db;
GO

SELECT
    ETHNICITY,
    COUNT(*) AS PatientCount,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM dbo.patients WHERE ETHNICITY IS NOT NULL), 2) AS Percentage
FROM dbo.patients
WHERE ETHNICITY IS NOT NULL
GROUP BY ETHNICITY
ORDER BY PatientCount DESC;

--Marital Status
SELECT
    MARITAL,
    CASE WHEN MARITAL = 'M' THEN 'Married'
         WHEN MARITAL = 'S' THEN 'Single'
         ELSE 'Unknown' END AS Marital_Status,
    COUNT(*) AS PatientCount,
    ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM dbo.patients), 2) AS Percentage
FROM dbo.patients
GROUP BY MARITAL, CASE WHEN MARITAL = 'M' THEN 'Married' WHEN MARITAL = 'S' THEN 'Single' ELSE 'Unknown' END
ORDER BY PatientCount DESC;

--Geography (State / County / ZIP)
USE hospital_db;
GO

-- By State
SELECT STATE, COUNT(*) AS PatientCount
FROM dbo.patients
WHERE STATE IS NOT NULL
GROUP BY STATE
ORDER BY PatientCount DESC;

-- By County
SELECT COUNTY, COUNT(*) AS PatientCount
FROM dbo.patients
WHERE COUNTY IS NOT NULL
GROUP BY COUNTY
ORDER BY PatientCount DESC;

-- By ZIP
SELECT ZIP, COUNT(*) AS PatientCount
FROM dbo.patients
WHERE ZIP IS NOT NULL
GROUP BY ZIP
ORDER BY PatientCount DESC;




-- ENCOUNTER ANANLYSIS
--ENCOUNTER TREND BY YEAR
SELECT 
    YEAR(START) AS [Year],
    COUNT(*) AS Encounter_Count
FROM dbo.encounters
GROUP BY YEAR(START)
ORDER BY [Year];


--Monthly Trend (year + month)

SELECT
    YEAR(START) AS [Year],
    MONTH(START) AS [Month],
    COUNT(*) AS Encounter_Count
FROM dbo.encounters
GROUP BY YEAR(START), MONTH(START)
ORDER BY [Year], [Month];

--monthly breakdown
SELECT
    YEAR(START)  AS [Year],
    MONTH(START) AS [Month],
    COUNT(*)     AS Encounter_Count
FROM dbo.encounters
GROUP BY YEAR(START), MONTH(START)
ORDER BY [Year], [Month];


--Month-only trend (aggregated across all years)
SELECT
    MONTH(START) AS [Month],
    COUNT(*)     AS Encounter_Count
FROM dbo.encounters
GROUP BY MONTH(START)
ORDER BY [Month];

--Encounter Class Distribution + %

SELECT
    ENCOUNTERCLASS,
    COUNT(*) AS Total_Encounter,
    ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM dbo.encounters), 2) AS Perc_Contr
FROM dbo.encounters
GROUP BY ENCOUNTERCLASS
ORDER BY Total_Encounter DESC;

--Average Duration by Encounter Class
SELECT
    ENCOUNTERCLASS,
    AVG(DATEDIFF(HOUR, START, STOP)) AS Avg_Duration_Hours,
    AVG(DATEDIFF(DAY,  START, STOP)) AS Avg_Duration_Days,
    AVG(Encounter_Duration) / 60.0   AS Avg_Duration_Hours_FromFeature
FROM dbo.encounters
GROUP BY ENCOUNTERCLASS
ORDER BY Avg_Duration_Hours DESC;


--Top 10 Diagnoses by Frequency & Cost
SELECT TOP 10
    REASONDESCRIPTION,
    COUNT(*) AS Encounter_Count,
    ROUND(AVG(TOTAL_CLAIM_COST), 0) AS Avg_Cost,
    ROUND(SUM(TOTAL_CLAIM_COST), 0) AS Total_Cost
FROM dbo.encounters
WHERE REASONDESCRIPTION IS NOT NULL
GROUP BY REASONDESCRIPTION
ORDER BY Total_Cost DESC;

--Readmissions (within 30 days)
SELECT
    e1.PATIENT,
    COUNT(*) AS Readmission_Count
FROM dbo.encounters e1
JOIN dbo.encounters e2
  ON e1.PATIENT = e2.PATIENT
 AND e1.Id <> e2.Id
 AND e1.STOP IS NOT NULL
 AND DATEDIFF(DAY, e1.STOP, e2.START) BETWEEN 1 AND 30
GROUP BY e1.PATIENT
HAVING COUNT(*) > 1
ORDER BY Readmission_Count DESC;

--Encounter Cost Summary
SELECT
    ROUND(AVG(BASE_ENCOUNTER_COST), 0) AS Avg_Base_Cost,
    ROUND(AVG(TOTAL_CLAIM_COST),    0) AS Avg_Claim_Cost,
    ROUND(SUM(BASE_ENCOUNTER_COST), 0) AS Total_Base_Cost,
    ROUND(SUM(TOTAL_CLAIM_COST),    0) AS Total_Claim_Cost
FROM dbo.encounters;

--Coverage % by Payer
SELECT
    p.NAME AS Payer_Name,
    ROUND(AVG(100.0 * e.PAYER_COVERAGE / NULLIF(e.TOTAL_CLAIM_COST, 0)), 2) AS Avg_Coverage_Percent
FROM dbo.encounters e
JOIN dbo.payers p ON e.PAYER = p.Id
GROUP BY p.NAME
ORDER BY Avg_Coverage_Percent DESC;

--Insurance & Financial Analysis (Section G)
--Total Claim Cost by Payer


SELECT
    p.NAME AS Payer_Name,
    ROUND(SUM(e.TOTAL_CLAIM_COST), 2) AS Total_Claim_Cost,
    COUNT(e.Id) AS Encounter_Count,
    ROUND(AVG(e.TOTAL_CLAIM_COST), 2) AS Avg_Claim_Per_Encounter
FROM dbo.encounters e
JOIN dbo.payers p ON e.PAYER = p.Id
GROUP BY p.NAME
ORDER BY Total_Claim_Cost DESC;

--Payer Coverage Ratio + Out-of-Pocket Cost
SELECT
    p.NAME AS Payer_Name,
    ROUND(AVG(100.0 * e.PAYER_COVERAGE / NULLIF(e.TOTAL_CLAIM_COST, 0)), 2) AS Avg_Coverage_Percentage,
    ROUND(AVG(e.TOTAL_CLAIM_COST - e.PAYER_COVERAGE), 2) AS Avg_Out_Of_Pocket_Cost
FROM dbo.encounters e
JOIN dbo.payers p ON e.PAYER = p.Id
GROUP BY p.NAME
ORDER BY Avg_Coverage_Percentage DESC;


--Out-of-Pocket by Age Group
SELECT
    CASE
        WHEN DATEDIFF(YEAR, p.BIRTHDATE, e.START) < 18 THEN '0-17'
        WHEN DATEDIFF(YEAR, p.BIRTHDATE, e.START) BETWEEN 18 AND 34 THEN '18-34'
        WHEN DATEDIFF(YEAR, p.BIRTHDATE, e.START) BETWEEN 34 AND 54 THEN '34-54'
        WHEN DATEDIFF(YEAR, p.BIRTHDATE, e.START) BETWEEN 54 AND 74 THEN '54-74'
        ELSE '75+'
    END AS Age_Group,
    ROUND(AVG(e.TOTAL_CLAIM_COST - e.PAYER_COVERAGE), 2) AS Avg_Out_Of_Pocket_Cost,
    ROUND(AVG(100.0 * e.PAYER_COVERAGE / NULLIF(e.TOTAL_CLAIM_COST, 0)), 2) AS Avg_Coverage_Percentage,
    COUNT(*) AS Encounter_Count
FROM dbo.encounters e
JOIN dbo.patients p ON e.PATIENT = p.Id
GROUP BY
    CASE
        WHEN DATEDIFF(YEAR, p.BIRTHDATE, e.START) < 18 THEN '0-17'
        WHEN DATEDIFF(YEAR, p.BIRTHDATE, e.START) BETWEEN 18 AND 34 THEN '18-34'
        WHEN DATEDIFF(YEAR, p.BIRTHDATE, e.START) BETWEEN 34 AND 54 THEN '34-54'
        WHEN DATEDIFF(YEAR, p.BIRTHDATE, e.START) BETWEEN 54 AND 74 THEN '54-74'
        ELSE '75+'
    END
ORDER BY Age_Group;
--Out-of-Pocket by Gender
SELECT
    p.GENDER,
    ROUND(AVG(e.TOTAL_CLAIM_COST - e.PAYER_COVERAGE), 2) AS Avg_Out_Of_Pocket_Cost,
    ROUND(AVG(100.0 * e.PAYER_COVERAGE / NULLIF(e.TOTAL_CLAIM_COST, 0)), 2) AS Avg_Coverage_Percentage,
    COUNT(*) AS Encounter_Count
FROM dbo.encounters e
JOIN dbo.patients p ON e.PATIENT = p.Id
WHERE p.GENDER IS NOT NULL
GROUP BY p.GENDER
ORDER BY Avg_Out_Of_Pocket_Cost;



--Uncovered Cost Trend Over Time

SELECT
    YEAR(e.START) AS [Year],
    ROUND(AVG(e.TOTAL_CLAIM_COST - e.PAYER_COVERAGE), 2) AS Avg_Out_Of_Pocket_Cost,
    ROUND(AVG(100.0 * e.PAYER_COVERAGE / NULLIF(e.TOTAL_CLAIM_COST, 0)), 2) AS Avg_Coverage_Percentage
FROM dbo.encounters e
WHERE e.TOTAL_CLAIM_COST IS NOT NULL
GROUP BY YEAR(e.START)
ORDER BY [Year];

--Most Common Procedures
SELECT
    DESCRIPTION AS Procedure_Name,
    COUNT(*) AS Procedure_Count
FROM dbo.procedures
GROUP BY DESCRIPTION
ORDER BY Procedure_Count DESC;

--Most Expensive Procedures (by Avg Cost)
SELECT
    DESCRIPTION AS Procedure_Name,
    AVG(BASE_COST) AS Avg_Procedure_Cost,
    COUNT(*) AS Procedure_Count
FROM dbo.procedures
WHERE BASE_COST IS NOT NULL
GROUP BY DESCRIPTION
HAVING COUNT(*) > 5
ORDER BY Avg_Procedure_Cost DESC;

--Procedure Trend Over Time
SELECT
    YEAR(START) AS [Year],
    COUNT(*) AS Total_Procedure,
    AVG(BASE_COST) AS Avg_Procedure_Cost
FROM dbo.procedures
GROUP BY YEAR(START)
ORDER BY [Year];

--Procedure Reasons
SELECT
    REASONDESCRIPTION,
    COUNT(*) AS Procedure_Count,
    AVG(BASE_COST) AS Avg_Base_Cost
FROM dbo.procedures
WHERE REASONDESCRIPTION IS NOT NULL
GROUP BY REASONDESCRIPTION
ORDER BY Procedure_Count DESC;

--Procedures Linked to Encounter Class
SELECT
    e.ENCOUNTERCLASS,
    COUNT(*) AS Total_Procedures,
    AVG(pr.BASE_COST) AS Avg_Base_Cost
FROM dbo.procedures pr
JOIN dbo.encounters e ON pr.ENCOUNTER = e.Id
GROUP BY e.ENCOUNTERCLASS
ORDER BY Avg_Base_Cost DESC;

--Avg Procedures per Encounter Class
--Note: added 1.0 * to avoid integer-division truncation.
SELECT
    e.ENCOUNTERCLASS,
    1.0 * COUNT(*) / COUNT(DISTINCT e.Id) AS Avg_Procedures_Per_Encounter
FROM dbo.procedures pr
JOIN dbo.encounters e ON pr.ENCOUNTER = e.Id
GROUP BY e.ENCOUNTERCLASS
ORDER BY Avg_Procedures_Per_Encounter DESC;




Select * FROM encounters;
Select * FROM organizations;
Select * FROM patients;
Select * FROM payers;
Select * FROM procedures;


