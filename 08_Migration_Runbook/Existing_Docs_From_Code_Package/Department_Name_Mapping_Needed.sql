USE TWG_Warehouses;
GO

/* Current dashboard can only show department codes because migrated data contains codes such as PCC, PN1, PNH1.
   To display full names, create and maintain this mapping table.
*/

IF OBJECT_ID(N'Master.DepartmentNameMapping', N'U') IS NULL
BEGIN
    CREATE TABLE Master.DepartmentNameMapping
    (
        DepartmentCode NVARCHAR(250) NOT NULL PRIMARY KEY,
        DepartmentDisplayName NVARCHAR(500) NOT NULL
    );
END
GO

/* Example only. Replace with real hospital department names. */
-- INSERT INTO Master.DepartmentNameMapping(DepartmentCode, DepartmentDisplayName)
-- VALUES
-- (N'PCC', N'Phòng Cấp Cứu'),
-- (N'PN1', N'Phòng Nội 1'),
-- (N'PNH1', N'Phòng Nội Hô Hấp 1');

SELECT * FROM Master.DepartmentNameMapping;
GO
