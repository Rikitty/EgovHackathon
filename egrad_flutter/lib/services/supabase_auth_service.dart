import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseAuthService {
  static const mobileRedirectUrl = 'ph.egov.egrad://login-callback/';

  SupabaseClient get _client => Supabase.instance.client;

  Session? get session => _client.auth.currentSession;
  String? get userId => session?.user.id;
  String? get email => session?.user.email;
  String? get accessToken => session?.accessToken;
  bool get hasSession => session != null;
  bool get hasPin => session?.user.userMetadata?['pin_set'] == true;

  Future<void> sendEmailLink(String email) async {
    final normalizedEmail = _validEmail(email);
    await _client.auth.signInWithOtp(
      email: normalizedEmail,
      emailRedirectTo: mobileRedirectUrl,
      shouldCreateUser: true,
    );
  }

  Future<void> createPin(String pin) async {
    _validatePin(pin);
    if (!hasSession) {
      throw const AuthFlowException('Verify your email before creating a PIN.');
    }
    await _client.auth.updateUser(
      UserAttributes(password: pin, data: const {'pin_set': true}),
    );
  }

  Future<void> signInWithPin({
    required String email,
    required String pin,
  }) async {
    _validatePin(pin);
    final response = await _client.auth.signInWithPassword(
      email: _validEmail(email),
      password: pin,
    );
    if (response.session == null || response.user == null) {
      throw const AuthFlowException('Email or PIN is incorrect.');
    }
  }

  Future<Map<String, dynamic>?> loadProfile() async {
    final id = userId;
    if (id == null) return null;
    final value = await _client
        .from('profiles')
        .select('id,email,first_name,last_name,full_name,egov_verified')
        .eq('id', id)
        .maybeSingle();
    return value == null ? null : Map<String, dynamic>.from(value);
  }

  Future<void> signOut() => _client.auth.signOut();

  String _validEmail(String value) {
    final email = value.trim().toLowerCase();
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      throw const AuthFlowException('Enter a valid email address.');
    }
    return email;
  }

  void _validatePin(String pin) {
    if (!RegExp(r'^\d{6}$').hasMatch(pin)) {
      throw const AuthFlowException('PIN must contain exactly 6 digits.');
    }
  }
}

class AuthFlowException implements Exception {
  const AuthFlowException(this.message);

  final String message;

  @override
  String toString() => message;
}
