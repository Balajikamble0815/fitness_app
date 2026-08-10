namespace Fit_App.DTOs.WaterIntake
{
    public class WaterIntakeResponse
    {
        public Guid Id { get; set; }

        public int AmountML { get; set; }

        public string? Notes { get; set; }

        public DateTime IntakeTime { get; set; }

        public DateTime CreatedAt { get; set; }
    }
}