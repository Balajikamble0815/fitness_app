using FirebaseAdmin.Messaging;
using Microsoft.Extensions.Logging;

namespace Fit_App.Services
{
    public class FirebasePushService
    {
        private readonly ILogger<FirebasePushService> _logger;

        public FirebasePushService(
            ILogger<FirebasePushService> logger)
        {
            _logger = logger;
        }

        //----------------------------------------------------------
        // Send Push Notification
        //----------------------------------------------------------

        public async Task<string> SendAsync(
            string fcmToken,
            string title,
            string body,
            Dictionary<string, string>? data = null)
        {
            if (string.IsNullOrWhiteSpace(fcmToken))
            {
                _logger.LogWarning("FCM Token is empty.");
                throw new Exception("FCM Token is empty.");
            }

            _logger.LogInformation("======================================");
            _logger.LogInformation("Sending Firebase Push Notification");
            _logger.LogInformation("Token : {Token}", fcmToken);
            _logger.LogInformation("Title : {Title}", title);
            _logger.LogInformation("Body  : {Body}", body);
            _logger.LogInformation("======================================");

            var message = new Message
            {
                Token = fcmToken,

                Notification = new Notification
                {
                    Title = title,
                    Body = body
                },

                Data = data ?? new Dictionary<string, string>()
            };

            try
            {
                _logger.LogInformation("Calling Firebase...");

                string messageId =
                    await FirebaseMessaging.DefaultInstance.SendAsync(message);

                _logger.LogInformation("======================================");
                _logger.LogInformation("FCM Sent Successfully");
                _logger.LogInformation("Message Id : {MessageId}", messageId);
                _logger.LogInformation("======================================");

                return messageId;
            }
            catch (FirebaseMessagingException ex)
            {
                _logger.LogError(ex, "Firebase Messaging Error");
                throw;
            }
            catch (Exception ex)
            {
                _logger.LogError(ex, "Unknown Firebase Error");
                throw;
            }
        }

        //----------------------------------------------------------
        // Send Data Only Notification
        //----------------------------------------------------------

        public async Task<string> SendDataOnlyAsync(
            string fcmToken,
            Dictionary<string, string> data)
        {
            if (string.IsNullOrWhiteSpace(fcmToken))
            {
                throw new Exception("FCM Token is empty.");
            }

            var message = new Message
            {
                Token = fcmToken,
                Data = data
            };

            return await FirebaseMessaging.DefaultInstance.SendAsync(message);
        }

        //----------------------------------------------------------
        // Send Notification To Multiple Users
        //----------------------------------------------------------

        public async Task<BatchResponse> SendMultipleAsync(
            List<string> tokens,
            string title,
            string body)
        {
            var multicast = new MulticastMessage
            {
                Tokens = tokens,

                Notification = new Notification
                {
                    Title = title,
                    Body = body
                }
            };

            return await FirebaseMessaging.DefaultInstance
                .SendEachForMulticastAsync(multicast);
        }
    }
}