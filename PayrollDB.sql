USE PayrollDB;
GO

/* =========================================
   DROP OLD OBJECTS
========================================= */

DROP TABLE IF EXISTS PayrollDetails;
DROP TABLE IF EXISTS Attendance;
DROP TABLE IF EXISTS PayrollRuns;
DROP TABLE IF EXISTS Employees;
DROP TABLE IF EXISTS Departments;
GO

/* =========================================
   DEPARTMENTS
========================================= */

CREATE TABLE Departments
(
    DepartmentId INT IDENTITY(1,1) PRIMARY KEY,
    DepartmentName NVARCHAR(100) NOT NULL
);
GO

/* =========================================
   EMPLOYEES
========================================= */

CREATE TABLE Employees
(
    EmployeeId INT IDENTITY(1,1) PRIMARY KEY,
    EmployeeCode NVARCHAR(20) NOT NULL UNIQUE,
    FullName NVARCHAR(150) NOT NULL,
    DepartmentId INT NOT NULL,
    BasicSalary DECIMAL(18,2) NOT NULL,

    CONSTRAINT FK_Employees_Department
    FOREIGN KEY (DepartmentId)
    REFERENCES Departments(DepartmentId)
);
GO

/* =========================================
   ATTENDANCE
========================================= */

CREATE TABLE Attendance
(
    AttendanceId INT IDENTITY(1,1) PRIMARY KEY,
    EmployeeId INT NOT NULL,
    [Month] INT NOT NULL,
    [Year] INT NOT NULL,
    WorkingDays INT NOT NULL,
    DaysPresent INT NOT NULL,

    CONSTRAINT FK_Attendance_Employee
    FOREIGN KEY (EmployeeId)
    REFERENCES Employees(EmployeeId)
);
GO

/* =========================================
   PAYROLL RUNS
========================================= */

CREATE TABLE PayrollRuns
(
    PayrollRunId INT IDENTITY(1,1) PRIMARY KEY,
    PayrollMonth INT NOT NULL,
    PayrollYear INT NOT NULL,
    RunDate DATETIME NOT NULL DEFAULT GETDATE(),
    IsFinalized BIT NOT NULL DEFAULT 1
);
GO

/* =========================================
   PAYROLL DETAILS
========================================= */

CREATE TABLE PayrollDetails
(
    PayrollDetailId INT IDENTITY(1,1) PRIMARY KEY,

    PayrollRunId INT NOT NULL,
    EmployeeId INT NOT NULL,

    BasicSalary DECIMAL(18,2) NOT NULL,
    WorkingDays INT NOT NULL,
    DaysPresent INT NOT NULL,

    GrossPay DECIMAL(18,2) NOT NULL,
    PFDeduction DECIMAL(18,2) NOT NULL,
    ProfessionalTax DECIMAL(18,2) NOT NULL,
    NetPay DECIMAL(18,2) NOT NULL,

    CONSTRAINT FK_PayrollDetails_Run
        FOREIGN KEY (PayrollRunId)
        REFERENCES PayrollRuns(PayrollRunId),

    CONSTRAINT FK_PayrollDetails_Employee
        FOREIGN KEY (EmployeeId)
        REFERENCES Employees(EmployeeId)
);
GO

/* =========================================
   SEED DATA
========================================= */

INSERT INTO Departments (DepartmentName)
VALUES
('HR'),
('IT');
GO

INSERT INTO Employees
(
    EmployeeCode,
    FullName,
    DepartmentId,
    BasicSalary
)
VALUES
('EMP001','Ravi Sharma',1,30000),
('EMP002','Amit Patel',1,35000),
('EMP003','Neha Singh',2,40000),
('EMP004','Priya Verma',2,45000),
('EMP005','Karan Gupta',2,50000);
GO

INSERT INTO Attendance
(
    EmployeeId,
    [Month],
    [Year],
    WorkingDays,
    DaysPresent
)
VALUES
(1,6,2026,26,24),
(2,6,2026,26,26),
(3,6,2026,26,25),
(4,6,2026,26,23),
(5,6,2026,26,22);
GO

/* =========================================
   RUN PAYROLL
========================================= */

CREATE OR ALTER PROCEDURE usp_RunPayroll
(
    @Month INT,
    @Year INT
)
AS
BEGIN

    SET NOCOUNT ON;

    IF EXISTS
    (
        SELECT 1
        FROM PayrollRuns
        WHERE PayrollMonth = @Month
        AND PayrollYear = @Year
    )
    BEGIN
        RAISERROR('Payroll already exists for this month and year.',16,1);
        RETURN;
    END

    INSERT INTO PayrollRuns
    (
        PayrollMonth,
        PayrollYear
    )
    VALUES
    (
        @Month,
        @Year
    );

    DECLARE @RunId INT;

    SET @RunId = SCOPE_IDENTITY();

    INSERT INTO PayrollDetails
    (
        PayrollRunId,
        EmployeeId,
        BasicSalary,
        WorkingDays,
        DaysPresent,
        GrossPay,
        PFDeduction,
        ProfessionalTax,
        NetPay
    )
    SELECT
        @RunId,
        E.EmployeeId,
        E.BasicSalary,
        A.WorkingDays,
        A.DaysPresent,

        ROUND(
            (E.BasicSalary / A.WorkingDays) * A.DaysPresent,
            2
        ),

        ROUND(E.BasicSalary * 0.12, 2),

        200,

        ROUND(
            ((E.BasicSalary / A.WorkingDays) * A.DaysPresent)
            - (E.BasicSalary * 0.12)
            - 200,
            2
        )

    FROM Employees E
    INNER JOIN Attendance A
        ON E.EmployeeId = A.EmployeeId

    WHERE
        A.[Month] = @Month
        AND A.[Year] = @Year;

END;
GO

/* =========================================
   GET PAYROLL BY MONTH & YEAR
========================================= */

CREATE OR ALTER PROCEDURE usp_GetPayrollByMonthYear
(
    @Month INT,
    @Year INT
)
AS
BEGIN

    SET NOCOUNT ON;

    SELECT
        PD.EmployeeId,
        E.FullName AS Name,
        PD.BasicSalary,
        PD.WorkingDays,
        PD.DaysPresent,
        PD.GrossPay,
        PD.PFDeduction,
        PD.ProfessionalTax,
        PD.NetPay,
        PR.PayrollRunId
    FROM PayrollDetails PD
    INNER JOIN Employees E
        ON PD.EmployeeId = E.EmployeeId
    INNER JOIN PayrollRuns PR
        ON PD.PayrollRunId = PR.PayrollRunId
    WHERE
        PR.PayrollMonth = @Month
        AND PR.PayrollYear = @Year
    ORDER BY E.FullName;

END;
GO

/* =========================================
   GET PAYSLIP
========================================= */

CREATE OR ALTER PROCEDURE usp_GetPayslip
(
    @RunId INT,
    @EmployeeId INT
)
AS
BEGIN

    SET NOCOUNT ON;

    SELECT
        PR.PayrollRunId,
        PR.PayrollMonth,
        PR.PayrollYear,
        E.EmployeeId,
        E.EmployeeCode,
        E.FullName,
        D.DepartmentName,
        PD.BasicSalary,
        PD.WorkingDays,
        PD.DaysPresent,
        PD.GrossPay,
        PD.PFDeduction,
        PD.ProfessionalTax,
        PD.NetPay
    FROM PayrollDetails PD
    INNER JOIN PayrollRuns PR
        ON PD.PayrollRunId = PR.PayrollRunId
    INNER JOIN Employees E
        ON PD.EmployeeId = E.EmployeeId
    INNER JOIN Departments D
        ON E.DepartmentId = D.DepartmentId
    WHERE
        PD.PayrollRunId = @RunId
        AND PD.EmployeeId = @EmployeeId;

END;
GO

/* =========================================
   TEST
========================================= */

EXEC usp_RunPayroll
    @Month = 6,
    @Year = 2026;
GO

EXEC usp_GetPayrollByMonthYear
    @Month = 6,
    @Year = 2026;
GO

SELECT * FROM PayrollRuns;
SELECT * FROM PayrollDetails;