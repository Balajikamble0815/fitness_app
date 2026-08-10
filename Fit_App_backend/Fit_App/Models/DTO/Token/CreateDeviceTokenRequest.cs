using System.ComponentModel.DataAnnotations;

namespace Fit_App.Models.DTO
{
    public class CreateDeviceTokenRequest
    {
        [Required]
        public string Token { get; set; } = string.Empty;
    }
}