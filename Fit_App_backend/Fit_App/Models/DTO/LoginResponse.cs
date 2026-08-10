namespace Fit_App.Models.DTO
{
    public class LoginResponse
    {
        public Guid UserId { get; set; }

        public string FullName { get; set; } = string.Empty;

        public string Email { get; set; } = string.Empty;

        public string? Gender { get; set; }

        public decimal? Height { get; set; }

        public decimal? Weight { get; set; }

        public string? Token { get; set; }
    }
}
