using System.IdentityModel.Tokens.Jwt;
using System.Security.Claims;
using System.Text;
using Fit_App.Models.Entity;
using Microsoft.IdentityModel.Tokens;

namespace Fit_App.Helpers
{
    public class JwtTokenGenerator
    {
        private readonly IConfiguration _configuration;

        public JwtTokenGenerator(IConfiguration configuration)
        {
            _configuration = configuration;
        }

        public string GenerateToken(User user)
        {
            //-------------------------------------------------------
            // JWT Claims
            //-------------------------------------------------------

            var claims = new List<Claim>
            {
                // ASP.NET Core Identity Claims
                new Claim(ClaimTypes.NameIdentifier, user.Id.ToString()),
                new Claim(ClaimTypes.Name, user.FullName),
                new Claim(ClaimTypes.Email, user.Email),

                // Standard JWT Claims
                new Claim(JwtRegisteredClaimNames.Sub, user.Id.ToString()),
                new Claim(JwtRegisteredClaimNames.Email, user.Email),
                new Claim(JwtRegisteredClaimNames.Jti, Guid.NewGuid().ToString())
            };

            //-------------------------------------------------------
            // Secret Key
            //-------------------------------------------------------

            var key = new SymmetricSecurityKey(
                Encoding.UTF8.GetBytes(_configuration["Jwt:Key"]!)
            );

            //-------------------------------------------------------
            // Signing Credentials
            //-------------------------------------------------------

            var credentials = new SigningCredentials(
                key,
                SecurityAlgorithms.HmacSha256
            );

            //-------------------------------------------------------
            // Create Token
            //-------------------------------------------------------

            var token = new JwtSecurityToken(
                issuer: _configuration["Jwt:Issuer"],
                audience: _configuration["Jwt:Audience"],
                claims: claims,
                expires: DateTime.UtcNow.AddMinutes(
                    Convert.ToDouble(_configuration["Jwt:ExpiryMinutes"])
                ),
                signingCredentials: credentials
            );

            //-------------------------------------------------------
            // Return Token
            //-------------------------------------------------------

            return new JwtSecurityTokenHandler().WriteToken(token);
        }
    }
}