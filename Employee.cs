namespace PayrollAPI.Models
{
    public class Employee
    {
        public int EmployeeId { get; set; }

        public string EmployeeCode { get; set; }

        public string FullName { get; set; }

        public int DepartmentId { get; set; }

        public decimal BasicSalary { get; set; }
    }
}