namespace Fit_App.Models.DTO
{
    public class WeightResponse
    {
        //--------------------------------------------------
        // Weight Entry Id
        //--------------------------------------------------

        public Guid Id { get; set; }

        //--------------------------------------------------
        // Weight Details
        //--------------------------------------------------

        public decimal Weight { get; set; }

        public string? Notes { get; set; }

        //--------------------------------------------------
        // Date & Time
        //--------------------------------------------------

        public DateTime RecordedAt { get; set; }

        public DateTime CreatedAt { get; set; }

        //--------------------------------------------------
        // Extra Information
        //--------------------------------------------------

        public double BMI { get; set; }

        public decimal? WeightChange { get; set; }

        public bool IsGain { get; set; }

        public bool IsLoss { get; set; }
    }
}