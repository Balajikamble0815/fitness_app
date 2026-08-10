using Fit_App.Data;
using Fit_App.Models.Entity;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Logging;

namespace Fit_App.Services
{
    public class NotificationService : INotificationService
    {
        private readonly ApplicationDbContext _context;
        private readonly FirebasePushService _firebasePushService;
        private readonly ILogger<NotificationService> _logger;

        public NotificationService(
            ApplicationDbContext context,
            FirebasePushService firebasePushService,
            ILogger<NotificationService> logger)
        {
            _context = context;
            _firebasePushService = firebasePushService;
            _logger = logger;
        }

        //----------------------------------------------------------
        // CREATE NOTIFICATION
        //----------------------------------------------------------

        public async Task CreateAsync(
            Guid userId,
            string title,
            string message,
            string type,
            string icon = "notifications")
        {
            try
            {
                _logger.LogInformation("======================================");
                _logger.LogInformation("NotificationService.CreateAsync Started");
                _logger.LogInformation("UserId : {UserId}", userId);

                //------------------------------------------------------
                // Save Notification
                //------------------------------------------------------

                var notification = new Notification
                {
                    Id = Guid.NewGuid(),
                    UserId = userId,
                    Title = title,
                    Message = message,
                    Type = type,
                    Icon = icon,
                    IsRead = false,
                    CreatedAt = DateTime.UtcNow
                };

                _context.Notifications.Add(notification);

                await _context.SaveChangesAsync();

                _logger.LogInformation("Notification saved successfully.");

                //------------------------------------------------------
                // Get User
                //------------------------------------------------------

                var user = await _context.Users
                    .AsNoTracking()
                    .FirstOrDefaultAsync(x => x.Id == userId);

                if (user == null)
                {
                    _logger.LogWarning("User not found.");
                    return;
                }

                //------------------------------------------------------
                // Check FCM Token
                //------------------------------------------------------

                if (string.IsNullOrWhiteSpace(user.FcmToken))
                {
                    _logger.LogWarning("FCM Token is empty.");
                    return;
                }

                _logger.LogInformation("FCM Token Found.");
                _logger.LogInformation("Token: {Token}", user.FcmToken);

                //------------------------------------------------------
                // Send Push Notification
                //------------------------------------------------------

                string messageId =
                    await _firebasePushService.SendAsync(
                        user.FcmToken,
                        title,
                        message,
                        new Dictionary<string, string>
                        {
                            { "type", type }
                        });

                _logger.LogInformation("Firebase Notification Sent Successfully.");
                _logger.LogInformation("MessageId : {MessageId}", messageId);

                _logger.LogInformation("======================================");
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "NotificationService.CreateAsync Failed");
                throw;
            }
        }
    }
}