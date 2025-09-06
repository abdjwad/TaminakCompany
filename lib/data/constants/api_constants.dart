class ApiConstants {
  static const String baseUrl = "https://taaminak.tahamove.com/api";

  // ====================== AUTHENTICATION ======================
  static const String login = "$baseUrl/company/login";
  static const String register = "$baseUrl/auth/register";
  static const String logout = "$baseUrl/auth/logout";

  // ====================== USER PROFILE ======================
  static const String companyProfile = "$baseUrl/company/me";
  static const String updateCompanyProfile  = "$baseUrl/company/profile";


  // ====================== POLICIES (بوالص التأمين) ======================
  static const String createPlan = "$baseUrl/company/plans";
  static const String myPlans = "$baseUrl/company/plans";
  static const String fetchCategories = '$baseUrl/company/categories';
  static const String storageBaseUrl = "https://taaminak.tahamove.com/storage";

  static String updatePlan = "$baseUrl/company/plans";
  static String deletePlan= "$baseUrl/company/plans";
  // ====================== [provaider] (مقدم الخدمة) ======================
  static const String addServiceProvider = "$baseUrl/company/service-providers";
  static const String ShowServiceProvider = "$baseUrl/company/service-providers";
  static const String myClaims = "$baseUrl/claims";

// ====================== [rates] ======================
  static const String ShowRates = "$baseUrl/company/rates";
// ====================== [offers] ======================
  static const String creatOffer = "$baseUrl/company/offers";
  static const String myOffer = "$baseUrl/company/offers";
  static const String deleteOfferBase = "$baseUrl/company/offers";



  static const String planRequests = "$baseUrl/company/plan-requests";
  static String approveRequest(int requestId) => "$baseUrl/company/plan-requests/$requestId/accept";
  static String rejectRequest(int requestId) => "$baseUrl/company/plan-requests/$requestId/reject";
  static String planRequestsForPlan(int planId) => "$baseUrl/company/plans/$planId/plan-requests";



}