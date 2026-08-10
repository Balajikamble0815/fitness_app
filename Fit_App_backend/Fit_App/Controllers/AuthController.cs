using BCrypt.Net;
using Fit_App.Data;
using Fit_App.Helpers;
using Fit_App.Models.DTO;
using Fit_App.Models.Entity;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;

namespace Fit_App.Controllers
{
    [ApiController]
    [Route("api/[controller]")]
    public class AuthController : ControllerBase
    {

        // Dependency Injection
        private readonly ApplicationDbContext _context;
        private readonly JwtTokenGenerator _jwt;

        // Constructor
        public AuthController(
            ApplicationDbContext context,
            JwtTokenGenerator jwt)
        {
            _context = context;
            _jwt = jwt;
        }

        [HttpPost("register")]
        public async Task<IActionResult> Register(RegisterRequest request)
        {
            // Model Validation
            if (!ModelState.IsValid)
            {
                return BadRequest(new ApiResponse
                {
                    Success = false,
                    Message = "Invalid request."
                });
            }

            // Check Email
            bool emailExists = await _context.Users
                .AnyAsync(x => x.Email == request.Email);

            if (emailExists)
            {
                return BadRequest(new ApiResponse
                {
                    Success = false,
                    Message = "Email already registered."
                });
            }

            // Create User
            var user = new User
            {
                FullName = request.FullName,
                Email = request.Email,
                PasswordHash = BCrypt.Net.BCrypt.HashPassword(request.Password),
                Gender = request.Gender,
                DateOfBirth = request.DateOfBirth,
                Height = request.Height,
                Weight = request.Weight,
                CreatedAt = DateTime.UtcNow,
                IsActive = true
            };

            _context.Users.Add(user);

            await _context.SaveChangesAsync();

            return Ok(new ApiResponse
            {
                Success = true,
                Message = "Registration Successful."
            });
        }
        [HttpPost("login")]
        public async Task<IActionResult> Login(LoginRequest request)
        {
            if (!ModelState.IsValid)
            {
                return BadRequest(new ApiResponse
                {
                    Success = false,
                    Message = "Invalid Request"
                });
            }

            var user = await _context.Users
                .FirstOrDefaultAsync(x => x.Email == request.Email);

            if (user == null)
            {
                return Unauthorized(new ApiResponse
                {
                    Success = false,
                    Message = "Invalid Email or Password"
                });
            }

            bool isPasswordValid = BCrypt.Net.BCrypt.Verify(
                request.Password,
                user.PasswordHash);

            if (!isPasswordValid)
            {
                return Unauthorized(new ApiResponse
                {
                    Success = false,
                    Message = "Invalid Email or Password"
                });
            }

            var response = new LoginResponse
            {
                UserId = user.Id,
                FullName = user.FullName,
                Email = user.Email,
                Gender = user.Gender,
                Height = user.Height,
                Weight = user.Weight,
                Token = _jwt.GenerateToken(user)
            };

            return Ok(new ApiResponse
            {
                Success = true,
                Message = "Login Successful",
                Data = response
            });
        }
    }

}