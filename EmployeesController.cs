using Microsoft.AspNetCore.Mvc;
using PayrollAPI.Data;

namespace PayrollAPI.Controllers
{
    [ApiController]
    [Route("api/employees")]
    public class EmployeesController : ControllerBase
    {
        private readonly PayrollDbContext _context;

        public EmployeesController(PayrollDbContext context)
        {
            _context = context;
        }

        [HttpGet]
        public IActionResult Get()
        {
            var employees = _context.Employees.ToList();

            return Ok(employees);
        }
    }
}