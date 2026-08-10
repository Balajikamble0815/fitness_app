using Fit_App.Data;
using Fit_App.Helpers;
using Fit_App.Services;
using Microsoft.AspNetCore.Authentication.JwtBearer;
using Microsoft.EntityFrameworkCore;
using Microsoft.IdentityModel.Tokens;
using Microsoft.OpenApi.Models;
using System.Text;
using FirebaseAdmin;
using Google.Apis.Auth.OAuth2;
var builder = WebApplication.CreateBuilder(args);

//-------------------------------------------------------
// Controllers
//-------------------------------------------------------

builder.Services.AddControllers();

//-------------------------------------------------------
// Database
//-------------------------------------------------------

builder.Services.AddDbContext<ApplicationDbContext>(options =>
    options.UseSqlServer(
        builder.Configuration.GetConnectionString("DefaultConnection")
    ));

//-------------------------------------------------------
// JWT Helper
//-------------------------------------------------------

builder.Services.AddScoped<JwtTokenGenerator>();




builder.Services.AddScoped<INotificationService, NotificationService>();
builder.Services.AddScoped<IGoalCategoryService, GoalCategoryService>();
builder.Services.AddScoped<IMealCategoryService, MealCategoryService> ();
builder.Services.AddScoped<IMealService, MealService>();
builder.Services.AddScoped<IMealStepService, MealStepService>();
builder.Services.AddScoped<IMealIngredientService, MealIngredientService>();
builder.Services.AddScoped<IUserMealService, UserMealService>();
builder.Services.AddScoped<IDailyGoalService, DailyGoalService>();
builder.Services.AddScoped<IMeditationService, MeditationService>();
//-------------------------------------------------------
// JWT Authentication
//-------------------------------------------------------

builder.Services.AddAuthentication(JwtBearerDefaults.AuthenticationScheme)
.AddJwtBearer(options =>
{
    options.TokenValidationParameters = new TokenValidationParameters
    {
        ValidateIssuer = true,
        ValidateAudience = true,
        ValidateLifetime = true,
        ValidateIssuerSigningKey = true,

        ValidIssuer = builder.Configuration["Jwt:Issuer"],
        ValidAudience = builder.Configuration["Jwt:Audience"],

        IssuerSigningKey = new SymmetricSecurityKey(
            Encoding.UTF8.GetBytes(builder.Configuration["Jwt:Key"]!)
        ),

        ClockSkew = TimeSpan.Zero
    };
});

//-------------------------------------------------------
// Authorization
//-------------------------------------------------------

builder.Services.AddAuthorization();

//-------------------------------------------------------
// Swagger
//-------------------------------------------------------

builder.Services.AddEndpointsApiExplorer();
builder.Services.AddScoped<FirebasePushService>();
builder.Services.AddSwaggerGen(c =>
{
    c.SwaggerDoc("v1", new OpenApiInfo
    {
        Title = "Fit App API",
        Version = "v1"
    });

    c.AddSecurityDefinition("Bearer", new OpenApiSecurityScheme
    {
        Description = "Enter JWT Token like: Bearer {token}",
        Name = "Authorization",
        In = ParameterLocation.Header,
        Type = SecuritySchemeType.Http,
        Scheme = "Bearer",
        BearerFormat = "JWT"
    });

    c.AddSecurityRequirement(new OpenApiSecurityRequirement
    {
        {
            new OpenApiSecurityScheme
            {
                Reference = new OpenApiReference
                {
                    Type = ReferenceType.SecurityScheme,
                    Id = "Bearer"
                }
            },
            Array.Empty<string>()
        }
    });
});

var app = builder.Build();
//----------------------------------------------------------
// Firebase Admin SDK
//----------------------------------------------------------

if (FirebaseApp.DefaultInstance == null)
{
    FirebaseApp.Create(new AppOptions
    {
        Credential = GoogleCredential.FromFile(
            Path.Combine(
                Directory.GetCurrentDirectory(),
                "Firebase",
                "firebase-adminsdk.json"))
    });
    Console.WriteLine("Firebase Initialized");

}
//-------------------------------------------------------
// Middleware
//-------------------------------------------------------

if (app.Environment.IsDevelopment())
{
    app.UseSwagger();
    app.UseSwaggerUI();
}

// Comment this only if you're intentionally developing over HTTP.
// app.UseHttpsRedirection();

app.UseAuthentication();

app.UseAuthorization();

app.MapControllers();

app.Run();