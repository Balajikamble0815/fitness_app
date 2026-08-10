namespace Fit_App.Models.DTO
{
    public class WeightHistoryResponse
    {
        //--------------------------------------------------
        // Summary
        //--------------------------------------------------

        public decimal CurrentWeight { get; set; }

        public decimal StartingWeight { get; set; }

        public decimal HighestWeight { get; set; }

        public decimal LowestWeight { get; set; }

        public decimal TotalWeightChange { get; set; }

        public int TotalEntries { get; set; }

        //--------------------------------------------------
        // History
        //--------------------------------------------------

        public List<WeightResponse> History { get; set; }
            = new List<WeightResponse>();
    }
}