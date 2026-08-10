namespace Fit_App.Models.DTO
{
    public class SyncStepRequest
    {
        public int StepCount { get; set; }

        public double DistanceKm { get; set; }

        public double CaloriesBurned { get; set; }

        public int Goal { get; set; } = 10000;

        public DateTime RecordedAt { get; set; }
    }
}