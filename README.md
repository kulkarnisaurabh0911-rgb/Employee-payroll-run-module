===Employee Payroll Run Module===

//Introduction:

The objective was to build a simple payroll processing module that calculates employee salaries based on monthly attendance records. The solution includes database design, payroll calculation logic, REST APIs, and a basic frontend interface for HR users.
The application allows HR to select a month and year, run payroll for that period, and view the calculated payroll details for all employees.
________________________________________

//Technologies Used

Backend
•	ASP.NET Core Web API
•	C#
•	Entity Framework Core

Database
•	SQL Server
•	Stored Procedures

Frontend
•	HTML
•	CSS
•	JavaScript

Development Tools
•	Visual Studio 2022
•	SQL Server Management Studio (SSMS)

________________________________________

//Project Setup

1. Create Database

Open SQL Server Management Studio and create a database named:
CREATE DATABASE PayrollDB;

2. Run SQL Script-

Execute the SQL script provided with the project.

The script will:
•	Create all required tables
•	Create relationships and foreign keys
•	Insert sample employee and attendance data
•	Create the payroll stored procedure

3. Configure Connection String-

Update the connection string in appsettings.json.
Example:
{
  "ConnectionStrings": {
    "DefaultConnection": "Server=YOUR_SERVER_NAME;Database=PayrollDB;Trusted_Connection=True;TrustServerCertificate=True;"
  }
}

4. Run the Application-

Open the solution in Visual Studio.
Restore packages if required and run the application.
The API will start and Swagger will be available for testing the endpoints.
________________________________________
API Endpoints :

Run Payroll -
POST /api/payroll/run
Request:
{
  "month": 6,
  "year": 2026
}
Runs payroll calculation for the selected month and year.
________________________________________
Get Payroll Details -

GET /api/payroll/{month}/{year}
Returns payroll details for all employees for the selected payroll run.
________________________________________
Get Employee Payslip -

GET /api/payroll/{runId}/slip/{employeeId}
Returns payroll details for a specific employee.
________________________________________
Payroll Calculation Logic:

The following business rules were implemented:
Gross Pay
(Basic Salary / Working Days) × Days Present
PF Deduction
12% of Basic Salary
Professional Tax
₹200 per month
Net Pay
Gross Pay − PF Deduction − Professional Tax
________________________________________

Database Design

The following tables were created:
Departments-
Stores department information.

Employees-
Stores employee master data and salary information.

Attendance-
Stores monthly attendance records for employees.

PayrollRuns-
Stores payroll execution history.

PayrollDetails-
Stores calculated payroll records for each employee.
________________________________________

//Assumptions

While implementing the solution, the following assumptions were made:
•	Attendance data is already available before payroll is processed.
•	Professional Tax is fixed at ₹200 for every employee.
•	PF deduction is fixed at 12% of Basic Salary.
•	Only one payroll run can exist for a given month and year.
•	Payroll records should not be modified after generation.
•	Working days are maintained through attendance records.
________________________________________

//What I Completed
•	Database schema creation
•	Sample data setup
•	Payroll calculation stored procedure
•	ASP.NET Core Web API
•	Payroll run endpoint
•	Payroll retrieval endpoint
•	Payslip endpoint
•	Frontend page to run payroll
•	Basic validations and error handling
________________________________________

//What I Would Improve With More Time

If additional time was available, I would add:
•	Unit tests for payroll calculations
•	Authentication and authorization
•	PDF payslip generation
•	Export to Excel functionality
•	Employee management screens
•	Attendance management screens
•	Better reporting and filtering
•	Pagination support for larger datasets

