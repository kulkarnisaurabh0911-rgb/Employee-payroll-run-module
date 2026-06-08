using Microsoft.EntityFrameworkCore;
using PayrollAPI.Models;

namespace PayrollAPI.Data
{
    public class PayrollDbContext : DbContext
    {
        public PayrollDbContext(
            DbContextOptions<PayrollDbContext> options)
            : base(options)
        {
        }

        public DbSet<Employee> Employees { get; set; }

        public DbSet<PayrollRun> PayrollRuns { get; set; }

        public DbSet<PayrollDetail> PayrollDetails { get; set; }
    }
}