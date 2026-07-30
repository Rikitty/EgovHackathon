import 'dart:convert';

import 'package:flutter/foundation.dart';

import 'config/app_environment.dart';
import 'models.dart';
import 'services/cv_storage_service.dart';
import 'services/egov_api_service.dart';
import 'services/egov_sso_service.dart';
import 'services/supabase_auth_service.dart';

class AppController extends ChangeNotifier {
  AppController({
    EgovApiService? api,
    CvStorageService? cvStorage,
    EgovSsoService? sso,
    SupabaseAuthService? auth,
  })
    : api = api ?? EgovApiService(),
      cvStorage = cvStorage ?? CvStorageService(),
      sso = sso ?? EgovSsoService(),
      auth = auth ?? SupabaseAuthService();

  final EgovApiService api;
  final CvStorageService cvStorage;
  final EgovSsoService sso;
  final SupabaseAuthService auth;

  Map<String, dynamic>? signedInProfile;
  bool authLoading = false;
  String? authError;
  bool ssoLoading = false;
  String? ssoError;

  bool get hasAuthSession => auth.hasSession;
  bool get hasPin => auth.hasPin;
  bool get isEgovVerified => signedInProfile?['egov_verified'] == true;
  String get signedInEmail => auth.email ?? '';

  String get signedInName {
    final profile = signedInProfile;
    if (profile == null) {
      final emailName = signedInEmail.split('@').first.trim();
      return emailName.isEmpty ? 'eGovPH User' : emailName;
    }
    final first = _profileValue(profile, ['first_name', 'firstName', 'given_name']);
    final last = _profileValue(profile, ['last_name', 'lastName', 'family_name']);
    final full = '$first $last'.trim();
    if (full.isNotEmpty) return full;
    final display = _profileValue(
      profile,
      ['name', 'full_name', 'display_name'],
    ).trim();
    return display.isNotEmpty ? display : 'eGovPH User';
  }

  String get signedInInitials {
    final words = signedInName
        .split(RegExp(r'\s+'))
        .where((word) => word.isNotEmpty)
        .toList();
    if (words.isEmpty) return 'EU';
    if (words.length == 1) return words.first.substring(0, 1).toUpperCase();
    return '${words.first[0]}${words.last[0]}'.toUpperCase();
  }

  Future<void> signInWithEgov(String exchangeCode) async {
    final accessToken = auth.accessToken;
    if (accessToken == null || accessToken.isEmpty) {
      throw const AuthFlowException('Sign in before verifying with eGovPH.');
    }
    ssoLoading = true;
    ssoError = null;
    notifyListeners();
    try {
      signedInProfile = await sso.signIn(
        supabaseUrl: AppEnvironment.supabaseUrl,
        publishableKey: AppEnvironment.supabasePublishableKey,
        accessToken: accessToken,
        exchangeCode: exchangeCode,
      );
    } catch (error) {
      ssoError = error.toString();
      rethrow;
    } finally {
      ssoLoading = false;
      notifyListeners();
    }
  }

  Future<void> restoreAuthSession() async {
    if (!auth.hasSession) return;
    await _runAuth(() async {
      signedInProfile = await auth.loadProfile();
    });
  }

  Future<void> sendEmailLink(String email) =>
      _runAuth(() => auth.sendEmailLink(email));

  Future<void> createPin(String pin) =>
      _runAuth(() => auth.createPin(pin));

  Future<void> signInWithPin({
    required String email,
    required String pin,
  }) => _runAuth(() async {
    await auth.signInWithPin(email: email, pin: pin);
    signedInProfile = await auth.loadProfile();
  });

  Future<void> signOut() async {
    await auth.signOut();
    signedInProfile = null;
    cvUploaded = false;
    fileName = null;
    cvTextContent = '';
    cvStoragePath = null;
    jobAnalysis = null;
    notifyListeners();
  }

  void clearAuthError() {
    authError = null;
    ssoError = null;
    notifyListeners();
  }

  Future<void> _runAuth(Future<void> Function() action) async {
    authLoading = true;
    authError = null;
    notifyListeners();
    try {
      await action();
    } catch (error) {
      authError = _friendlyAuthError(error);
      rethrow;
    } finally {
      authLoading = false;
      notifyListeners();
    }
  }

  String _friendlyAuthError(Object error) {
    final message = error.toString();
    final lower = message.toLowerCase();
    if (lower.contains('invalid login credentials')) {
      return 'Email or PIN is incorrect.';
    }
    if (lower.contains('email rate limit')) {
      return 'Too many email requests. Please wait before trying again.';
    }
    if (lower.contains('token has expired') || lower.contains('otp_expired')) {
      return 'The email link has expired. Request a new link.';
    }
    return message.replaceFirst(RegExp(r'^[^:]+Exception:\s*'), '');
  }

  static String _profileValue(
    Map<String, dynamic> profile,
    List<String> keys,
  ) {
    for (final key in keys) {
      final value = profile[key]?.toString() ?? '';
      if (value.trim().isNotEmpty) return value;
    }
    return '';
  }

  bool cvUploaded = false;
  String? fileName;
  String cvTextContent = '';
  String? cvReviewResult;
  String? cvStoragePath;
  bool cvStorageLoading = false;
  String? cvStorageError;
  AiJobAnalysis? jobAnalysis;
  bool aiJobLoading = false;
  String? aiJobError;
  final List<SavedCv> savedCvs = [];
  int? selectedSavedCvId;

  final List<Job> jobs = [
    Job(
      id: 1,
      logoText: 'BPO',
      role: 'Customer Support Associate',
      company: 'BPO Solutions Inc.',
      salary: '₱22,000–28,000',
      location: 'Makati City',
      tags: ['Full-time', 'Onsite'],
    ),
    Job(
      id: 2,
      logoText: 'TN',
      role: 'Junior Web Developer',
      company: 'TechNova PH',
      salary: '₱25,000–35,000',
      location: 'Remote',
      tags: ['Full-time', 'Remote'],
    ),
    Job(
      id: 3,
      logoText: 'IS',
      role: 'IT Support Specialist',
      company: 'Innova Systems PH',
      salary: '₱23,000–30,000',
      location: 'Pasig City',
      tags: ['Full-time', 'Hybrid'],
    ),
    Job(
      id: 4,
      logoText: 'DX',
      role: 'Data Entry Associate',
      company: 'DataAxis Services',
      salary: '₱18,000–23,000',
      location: 'Quezon City',
      tags: ['Full-time', 'Onsite'],
    ),
    Job(
      id: 5,
      logoText: 'QA',
      role: 'Junior QA Tester',
      company: 'QualityWorks Digital',
      salary: '₱24,000–32,000',
      location: 'Taguig City',
      tags: ['Full-time', 'Hybrid'],
    ),
    Job(
      id: 6,
      logoText: 'PA',
      role: 'Administrative Assistant',
      company: 'PrimeAssist Solutions',
      salary: '₱19,000–25,000',
      location: 'Manila City',
      tags: ['Full-time', 'Onsite'],
    ),
    Job(
      id: 7,
      logoText: 'DM',
      role: 'Digital Marketing Assistant',
      company: 'BrightReach Media',
      salary: '₱21,000–28,000',
      location: 'Mandaluyong City',
      tags: ['Full-time', 'Hybrid'],
    ),
    Job(
      id: 8,
      logoText: 'GH',
      role: 'Logistics Coordinator',
      company: 'GreenHarvest Agri Corp',
      salary: '₱20,000–24,000',
      location: 'Cavite',
      tags: ['Full-time', 'Onsite'],
    ),
    Job(
      id: 9,
      logoText: 'MB',
      role: 'Loans Processing Clerk',
      company: 'Meridian Bank',
      salary: '₱23,000–27,000',
      location: 'Quezon City',
      tags: ['Full-time', 'Hybrid'],
    ),
    Job(
      id: 10,
      logoText: 'HD',
      role: 'Help Desk Technician',
      company: 'CoreLink Technologies',
      salary: '₱22,000–29,000',
      location: 'Makati City',
      tags: ['Full-time', 'Onsite'],
    ),
    Job(
      id: 11,
      logoText: 'SC',
      role: 'Service Crew',
      company: 'Metro Food Services',
      salary: '₱16,000–20,000',
      location: 'Manila City',
      tags: ['Full-time', 'Onsite'],
    ),
    Job(
      id: 12,
      logoText: 'CS',
      role: 'Cashier',
      company: 'CitySquare Retail',
      salary: '₱16,000–21,000',
      location: 'Quezon City',
      tags: ['Full-time', 'Onsite'],
    ),
    Job(
      id: 13,
      logoText: 'SA',
      role: 'Sales Associate',
      company: 'NorthStar Department Store',
      salary: '₱17,000–23,000',
      location: 'Mandaluyong City',
      tags: ['Full-time', 'Onsite'],
    ),
    Job(
      id: 14,
      logoText: 'OC',
      role: 'Office Clerk',
      company: 'Central Business Services',
      salary: '₱18,000–24,000',
      location: 'Pasay City',
      tags: ['Full-time', 'Onsite'],
    ),
    Job(
      id: 15,
      logoText: 'WS',
      role: 'Warehouse Staff',
      company: 'SwiftMove Logistics',
      salary: '₱17,000–22,000',
      location: 'Parañaque City',
      tags: ['Full-time', 'Onsite'],
    ),
    Job(
      id: 16,
      logoText: 'PO',
      role: 'Production Operator',
      company: 'Prime Manufacturing PH',
      salary: '₱17,000–23,000',
      location: 'Laguna',
      tags: ['Full-time', 'Onsite'],
    ),
  ];

  final List<WorkHistory> history = [];
  BarangayCertificateStatus barangayStatus =
      BarangayCertificateStatus.notRequested;
  EducationLevel educationLevel = EducationLevel.college;
  ContractView contractView = ContractView.employer;
  String contractText = '''SECTION 4 — NON-COMPETE
Employee shall not seek employment with any competitor for five years after resignation.

SECTION 7 — DEDUCTIONS
Employer may deduct undefined "administrative fees" from salary.

SECTION 9 — PROBATION
Probationary period of six months, with standards provided at hiring.

SECTION 12 — 13TH MONTH PAY
Employee shall receive 13th month pay in accordance with PD 851.''';
  AiContractAnalysis? contractAnalysis;
  bool contractReviewLoading = false;
  String? contractReviewError;

  String apiBaseUrl = AppEnvironment.egovApiBaseUrl;
  String apiAccessCode = AppEnvironment.egovAiAccessCode;
  String apiBearerToken = '';
  String ssoExchangeCode = '';
  String ssoScope = 'SSO_AUTHENTICATION';
  // SSO partner credentials exist only in Supabase Edge Function secrets.
  String ssoPartnerCode = '';
  String ssoPartnerSecret = '';
  Map<String, dynamic>? apiLastResponse;
  bool apiLoading = false;

  String get activeCvText {
    if (selectedSavedCvId != null) {
      for (final cv in savedCvs) {
        if (cv.id == selectedSavedCvId) return cv.text;
      }
    }
    return cvTextContent;
  }

  List<String> get activeSkills => jobAnalysis?.detectedSkills ?? const [];

  int? matchScore(Job job) => jobAnalysis?.matches[job.id]?.score;

  double get credibilityAverage {
    if (history.isEmpty) return 0;
    return history.fold<double>(0, (sum, item) => sum + item.rating) /
        history.length;
  }

  void setUploadedCv({required String name, required String text}) {
    cvUploaded = true;
    fileName = name;
    cvTextContent = text;
    cvReviewResult = null;
    jobAnalysis = null;
    aiJobError = null;
    notifyListeners();
  }

  Future<void> uploadCvPdf({
    required String name,
    required Uint8List bytes,
    required String extractedText,
  }) async {
    cvStorageLoading = true;
    cvStorageError = null;
    notifyListeners();
    try {
      cvStoragePath = await cvStorage.uploadPdf(
        baseUrl: AppEnvironment.supabaseUrl,
        publishableKey: AppEnvironment.supabasePublishableKey,
        accessToken: auth.accessToken ?? '',
        userId: auth.userId ?? '',
        fileName: name,
        bytes: bytes,
      );
      setUploadedCv(name: name, text: extractedText);
    } catch (error) {
      cvStorageError = error.toString();
      rethrow;
    } finally {
      cvStorageLoading = false;
      notifyListeners();
    }
  }

  Future<void> reviewCvWithAi() async {
    if (!cvUploaded || cvTextContent.trim().isEmpty) {
      throw const FormatException('Add CV text before running AI review.');
    }
    aiJobLoading = true;
    aiJobError = null;
    cvReviewResult = null;
    jobAnalysis = null;
    notifyListeners();
    try {
      final analysis = await api.analyzeJobMatches(
        baseUrl: apiBaseUrl,
        accessCode: apiAccessCode,
        cvText: cvTextContent,
        jobs: jobs,
      );
      jobAnalysis = analysis;
      cvReviewResult = analysis.summary;
    } catch (error) {
      aiJobError = error is FormatException
          ? error.message
          : 'The matching service is temporarily unavailable.';
      rethrow;
    } finally {
      aiJobLoading = false;
      notifyListeners();
    }
  }

  void saveCv() {
    final id = DateTime.now().millisecondsSinceEpoch;
    savedCvs.add(
      SavedCv(
        id: id,
        name: fileName ?? 'CV',
        text: cvTextContent,
        review: cvReviewResult ?? '',
        skills: jobAnalysis?.detectedSkills ?? const [],
        createdAt: DateTime.now(),
        aiAnalysis: jobAnalysis,
      ),
    );
    selectedSavedCvId = id;
    notifyListeners();
  }

  void selectCv(int id) {
    selectedSavedCvId = id;
    final cv = savedCvs.firstWhere((item) => item.id == id);
    cvUploaded = true;
    fileName = cv.name;
    cvTextContent = cv.text;
    cvReviewResult = cv.review;
    jobAnalysis = cv.aiAnalysis;
    aiJobError = null;
    notifyListeners();
  }

  void deleteCv(int id) {
    savedCvs.removeWhere((item) => item.id == id);
    if (selectedSavedCvId == id) selectedSavedCvId = null;
    notifyListeners();
  }

  void applyForJob(Job job) {
    job.applied = true;
    notifyListeners();
  }

  void recordEmployerDecision(Job job, bool hired) {
    if (hired) {
      history.add(
        WorkHistory(
          logoText: job.logoText,
          role: job.role,
          company: job.company,
          rating: 4.8,
          dates: 'Aug 2026 – Jan 2027',
          review:
              'Dependable, detail-oriented, and quick to learn — a strong addition to the team.',
        ),
      );
    }
    notifyListeners();
  }

  void requestBarangayCertificate() {
    barangayStatus = BarangayCertificateStatus.processing;
    notifyListeners();
  }

  void releaseBarangayCertificate() {
    barangayStatus = BarangayCertificateStatus.released;
    notifyListeners();
  }

  void setEducationLevel(EducationLevel value) {
    educationLevel = value;
    notifyListeners();
  }

  void setContractView(ContractView value) {
    contractView = value;
    contractAnalysis = null;
    contractReviewError = null;
    notifyListeners();
  }

  Future<void> reviewContractWithAi(String contractText) async {
    contractReviewLoading = true;
    contractReviewError = null;
    contractAnalysis = null;
    notifyListeners();
    try {
      contractAnalysis = await api.analyzeContract(
        baseUrl: apiBaseUrl,
        accessCode: apiAccessCode,
        contractText: contractText,
      );
    } catch (error) {
      contractReviewError = error.toString();
      rethrow;
    } finally {
      contractReviewLoading = false;
      notifyListeners();
    }
  }

  Future<void> runApi(EgovEndpoint endpoint) async {
    apiLoading = true;
    apiLastResponse = null;
    notifyListeners();
    try {
      final result = await api.run(
        endpoint: endpoint,
        baseUrl: apiBaseUrl,
        accessCode: apiAccessCode,
        bearerToken: apiBearerToken,
        cvText: activeCvText,
        exchangeCode: ssoExchangeCode,
        scope: ssoScope,
        partnerCode: ssoPartnerCode,
        partnerSecret: ssoPartnerSecret,
      );
      apiLastResponse = result;
      if (endpoint == EgovEndpoint.accessToken) {
        final response = result['response'];
        final data = response is Map ? response['data'] : null;
        final token = data is Map ? data['access_token'] : null;
        if (token is String && token.isNotEmpty) {
          apiBearerToken = token;
        }
      }
    } on EgovApiException catch (error) {
      apiLastResponse = {...error.details, 'error': error.toString()};
      rethrow;
    } catch (error) {
      apiLastResponse = {'error': error.toString()};
      rethrow;
    } finally {
      apiLoading = false;
      notifyListeners();
    }
  }

  String prettyApiResponse() =>
      const JsonEncoder.withIndent('  ').convert(apiLastResponse);
}
