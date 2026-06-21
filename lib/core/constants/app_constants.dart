/// Central place for app-wide constant values.
class AppConstants {
  AppConstants._();

  static const String appName = 'JobPortal';

  // ---- REST API ----
  // Replace with your real backend / job-board API base URL.
  static const String baseApiUrl = 'https://api.jobportal.example.com/v1';
  static const Duration apiConnectTimeout = Duration(seconds: 15);
  static const Duration apiReceiveTimeout = Duration(seconds: 15);

  // ---- Firestore collections ----
  static const String usersCollection = 'users';
  static const String jobsCollection = 'jobs';
  static const String companiesCollection = 'companies';
  static const String applicationsCollection = 'applications';
  static const String bookmarksCollection = 'bookmarks';
  static const String notificationsCollection = 'notifications';

  // ---- Storage paths ----
  static const String resumeStoragePath = 'resumes';
  static const String avatarStoragePath = 'avatars';
  static const String companyLogoStoragePath = 'company_logos';

  // ---- Hive boxes (offline cache) ----
  static const String jobsCacheBox = 'jobs_cache_box';
  static const String bookmarksBox = 'bookmarks_box';
  static const String settingsBox = 'settings_box';
  static const String applicationsBox = 'applications_box';

  // ---- Shared Preferences keys ----
  static const String prefThemeMode = 'pref_theme_mode';
  static const String prefOnboardingSeen = 'pref_onboarding_seen';
  static const String prefAuthToken = 'pref_auth_token';

  // ---- Pagination ----
  static const int jobsPageSize = 15;

  // ---- Misc ----
  static const double maxResumeSizeMb = 5;
}

/// Enum describing the role of an authenticated user.
enum UserRole { jobSeeker, recruiter, admin }

/// Enum describing the lifecycle status of a job application.
enum ApplicationStatus { applied, underReview, shortlisted, interview, offered, rejected, withdrawn }

/// Enum describing employment type used for filters.
enum JobType { fullTime, partTime, contract, internship, remote }

/// Enum describing experience level used for filters.
enum ExperienceLevel { entry, mid, senior, lead, executive }
