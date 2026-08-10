using System;
using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace Fit_App.Migrations
{
    /// <inheritdoc />
    public partial class UserWorkoutModule : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.RenameColumn(
                name: "Duration",
                table: "UserWorkouts",
                newName: "TotalExercises");

            migrationBuilder.RenameColumn(
                name: "CaloriesBurned",
                table: "UserWorkouts",
                newName: "TotalCaloriesBurned");

            migrationBuilder.AlterColumn<string>(
                name: "Notes",
                table: "UserWorkouts",
                type: "nvarchar(500)",
                maxLength: 500,
                nullable: true,
                oldClrType: typeof(string),
                oldType: "nvarchar(max)",
                oldNullable: true);

            migrationBuilder.AddColumn<DateTime>(
                name: "CreatedAt",
                table: "UserWorkouts",
                type: "datetime2",
                nullable: false,
                defaultValue: new DateTime(1, 1, 1, 0, 0, 0, 0, DateTimeKind.Unspecified));

            migrationBuilder.AddColumn<int>(
                name: "DurationMinutes",
                table: "UserWorkouts",
                type: "int",
                nullable: false,
                defaultValue: 0);

            migrationBuilder.AddColumn<DateTime>(
                name: "EndTime",
                table: "UserWorkouts",
                type: "datetime2",
                nullable: true);

            migrationBuilder.AddColumn<DateTime>(
                name: "StartTime",
                table: "UserWorkouts",
                type: "datetime2",
                nullable: false,
                defaultValue: new DateTime(1, 1, 1, 0, 0, 0, 0, DateTimeKind.Unspecified));

            migrationBuilder.AddColumn<string>(
                name: "Status",
                table: "UserWorkouts",
                type: "nvarchar(20)",
                maxLength: 20,
                nullable: false,
                defaultValue: "");

            migrationBuilder.CreateTable(
                name: "UserWorkoutExercises",
                columns: table => new
                {
                    Id = table.Column<Guid>(type: "uniqueidentifier", nullable: false),
                    UserWorkoutId = table.Column<Guid>(type: "uniqueidentifier", nullable: false),
                    ExerciseId = table.Column<int>(type: "int", nullable: false),
                    SetsCompleted = table.Column<int>(type: "int", nullable: false),
                    RepsCompleted = table.Column<int>(type: "int", nullable: false),
                    WeightUsed = table.Column<decimal>(type: "decimal(18,2)", nullable: true),
                    DurationMinutes = table.Column<int>(type: "int", nullable: false),
                    CaloriesBurned = table.Column<int>(type: "int", nullable: false),
                    IsCompleted = table.Column<bool>(type: "bit", nullable: false),
                    UserId = table.Column<Guid>(type: "uniqueidentifier", nullable: true)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_UserWorkoutExercises", x => x.Id);
                    table.ForeignKey(
                        name: "FK_UserWorkoutExercises_Exercises_ExerciseId",
                        column: x => x.ExerciseId,
                        principalTable: "Exercises",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Restrict);
                    table.ForeignKey(
                        name: "FK_UserWorkoutExercises_UserWorkouts_UserWorkoutId",
                        column: x => x.UserWorkoutId,
                        principalTable: "UserWorkouts",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Cascade);
                    table.ForeignKey(
                        name: "FK_UserWorkoutExercises_Users_UserId",
                        column: x => x.UserId,
                        principalTable: "Users",
                        principalColumn: "Id");
                });

            migrationBuilder.CreateIndex(
                name: "IX_UserWorkoutExercises_ExerciseId",
                table: "UserWorkoutExercises",
                column: "ExerciseId");

            migrationBuilder.CreateIndex(
                name: "IX_UserWorkoutExercises_UserId",
                table: "UserWorkoutExercises",
                column: "UserId");

            migrationBuilder.CreateIndex(
                name: "IX_UserWorkoutExercises_UserWorkoutId",
                table: "UserWorkoutExercises",
                column: "UserWorkoutId");
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropTable(
                name: "UserWorkoutExercises");

            migrationBuilder.DropColumn(
                name: "CreatedAt",
                table: "UserWorkouts");

            migrationBuilder.DropColumn(
                name: "DurationMinutes",
                table: "UserWorkouts");

            migrationBuilder.DropColumn(
                name: "EndTime",
                table: "UserWorkouts");

            migrationBuilder.DropColumn(
                name: "StartTime",
                table: "UserWorkouts");

            migrationBuilder.DropColumn(
                name: "Status",
                table: "UserWorkouts");

            migrationBuilder.RenameColumn(
                name: "TotalExercises",
                table: "UserWorkouts",
                newName: "Duration");

            migrationBuilder.RenameColumn(
                name: "TotalCaloriesBurned",
                table: "UserWorkouts",
                newName: "CaloriesBurned");

            migrationBuilder.AlterColumn<string>(
                name: "Notes",
                table: "UserWorkouts",
                type: "nvarchar(max)",
                nullable: true,
                oldClrType: typeof(string),
                oldType: "nvarchar(500)",
                oldMaxLength: 500,
                oldNullable: true);
        }
    }
}
