using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace MangaPublishingSystem.Infrastructure.Migrations
{
    /// <inheritdoc />
    public partial class AddContractRejectionCount : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.AddColumn<int>(
                name: "ContractRejectionCount",
                table: "Series",
                type: "int",
                nullable: false,
                defaultValue: 0);
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropColumn(
                name: "ContractRejectionCount",
                table: "Series");
        }
    }
}
