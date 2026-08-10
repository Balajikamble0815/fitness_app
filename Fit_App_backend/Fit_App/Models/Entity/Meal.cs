using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace Fit_App.Models.Entity
{
    public class Meal
    {
        [Key]
        public Guid Id { get; set; } = Guid.NewGuid();

        //------------------------------------------------------
        // Foreign Keys
        //------------------------------------------------------

        public int MealCategoryId { get; set; }

        public int GoalCategoryId { get; set; }

        //------------------------------------------------------
        // Basic Information
        //------------------------------------------------------

        [Required]
        [StringLength(100)]
        public string Name { get; set; } = string.Empty;

        [StringLength(500)]
        public string? Description { get; set; }

        //------------------------------------------------------
        // Nutrition
        //------------------------------------------------------

        public int Calories { get; set; }

        [Column(TypeName = "decimal(5,2)")]
        public decimal Protein { get; set; }

        [Column(TypeName = "decimal(5,2)")]
        public decimal Carbs { get; set; }

        [Column(TypeName = "decimal(5,2)")]
        public decimal Fat { get; set; }

        [Column(TypeName = "decimal(5,2)")]
        public decimal Fiber { get; set; }

        //------------------------------------------------------
        // Meal Details
        //------------------------------------------------------

        [StringLength(100)]
        public string? ServingSize { get; set; }

        public int PreparationTime { get; set; }

        [StringLength(500)]
        public string? ImageUrl { get; set; }

        [StringLength(500)]
        public string? VideoUrl { get; set; }

        //------------------------------------------------------
        // Flags
        //------------------------------------------------------

        public bool IsVegetarian { get; set; }

        public bool IsVegan { get; set; }

        public bool IsActive { get; set; } = true;

        //------------------------------------------------------
        // Audit
        //------------------------------------------------------

        public DateTime CreatedAt { get; set; } = DateTime.UtcNow;

        //------------------------------------------------------
        // Navigation Properties
        //------------------------------------------------------

        public MealCategory MealCategory { get; set; } = null!;

        public GoalCategory GoalCategory { get; set; } = null!;

        public ICollection<MealIngredient> Ingredients { get; set; }
            = new List<MealIngredient>();

        public ICollection<MealStep> Steps { get; set; }
            = new List<MealStep>();

        public ICollection<UserMeal> UserMeals { get; set; }
            = new List<UserMeal>();
    }
}