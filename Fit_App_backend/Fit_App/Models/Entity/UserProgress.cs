using System.ComponentModel.DataAnnotations;

namespace Fit_App.Models.Entity
{
    public class UserProgress
    {
        [Key]
        public Guid Id { get; set; } = Guid.NewGuid();

        public Guid UserId { get; set; }

        public decimal Weight { get; set; }

        public decimal BMI { get; set; }

        public decimal BodyFat { get; set; }

        public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
    }
}
