using System.ComponentModel.DataAnnotations;

namespace Fit_App.Models.DTO
{
    public class FinishWorkoutRequest
    {
        [StringLength(500)]
        public string? Notes { get; set; }
    }
}