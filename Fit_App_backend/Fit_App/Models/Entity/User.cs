using Microsoft.EntityFrameworkCore;
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace Fit_App.Models.Entity
{
    public class User
    {
        [Key]
        public Guid Id { get; set; } = Guid.NewGuid();

        //--------------------------------------
        // Basic Information
        //--------------------------------------

        [Required]
        [StringLength(100)]
        public string FullName { get; set; } = string.Empty;

        [Required]
        [EmailAddress]
        [StringLength(100)]
        public string Email { get; set; } = string.Empty;

        [Required]
        public string PasswordHash { get; set; } = string.Empty;

        [StringLength(10)]
        public string? Gender { get; set; }

        public DateTime? DateOfBirth { get; set; }

        //--------------------------------------
        // Body Measurements
        //--------------------------------------

        [Column(TypeName = "decimal(5,2)")]
        public decimal? Height { get; set; }

        [Column(TypeName = "decimal(5,2)")]
        public decimal? Weight { get; set; }

        [Column(TypeName = "decimal(5,2)")]
        public decimal? TargetWeight { get; set; }

        //--------------------------------------
        // Goals
        //--------------------------------------

        [StringLength(20)]
        public string ActivityLevel { get; set; } = "Moderate";

        public int DailyStepGoal { get; set; } = 10000;

        public int DailyWaterGoal { get; set; } = 3000;

        //--------------------------------------
        // Profile
        //--------------------------------------

        [StringLength(500)]
        public string? ProfileImage { get; set; }

        //--------------------------------------
        // Account
        //--------------------------------------

        public bool IsActive { get; set; } = true;

        public DateTime CreatedAt { get; set; } = DateTime.UtcNow;

        public DateTime? UpdatedAt { get; set; }
        

        //------------------------------------------------------
        // Weekly Workout Goal
        //------------------------------------------------------

        public int WeeklyWorkoutGoal { get; set; } = 5;

        //------------------------------------------------------
        // Daily Calorie Goal
        //------------------------------------------------------

        public int DailyCalorieGoal { get; set; } = 2000;
        //------------------------------------------------------
        // Firebase Cloud Messaging
        //------------------------------------------------------

        [StringLength(500)]
        public string? FcmToken { get; set; }

        public DateTime? FcmTokenUpdatedAt { get; set; }
       

        //--------------------------------------
        // Navigation
        //--------------------------------------

        public ICollection<UserWorkout> UserWorkouts { get; set; }
            = new List<UserWorkout>();

        public ICollection<UserWorkoutExercise> UserWorkoutExercises { get; set; }
            = new List<UserWorkoutExercise>();
        //------------------------------------------------------
        // User Meals
        //------------------------------------------------------

        public ICollection<UserMeal> UserMeals { get; set; }
            = new List<UserMeal>();
        public ICollection<UserProgress> UserProgresses { get; set; }
            = new List<UserProgress>();

        public ICollection<WaterIntake> WaterIntakes { get; set; }
            = new List<WaterIntake>();
        //------------------------------------------------------
        // User Achievements
        //------------------------------------------------------

        public ICollection<UserAchievements> UserAchievements { get; set; }
            = new List<UserAchievements>();
        //------------------------------------------------------
        // Notifications
        //------------------------------------------------------

        public ICollection<Notification> Notifications { get; set; }
            = new List<Notification>();
        public ICollection<DailyGoal> DailyGoals { get; set; }
    = new List<DailyGoal>();
        //----------------------------------------------------------
        // Meditation Sessions
        //----------------------------------------------------------

        public ICollection<MeditationSession> MeditationSessions { get; set; }
            = new List<MeditationSession>();
    }
}