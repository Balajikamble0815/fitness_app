using Fit_App.Data;
using Fit_App.Models.Entity;
using Fit_App.Models.Request.Meditation;
using Fit_App.Models.Response.Meditation;
using Microsoft.EntityFrameworkCore;

namespace Fit_App.Services
{
    public class MeditationService : IMeditationService
    {
        private readonly ApplicationDbContext _context;

        public MeditationService(ApplicationDbContext context)
        {
            _context = context;
        }

        //----------------------------------------------------------
        // START MEDITATION
        //----------------------------------------------------------

        public async Task<MeditationResponse> StartMeditationAsync(
            Guid userId,
            StartMeditationRequest request)
        {
            var session = new MeditationSession
            {
                UserId = userId,

                SessionType = request.SessionType,

                CustomTitle = request.CustomTitle,

                DurationMinutes = request.DurationMinutes,

                CaloriesBurned = 0,

                StartedAt = DateTime.UtcNow,

                CompletedAt = null,

                IsCompleted = false,

                IsBreathingExercise = request.IsBreathingExercise,

                Notes = request.Notes,

                CreatedAt = DateTime.UtcNow
            };

            _context.MeditationSessions.Add(session);

            await _context.SaveChangesAsync();

            return new MeditationResponse
            {
                Id = session.Id,

                SessionType = session.SessionType,

                CustomTitle = session.CustomTitle,

                DurationMinutes = session.DurationMinutes,

                CaloriesBurned = session.CaloriesBurned,

                StartedAt = session.StartedAt,

                CompletedAt = session.CompletedAt,

                IsCompleted = session.IsCompleted,

                IsBreathingExercise = session.IsBreathingExercise,

                Notes = session.Notes
            };
        }
        //----------------------------------------------------------
        // FINISH MEDITATION
        //----------------------------------------------------------

        public async Task<MeditationResponse> FinishMeditationAsync(
            Guid userId,
            FinishMeditationRequest request)
        {
            var session = await _context.MeditationSessions
                .FirstOrDefaultAsync(x =>
                    x.Id == request.SessionId &&
                    x.UserId == userId);

            if (session == null)
            {
                throw new Exception("Meditation session not found.");
            }

            session.DurationMinutes = request.DurationMinutes;

            session.CaloriesBurned = request.CaloriesBurned;

            session.CompletedAt = DateTime.UtcNow;

            session.IsCompleted = request.IsCompleted;

            await _context.SaveChangesAsync();

            return new MeditationResponse
            {
                Id = session.Id,

                SessionType = session.SessionType,

                CustomTitle = session.CustomTitle,

                DurationMinutes = session.DurationMinutes,

                CaloriesBurned = session.CaloriesBurned,

                StartedAt = session.StartedAt,

                CompletedAt = session.CompletedAt,

                IsCompleted = session.IsCompleted,

                IsBreathingExercise = session.IsBreathingExercise,

                Notes = session.Notes
            };
        }

        //----------------------------------------------------------
        // GET TODAY MEDITATION
        //----------------------------------------------------------

        public async Task<MeditationResponse?> GetTodayMeditationAsync(
            Guid userId)
        {
            var today = DateTime.UtcNow.Date;

            var session = await _context.MeditationSessions
                .AsNoTracking()
                .Where(x =>
                    x.UserId == userId &&
                    x.StartedAt.Date == today)
                .OrderByDescending(x => x.StartedAt)
                .FirstOrDefaultAsync();

            if (session == null)
            {
                return null;
            }

            return new MeditationResponse
            {
                Id = session.Id,

                SessionType = session.SessionType,

                CustomTitle = session.CustomTitle,

                DurationMinutes = session.DurationMinutes,

                CaloriesBurned = session.CaloriesBurned,

                StartedAt = session.StartedAt,

                CompletedAt = session.CompletedAt,

                IsCompleted = session.IsCompleted,

                IsBreathingExercise = session.IsBreathingExercise,

                Notes = session.Notes
            };
        }
        //----------------------------------------------------------
        // GET MEDITATION HISTORY
        //----------------------------------------------------------

        public async Task<List<MeditationHistoryResponse>> GetHistoryAsync(
            Guid userId)
        {
            var sessions = await _context.MeditationSessions
                .AsNoTracking()
                .Where(x => x.UserId == userId)
                .OrderByDescending(x => x.StartedAt)
                .ToListAsync();

            return sessions.Select(session => new MeditationHistoryResponse
            {
                //------------------------------------------------------
                // Session
                //------------------------------------------------------

                Id = session.Id,

                SessionType = session.SessionType,

                CustomTitle = session.CustomTitle,

                //------------------------------------------------------
                // Duration
                //------------------------------------------------------

                DurationMinutes = session.DurationMinutes,

                CaloriesBurned = session.CaloriesBurned,

                //------------------------------------------------------
                // Status
                //------------------------------------------------------

                IsCompleted = session.IsCompleted,

                IsBreathingExercise = session.IsBreathingExercise,

                //------------------------------------------------------
                // Date
                //------------------------------------------------------

                StartedAt = session.StartedAt,

                CompletedAt = session.CompletedAt

            }).ToList();
        }
        //----------------------------------------------------------
        // GET MEDITATION STATISTICS
        //----------------------------------------------------------

        public async Task<MeditationStatsResponse> GetStatisticsAsync(
            Guid userId)
        {
            var today = DateTime.UtcNow.Date;

            //------------------------------------------------------
            // Completed Sessions
            //------------------------------------------------------

            var completedSessions = await _context.MeditationSessions
                .Where(x =>
                    x.UserId == userId &&
                    x.IsCompleted)
                .OrderBy(x => x.StartedAt)
                .ToListAsync();

            //------------------------------------------------------
            // Today's Sessions
            //------------------------------------------------------

            var todaySessions = completedSessions
                .Where(x => x.StartedAt.Date == today)
                .ToList();

            int todayMinutes = todaySessions.Sum(x => x.DurationMinutes);

            int todaySessionCount = todaySessions.Count;

            //------------------------------------------------------
            // Overall
            //------------------------------------------------------

            int totalMinutes = completedSessions.Sum(x => x.DurationMinutes);

            int totalSessions = completedSessions.Count;

            int totalCalories = completedSessions.Sum(x => x.CaloriesBurned);

            //------------------------------------------------------
            // Completion Rate
            //------------------------------------------------------

            var allSessions = await _context.MeditationSessions
                .Where(x => x.UserId == userId)
                .ToListAsync();

            double completionRate = 0;

            if (allSessions.Count > 0)
            {
                completionRate =
                    (double)completedSessions.Count /
                    allSessions.Count * 100;
            }

            //------------------------------------------------------
            // Current Streak
            //------------------------------------------------------

            int currentStreak = 0;

            var dates = completedSessions
                .Select(x => x.StartedAt.Date)
                .Distinct()
                .OrderByDescending(x => x)
                .ToList();

            var checkDate = today;

            foreach (var date in dates)
            {
                if (date == checkDate)
                {
                    currentStreak++;
                    checkDate = checkDate.AddDays(-1);
                }
                else
                {
                    break;
                }
            }

            //------------------------------------------------------
            // Longest Streak
            //------------------------------------------------------

            int longestStreak = 0;
            int streak = 0;

            DateTime? previousDate = null;

            foreach (var date in dates.OrderBy(x => x))
            {
                if (previousDate == null)
                {
                    streak = 1;
                }
                else if (date == previousDate.Value.AddDays(1))
                {
                    streak++;
                }
                else
                {
                    streak = 1;
                }

                if (streak > longestStreak)
                {
                    longestStreak = streak;
                }

                previousDate = date;
            }

            //------------------------------------------------------
            // Response
            //------------------------------------------------------

            return new MeditationStatsResponse
            {
                TodayMinutes = todayMinutes,

                TodaySessions = todaySessionCount,

                TotalMinutes = totalMinutes,

                TotalSessions = totalSessions,

                CurrentStreak = currentStreak,

                LongestStreak = longestStreak,

                TotalCaloriesBurned = totalCalories,

                CompletionRate = Math.Round(completionRate, 2)
            };
        }
        //----------------------------------------------------------
        // DELETE MEDITATION SESSION
        //----------------------------------------------------------

        public async Task<bool> DeleteMeditationAsync(
            Guid userId,
            Guid sessionId)
        {
            var session = await _context.MeditationSessions
                .FirstOrDefaultAsync(x =>
                    x.Id == sessionId &&
                    x.UserId == userId);

            if (session == null)
            {
                return false;
            }

            _context.MeditationSessions.Remove(session);

            await _context.SaveChangesAsync();

            return true;
        }
    }
}