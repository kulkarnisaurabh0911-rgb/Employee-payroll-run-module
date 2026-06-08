namespace PayrollAPI.Models
{
    public class PayrollRun
    {
        public int PayrollRunId { get; set; }

        public int PayrollMonth { get; set; }

        public int PayrollYear { get; set; }

        public DateTime RunDate { get; set; }

        public bool IsFinalized { get; set; }
    }
}