using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace Fit_App.Models.Entity
{
    public class UserMeal
    {
        [Key]
        public Guid Id { get; set; } = Guid.NewGuid();

        //------------------------------------------------------
        // Foreign Keys
        //------------------------------------------------------

        public Guid UserId { get; set; }

        public Guid MealId { get; set; }

        //------------------------------------------------------
        // Consumption Details
        //------------------------------------------------------

        [Column(TypeName = "decimal(5,2)")]
        public decimal Quantity { get; set; } = 1;

        public int CaloriesConsumed { get; set; }

        public DateTime MealTime { get; set; }

        [StringLength(300)]
        public string? Notes { get; set; }

        //------------------------------------------------------
        // Audit
        //------------------------------------------------------

        public DateTime CreatedAt { get; set; } = DateTime.UtcNow;

        public DateTime? UpdatedAt { get; set; }

        //------------------------------------------------------
        // Navigation
        //------------------------------------------------------

        public User User { get; set; } = null!;

        public Meal Meal { get; set; } = null!;
    }
}