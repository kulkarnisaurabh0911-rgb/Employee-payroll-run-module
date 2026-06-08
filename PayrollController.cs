using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using PayrollAPI.Data;
using PayrollAPI.DTOs;

namespace PayrollAPI.Controllers
{
    [ApiController]
    [Route("api/payroll")]
    public class PayrollController : ControllerBase
    {
        private readonly PayrollDbContext _context;

        public PayrollController(PayrollDbContext context)
        {
            _context = context;
        }

        // POST api/payroll/run
        [HttpPost("run")]
        public IActionResult RunPayroll(
            [FromBody] RunPayrollRequest request)
        {
            try
            {
                _context.Database.ExecuteSqlRaw(
                    "EXEC usp_RunPayroll @p0,@p1",
                    request.Month,
                    request.Year);

                return Created("", new
                {
                    Message = "Payroll run completed successfully"
                });
            }
            catch (Exception ex)
            {
                return BadRequest(ex.Message);
            }
        }

        // GET api/payroll/6/2026
        [HttpGet("{month}/{year}")]
        public IActionResult GetPayroll(
            int month,
            int year)
        {
            var run = _context.PayrollRuns
                .FirstOrDefault(x =>
                    x.PayrollMonth == month &&
                    x.PayrollYear == year);

            if (run == null)
            {
                return NotFound("Payroll run not found.");
            }

            var payroll =
                (from pd in _context.PayrollDetails

                 join e in _context.Employees
                 on pd.EmployeeId equals e.EmployeeId

                 where pd.PayrollRunId == run.PayrollRunId

                 select new PayrollResultDto
                 {
                     EmployeeId = pd.EmployeeId,

                     Name = e.FullName,

                     BasicSalary = pd.BasicSalary,

                     WorkingDays = pd.WorkingDays,

                     DaysPresent = pd.DaysPresent,

                     GrossPay = pd.GrossPay,

                     PFDeduction = pd.PFDeduction,

                     ProfessionalTax = pd.ProfessionalTax,

                     NetPay = pd.NetPay
                 })
                .ToList();

            return Ok(payroll);
        }

        // GET api/payroll/1/slip/1
        [HttpGet("{runId}/slip/{employeeId}")]
        public IActionResult GetPayslip(
            int runId,
            int employeeId)
        {
            var payslip =
                (from pd in _context.PayrollDetails

                 join e in _context.Employees
                 on pd.EmployeeId equals e.EmployeeId

                 where pd.PayrollRunId == runId
                 && pd.EmployeeId == employeeId

                 select new
                 {
                     pd.EmployeeId,
                     EmployeeName = e.FullName,
                     pd.BasicSalary,
                     pd.WorkingDays,
                     pd.DaysPresent,
                     pd.GrossPay,
                     pd.PFDeduction,
                     pd.ProfessionalTax,
                     pd.NetPay
                 })
                .FirstOrDefault();

            if (payslip == null)
            {
                return NotFound();
            }

            return Ok(payslip);
        }
    }
}