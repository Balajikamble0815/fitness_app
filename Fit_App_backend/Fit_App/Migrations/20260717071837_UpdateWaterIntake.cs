using System;
using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace Fit_App.Migrations
{
    /// <inheritdoc />
    public partial class UpdateWaterIntake : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.AddColumn<DateTime>(
                name: "CreatedAt",
                table: "WaterIntakes",
                type: "datetime2",
                nullable: false,
                defaultValue: new DateTime(1, 1, 1, 0, 0, 0, 0, DateTimeKind.Unspecified));

            migrationBuilder.AddColumn<string>(
                name: "Notes",
                table: "WaterIntakes",
                type: "nvarchar(250)",
                maxLength: 250,
                nullable: true);
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropColumn(
                name: "CreatedAt",
                table: "WaterIntakes");

            migrationBuilder.DropColumn(
                name: "Notes",
                table: "WaterIntakes");
        }
    }
}
