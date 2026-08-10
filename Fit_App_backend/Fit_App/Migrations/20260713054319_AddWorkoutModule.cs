using System;
using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace Fit_App.Migrations
{
    /// <inheritdoc />
    public partial class AddWorkoutModule : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropColumn(
                name: "Icon",
                table: "WorkoutCategories");

            migrationBuilder.RenameColumn(
                name: "DefaultSets",
                table: "Exercises",
                newName: "Sets");

            migrationBuilder.RenameColumn(
                name: "DefaultReps",
                table: "Exercises",
                newName: "Reps");

            migrationBuilder.RenameColumn(
                name: "CaloriesPerMinute",
                table: "Exercises",
                newName: "DurationMinutes");

            migrationBuilder.AddColumn<string>(
                name: "Color",
                table: "WorkoutCategories",
                type: "nvarchar(20)",
                maxLength: 20,
                nullable: false,
                defaultValue: "");

            migrationBuilder.AddColumn<DateTime>(
                name: "CreatedAt",
                table: "WorkoutCategories",
                type: "datetime2",
                nullable: false,
                defaultValue: new DateTime(1, 1, 1, 0, 0, 0, 0, DateTimeKind.Unspecified));

            migrationBuilder.AddColumn<string>(
                name: "Description",
                table: "WorkoutCategories",
                type: "nvarchar(500)",
                maxLength: 500,
                nullable: true);

            migrationBuilder.AddColumn<int>(
                name: "DisplayOrder",
                table: "WorkoutCategories",
                type: "int",
                nullable: false,
                defaultValue: 0);

            migrationBuilder.AddColumn<string>(
                name: "ImageUrl",
                table: "WorkoutCategories",
                type: "nvarchar(500)",
                maxLength: 500,
                nullable: true);

            migrationBuilder.AddColumn<bool>(
                name: "IsActive",
                table: "WorkoutCategories",
                type: "bit",
                nullable: false,
                defaultValue: false);

            migrationBuilder.AlterColumn<string>(
                name: "Description",
                table: "Exercises",
                type: "nvarchar(1000)",
                maxLength: 1000,
                nullable: true,
                oldClrType: typeof(string),
                oldType: "nvarchar(max)",
                oldNullable: true);

            migrationBuilder.AddColumn<int>(
                name: "CaloriesBurned",
                table: "Exercises",
                type: "int",
                nullable: false,
                defaultValue: 0);

            migrationBuilder.AddColumn<string>(
                name: "Difficulty",
                table: "Exercises",
                type: "nvarchar(20)",
                maxLength: 20,
                nullable: false,
                defaultValue: "");

            migrationBuilder.AddColumn<string>(
                name: "ImageUrl",
                table: "Exercises",
                type: "nvarchar(500)",
                maxLength: 500,
                nullable: true);

            migrationBuilder.AddColumn<bool>(
                name: "IsActive",
                table: "Exercises",
                type: "bit",
                nullable: false,
                defaultValue: false);

            migrationBuilder.AddColumn<string>(
                name: "VideoUrl",
                table: "Exercises",
                type: "nvarchar(500)",
                maxLength: 500,
                nullable: true);
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropColumn(
                name: "Color",
                table: "WorkoutCategories");

            migrationBuilder.DropColumn(
                name: "CreatedAt",
                table: "WorkoutCategories");

            migrationBuilder.DropColumn(
                name: "Description",
                table: "WorkoutCategories");

            migrationBuilder.DropColumn(
                name: "DisplayOrder",
                table: "WorkoutCategories");

            migrationBuilder.DropColumn(
                name: "ImageUrl",
                table: "WorkoutCategories");

            migrationBuilder.DropColumn(
                name: "IsActive",
                table: "WorkoutCategories");

            migrationBuilder.DropColumn(
                name: "CaloriesBurned",
                table: "Exercises");

            migrationBuilder.DropColumn(
                name: "Difficulty",
                table: "Exercises");

            migrationBuilder.DropColumn(
                name: "ImageUrl",
                table: "Exercises");

            migrationBuilder.DropColumn(
                name: "IsActive",
                table: "Exercises");

            migrationBuilder.DropColumn(
                name: "VideoUrl",
                table: "Exercises");

            migrationBuilder.RenameColumn(
                name: "Sets",
                table: "Exercises",
                newName: "DefaultSets");

            migrationBuilder.RenameColumn(
                name: "Reps",
                table: "Exercises",
                newName: "DefaultReps");

            migrationBuilder.RenameColumn(
                name: "DurationMinutes",
                table: "Exercises",
                newName: "CaloriesPerMinute");

            migrationBuilder.AddColumn<string>(
                name: "Icon",
                table: "WorkoutCategories",
                type: "nvarchar(100)",
                maxLength: 100,
                nullable: true);

            migrationBuilder.AlterColumn<string>(
                name: "Description",
                table: "Exercises",
                type: "nvarchar(max)",
                nullable: true,
                oldClrType: typeof(string),
                oldType: "nvarchar(1000)",
                oldMaxLength: 1000,
                oldNullable: true);
        }
    }
}
