using System;

namespace Fit_App.Services
{
    public interface INotificationService
    {
        //----------------------------------------------------------
        // Create Notification
        //----------------------------------------------------------

        Task CreateAsync(
            Guid userId,
            string title,
            string message,
            string type,
            string icon = "notifications");
    }
}