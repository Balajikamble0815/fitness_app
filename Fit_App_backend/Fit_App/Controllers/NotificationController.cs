using Fit_App.Data;
using Fit_App.Models.DTO;
using Fit_App.Models.Entity;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using System.Security.Claims;
namespace Fit_App.Controllers
{
    [ApiController]
    [Route("api/[controller]")]
    [Authorize]
    public class NotificationController : ControllerBase
    {
        private readonly ApplicationDbContext _context;

        public NotificationController(ApplicationDbContext context)
        {
            _context = context;
        }

        //----------------------------------------------------------
        // Get Logged In User
        //----------------------------------------------------------

        private async Task<User?> GetCurrentUser()
        {
            var userId = User.FindFirst(
                ClaimTypes.NameIdentifier)?.Value;

            if (string.IsNullOrEmpty(userId))
                return null;

            return await _context.Users
                .FirstOrDefaultAsync(x =>
                    x.Id.ToString() == userId);
        }

        //----------------------------------------------------------
        // GET ALL NOTIFICATIONS
        //----------------------------------------------------------

        [HttpGet]
        public async Task<IActionResult> GetNotifications()
        {
            try
            {
                //--------------------------------------------------
                // Logged In User
                //--------------------------------------------------

                var user = await GetCurrentUser();

                if (user == null)
                {
                    return Unauthorized(new
                    {
                        success = false,
                        message = "Unauthorized user."
                    });
                }

                //--------------------------------------------------
                // Notifications
                //--------------------------------------------------

                var notifications = await _context.Notifications
                    .Where(x => x.UserId == user.Id)
                    .OrderByDescending(x => x.CreatedAt)
                    .Select(x => new NotificationResponse
                    {
                        Id = x.Id,
                        Title = x.Title,
                        Message = x.Message,
                        Type = x.Type,
                        Icon = x.Icon,
                        IsRead = x.IsRead,
                        CreatedAt = x.CreatedAt,
                        ReadAt = x.ReadAt,
                        TimeAgo = GetTimeAgo(x.CreatedAt)
                    })
                    .ToListAsync();

                //--------------------------------------------------
                // Success
                //--------------------------------------------------

                return Ok(new
                {
                    success = true,
                    message = "Notifications loaded successfully.",
                    data = notifications
                });
            }
            catch (Exception ex)
            {
                return StatusCode(500, new
                {
                    success = false,
                    message = ex.Message
                });
            }
        }

        //----------------------------------------------------------
        // Time Ago Helper
        //----------------------------------------------------------

        private string GetTimeAgo(DateTime dateTime)
        {
            var span = DateTime.UtcNow - dateTime;

            if (span.TotalMinutes < 1)
                return "Just now";

            if (span.TotalHours < 1)
                return $"{(int)span.TotalMinutes} min ago";

            if (span.TotalDays < 1)
                return $"{(int)span.TotalHours} hr ago";

            if (span.TotalDays < 30)
                return $"{(int)span.TotalDays} day(s) ago";

            if (span.TotalDays < 365)
                return $"{(int)(span.TotalDays / 30)} month(s) ago";

            return $"{(int)(span.TotalDays / 365)} year(s) ago";
        }
        //----------------------------------------------------------
        // GET UNREAD NOTIFICATIONS
        //----------------------------------------------------------

        [HttpGet("unread")]
        public async Task<IActionResult> GetUnreadNotifications()
        {
            try
            {
                //--------------------------------------------------
                // Logged In User
                //--------------------------------------------------

                var user = await GetCurrentUser();

                if (user == null)
                {
                    return Unauthorized(new
                    {
                        success = false,
                        message = "Unauthorized user."
                    });
                }

                //--------------------------------------------------
                // Unread Notifications
                //--------------------------------------------------

                var notifications = await _context.Notifications
                    .Where(x =>
                        x.UserId == user.Id &&
                        !x.IsRead)
                    .OrderByDescending(x => x.CreatedAt)
                    .Select(x => new NotificationResponse
                    {
                        Id = x.Id,
                        Title = x.Title,
                        Message = x.Message,
                        Type = x.Type,
                        Icon = x.Icon,
                        IsRead = x.IsRead,
                        CreatedAt = x.CreatedAt,
                        ReadAt = x.ReadAt,
                        TimeAgo = GetTimeAgo(x.CreatedAt)
                    })
                    .ToListAsync();

                //--------------------------------------------------
                // Success
                //--------------------------------------------------

                return Ok(new
                {
                    success = true,
                    message = "Unread notifications loaded successfully.",
                    data = notifications
                });
            }
            catch (Exception ex)
            {
                return StatusCode(500, new
                {
                    success = false,
                    message = ex.Message
                });
            }
        }

        //----------------------------------------------------------
        // GET UNREAD COUNT
        //----------------------------------------------------------

        [HttpGet("count")]
        public async Task<IActionResult> GetUnreadCount()
        {
            try
            {
                //--------------------------------------------------
                // Logged In User
                //--------------------------------------------------

                var user = await GetCurrentUser();

                if (user == null)
                {
                    return Unauthorized(new
                    {
                        success = false,
                        message = "Unauthorized user."
                    });
                }

                //--------------------------------------------------
                // Count
                //--------------------------------------------------

                var unreadCount = await _context.Notifications
                    .CountAsync(x =>
                        x.UserId == user.Id &&
                        !x.IsRead);

                //--------------------------------------------------
                // Success
                //--------------------------------------------------

                return Ok(new
                {
                    success = true,
                    message = "Unread notification count loaded successfully.",
                    data = new
                    {
                        unreadCount
                    }
                });
            }
            catch (Exception ex)
            {
                return StatusCode(500, new
                {
                    success = false,
                    message = ex.Message
                });
            }
        }
        //----------------------------------------------------------
        // CREATE NOTIFICATION
        //----------------------------------------------------------

        [HttpPost]
        public async Task<IActionResult> CreateNotification(
            CreateNotificationRequest request)
        {
            try
            {
                //--------------------------------------------------
                // Validation
                //--------------------------------------------------

                if (!ModelState.IsValid)
                {
                    return BadRequest(new
                    {
                        success = false,
                        message = "Invalid request."
                    });
                }

                //--------------------------------------------------
                // Logged In User
                //--------------------------------------------------

                var user = await GetCurrentUser();

                if (user == null)
                {
                    return Unauthorized(new
                    {
                        success = false,
                        message = "Unauthorized user."
                    });
                }

                //--------------------------------------------------
                // Create Notification
                //--------------------------------------------------

                var notification = new Notification
                {
                    Id = Guid.NewGuid(),

                    UserId = user.Id,

                    Title = request.Title,

                    Message = request.Message,

                    Type = request.Type,

                    Icon = request.Icon,

                    IsRead = false,

                    CreatedAt = DateTime.UtcNow
                };

                _context.Notifications.Add(notification);

                await _context.SaveChangesAsync();

                //--------------------------------------------------
                // Success
                //--------------------------------------------------

                return Ok(new
                {
                    success = true,
                    message = "Notification created successfully."
                });
            }
            catch (Exception ex)
            {
                return StatusCode(500, new
                {
                    success = false,
                    message = ex.Message
                });
            }
        }

        //----------------------------------------------------------
        // MARK NOTIFICATION AS READ
        //----------------------------------------------------------

        [HttpPut("{id}/read")]
        public async Task<IActionResult> MarkAsRead(Guid id)
        {
            try
            {
                //--------------------------------------------------
                // Logged In User
                //--------------------------------------------------

                var user = await GetCurrentUser();

                if (user == null)
                {
                    return Unauthorized(new
                    {
                        success = false,
                        message = "Unauthorized user."
                    });
                }

                //--------------------------------------------------
                // Find Notification
                //--------------------------------------------------

                var notification = await _context.Notifications
                    .FirstOrDefaultAsync(x =>
                        x.Id == id &&
                        x.UserId == user.Id);

                if (notification == null)
                {
                    return NotFound(new
                    {
                        success = false,
                        message = "Notification not found."
                    });
                }

                //--------------------------------------------------
                // Update
                //--------------------------------------------------

                notification.IsRead = true;

                notification.ReadAt = DateTime.UtcNow;

                await _context.SaveChangesAsync();

                //--------------------------------------------------
                // Success
                //--------------------------------------------------

                return Ok(new
                {
                    success = true,
                    message = "Notification marked as read."
                });
            }
            catch (Exception ex)
            {
                return StatusCode(500, new
                {
                    success = false,
                    message = ex.Message
                });
            }
        }
        //----------------------------------------------------------
        // MARK ALL NOTIFICATIONS AS READ
        //----------------------------------------------------------

        [HttpPut("read-all")]
        public async Task<IActionResult> MarkAllAsRead()
        {
            try
            {
                //--------------------------------------------------
                // Logged In User
                //--------------------------------------------------

                var user = await GetCurrentUser();

                if (user == null)
                {
                    return Unauthorized(new
                    {
                        success = false,
                        message = "Unauthorized user."
                    });
                }

                //--------------------------------------------------
                // Get Unread Notifications
                //--------------------------------------------------

                var notifications = await _context.Notifications
                    .Where(x =>
                        x.UserId == user.Id &&
                        !x.IsRead)
                    .ToListAsync();

                //--------------------------------------------------
                // Mark Read
                //--------------------------------------------------

                foreach (var notification in notifications)
                {
                    notification.IsRead = true;
                    notification.ReadAt = DateTime.UtcNow;
                }

                await _context.SaveChangesAsync();

                //--------------------------------------------------
                // Success
                //--------------------------------------------------

                return Ok(new
                {
                    success = true,
                    message = "All notifications marked as read."
                });
            }
            catch (Exception ex)
            {
                return StatusCode(500, new
                {
                    success = false,
                    message = ex.Message
                });
            }
        }

        //----------------------------------------------------------
        // DELETE NOTIFICATION
        //----------------------------------------------------------

        [HttpDelete("{id}")]
        public async Task<IActionResult> DeleteNotification(Guid id)
        {
            try
            {
                //--------------------------------------------------
                // Logged In User
                //--------------------------------------------------

                var user = await GetCurrentUser();

                if (user == null)
                {
                    return Unauthorized(new
                    {
                        success = false,
                        message = "Unauthorized user."
                    });
                }

                //--------------------------------------------------
                // Find Notification
                //--------------------------------------------------

                var notification = await _context.Notifications
                    .FirstOrDefaultAsync(x =>
                        x.Id == id &&
                        x.UserId == user.Id);

                if (notification == null)
                {
                    return NotFound(new
                    {
                        success = false,
                        message = "Notification not found."
                    });
                }

                //--------------------------------------------------
                // Delete
                //--------------------------------------------------

                _context.Notifications.Remove(notification);

                await _context.SaveChangesAsync();

                //--------------------------------------------------
                // Success
                //--------------------------------------------------

                return Ok(new
                {
                    success = true,
                    message = "Notification deleted successfully."
                });
            }
            catch (Exception ex)
            {
                return StatusCode(500, new
                {
                    success = false,
                    message = ex.Message
                });
            }
        }
        //----------------------------------------------------------
        // SAVE DEVICE TOKEN
        //----------------------------------------------------------

        [Authorize]
        [HttpPost("device-token")]
        public async Task<IActionResult> SaveDeviceToken(
            CreateDeviceTokenRequest request)
        {
            try
            {
                var userIdClaim = User.FindFirst(ClaimTypes.NameIdentifier)?.Value;

                if (string.IsNullOrWhiteSpace(userIdClaim))
                {
                    return Unauthorized(new
                    {
                        success = false,
                        message = "User not found."
                    });
                }

                Guid userId = Guid.Parse(userIdClaim);

                var user = await _context.Users
                    .FirstOrDefaultAsync(x => x.Id == userId);

                if (user == null)
                {
                    return NotFound(new
                    {
                        success = false,
                        message = "User not found."
                    });
                }

                user.FcmToken = request.Token;
                user.FcmTokenUpdatedAt = DateTime.UtcNow;

                await _context.SaveChangesAsync();

                return Ok(new
                {
                    success = true,
                    message = "FCM token saved successfully."
                });
            }
            catch (Exception ex)
            {
                return BadRequest(new
                {
                    success = false,
                    message = ex.Message
                });
            }
        }
    }
}