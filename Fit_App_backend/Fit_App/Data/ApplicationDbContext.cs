using Fit_App.Models;
using Fit_App.Models.Entity;
using Microsoft.EntityFrameworkCore;

namespace Fit_App.Data
{
    public class ApplicationDbContext : DbContext
    {
        public ApplicationDbContext(DbContextOptions<ApplicationDbContext> options)
            : base(options)
        {
        }

        // Users
        public DbSet<User> Users { get; set; }

        // Workout Categories
        public DbSet<WorkoutCategory> WorkoutCategories { get; set; }

        // Exercises
        public DbSet<Exercise> Exercises { get; set; }

        // Workout Session
        public DbSet<UserWorkout> UserWorkouts { get; set; }

        // Workout Exercises
        public DbSet<UserWorkoutExercise> UserWorkoutExercises { get; set; }

        // Progress
        public DbSet<UserProgress> UserProgresses { get; set; }

        // Water Intake
        public DbSet<WaterIntake> WaterIntakes { get; set; }
        public DbSet<WeightEntry> WeightEntries { get; set; }
        public DbSet<StepEntry> StepEntries { get; set; }
        public DbSet<Notification> Notifications { get; set; }
        public DbSet<Achievements> Achievements { get; set; }
        public DbSet<UserAchievements> UserAchievements { get; set; }
        public DbSet<MealCategory> MealCategories { get; set; }

        public DbSet<GoalCategory> GoalCategories { get; set; }

        public DbSet<Meal> Meals { get; set; }

        public DbSet<MealIngredient> MealIngredients { get; set; }

        public DbSet<MealStep> MealSteps { get; set; }

        public DbSet<UserMeal> UserMeals { get; set; }
        public DbSet<DailyGoal> DailyGoals { get; set; }
        public DbSet<MeditationSession> MeditationSessions { get; set; }
        protected override void OnModelCreating(ModelBuilder modelBuilder)
        {
            base.OnModelCreating(modelBuilder);

            //==========================================
            // UserWorkoutExercise -> UserWorkout
            //==========================================

            modelBuilder.Entity<UserWorkoutExercise>()
                .HasOne(x => x.UserWorkout)
                .WithMany(x => x.Exercises)
                .HasForeignKey(x => x.UserWorkoutId)
                .OnDelete(DeleteBehavior.Cascade);

            //==========================================
            // UserWorkoutExercise -> Exercise
            //==========================================

            modelBuilder.Entity<UserWorkoutExercise>()
                .HasOne(x => x.Exercise)
                .WithMany(x => x.UserWorkoutExercises)
                .HasForeignKey(x => x.ExerciseId)
                .OnDelete(DeleteBehavior.Restrict);

            //==========================================
            // Meal -> MealCategory
            //==========================================

            modelBuilder.Entity<Meal>()
                .HasOne(x => x.MealCategory)
                .WithMany(x => x.Meals)
                .HasForeignKey(x => x.MealCategoryId)
                .OnDelete(DeleteBehavior.Restrict);

            //==========================================
            // Meal -> GoalCategory
            //==========================================

            modelBuilder.Entity<Meal>()
                .HasOne(x => x.GoalCategory)
                .WithMany(x => x.Meals)
                .HasForeignKey(x => x.GoalCategoryId)
                .OnDelete(DeleteBehavior.Restrict);

            //==========================================
            // MealIngredient -> Meal
            //==========================================

            modelBuilder.Entity<MealIngredient>()
                .HasOne(x => x.Meal)
                .WithMany(x => x.Ingredients)
                .HasForeignKey(x => x.MealId)
                .OnDelete(DeleteBehavior.Cascade);

            //==========================================
            // MealStep -> Meal
            //==========================================

            modelBuilder.Entity<MealStep>()
                .HasOne(x => x.Meal)
                .WithMany(x => x.Steps)
                .HasForeignKey(x => x.MealId)
                .OnDelete(DeleteBehavior.Cascade);

            //==========================================
            // UserMeal -> User
            //==========================================

            modelBuilder.Entity<UserMeal>()
                .HasOne(x => x.User)
                .WithMany(x => x.UserMeals)
                .HasForeignKey(x => x.UserId)
                .OnDelete(DeleteBehavior.Cascade);

            //==========================================
            // UserMeal -> Meal
            //==========================================

            modelBuilder.Entity<UserMeal>()
                .HasOne(x => x.Meal)
                .WithMany(x => x.UserMeals)
                .HasForeignKey(x => x.MealId)
                .OnDelete(DeleteBehavior.Restrict);
            //==========================================
            // DailyGoal -> User
            //==========================================

            modelBuilder.Entity<DailyGoal>()
                .HasOne(x => x.User)
                .WithMany(x => x.DailyGoals)
                .HasForeignKey(x => x.UserId)
                .OnDelete(DeleteBehavior.Cascade);
            //==========================================
            // MeditationSession -> User
            //==========================================

            modelBuilder.Entity<MeditationSession>()
                .HasOne(x => x.User)
                .WithMany(x => x.MeditationSessions)
                .HasForeignKey(x => x.UserId)
                .OnDelete(DeleteBehavior.Cascade);
        }
    }
}