using Fit_App.Models.Request.Meditation;
using Fit_App.Models.Response.Meditation;

namespace Fit_App.Services
{
    public interface IMeditationService
    {
        //----------------------------------------------------------
        // Start Meditation
        //----------------------------------------------------------

        Task<MeditationResponse> StartMeditationAsync(
            Guid userId,
            StartMeditationRequest request);

        //----------------------------------------------------------
        // Finish Meditation
        //----------------------------------------------------------

        Task<MeditationResponse> FinishMeditationAsync(
            Guid userId,
            FinishMeditationRequest request);

        //----------------------------------------------------------
        // Get Today's Session
        //----------------------------------------------------------

        Task<MeditationResponse?> GetTodayMeditationAsync(
            Guid userId);

        //----------------------------------------------------------
        // Get History
        //----------------------------------------------------------

        Task<List<MeditationHistoryResponse>> GetHistoryAsync(
            Guid userId);

        //----------------------------------------------------------
        // Get Statistics
        //----------------------------------------------------------

        Task<MeditationStatsResponse> GetStatisticsAsync(
            Guid userId);

        //----------------------------------------------------------
        // Delete Session
        //----------------------------------------------------------

        Task<bool> DeleteMeditationAsync(
            Guid userId,
            Guid sessionId);
    }
}