using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace Fit_App.Models.Entity
{
    public class MealIngredient
    {
        [Key]
        public Guid Id { get; set; } = Guid.NewGuid();

        //------------------------------------------------------
        // Foreign Key
        //------------------------------------------------------

        public Guid MealId { get; set; }

        //------------------------------------------------------
        // Ingredient Information
        //------------------------------------------------------

        [Required]
        [StringLength(100)]
        public string IngredientName { get; set; } = string.Empty;

        [Column(TypeName = "decimal(8,2)")]
        public decimal Quantity { get; set; }

        [Required]
        [StringLength(20)]
        public string Unit { get; set; } = string.Empty;

        public int DisplayOrder { get; set; }

        //------------------------------------------------------
        // Audit
        //------------------------------------------------------

        public DateTime CreatedAt { get; set; } = DateTime.UtcNow;

        public DateTime? UpdatedAt { get; set; }

        //------------------------------------------------------
        // Navigation
        //------------------------------------------------------

        public Meal Meal { get; set; } = null!;
    }
}