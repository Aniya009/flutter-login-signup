import 'package:supabase_flutter/supabase_flutter.dart';

enum SignUpResult {
  signedIn,
  emailConfirmationRequired,
}

class AuthService {
  AuthService._();

  static final AuthService _instance = AuthService._();

  factory AuthService() => _instance;

  GoTrueClient get _auth => Supabase.instance.client.auth;

  Future<SignUpResult> signUp(String email, String password) async {
    try {
      final AuthResponse response = await _auth.signUp(
        email: email,
        password: password,
      );
      if (response.user == null) {
        throw 'Sign up failed. Please check your details and try again.';
      }
      if (_isEmailAlreadyRegistered(response.user!)) {
        await _auth.signOut();
        throw 'This email is already registered. Please use Login instead.';
      }
      if (response.session == null) {
        await _auth.signOut();
        return SignUpResult.emailConfirmationRequired;
      }
      return SignUpResult.signedIn;
    } on AuthException catch (e) {
      throw _mapSignUpAuthException(e);
    } catch (e) {
      throw _readableAuthError(e, 'Sign up');
    }
  }

  Future<void> signIn(String email, String password) async {
    try {
      final AuthResponse response = await _auth.signInWithPassword(
        email: email,
        password: password,
      );
      if (response.user == null) {
        throw 'Sign in failed. Invalid email or password.';
      }
    } on AuthException catch (e) {
      throw e.message;
    } catch (e) {
      throw _readableAuthError(e, 'Sign in');
    }
  }

  bool _isEmailAlreadyRegistered(User user) {
    final List<UserIdentity>? identities = user.identities;
    return identities == null || identities.isEmpty;
  }

  String _mapSignUpAuthException(AuthException error) {
    const Set<String> duplicateCodes = {
      'user_already_exists',
      'email_exists',
      'identity_already_exists',
    };
    if (error.code != null && duplicateCodes.contains(error.code)) {
      return 'This email is already registered. Please use Login instead.';
    }
    final String lowerMessage = error.message.toLowerCase();
    if (lowerMessage.contains('already registered') ||
        lowerMessage.contains('already exists')) {
      return 'This email is already registered. Please use Login instead.';
    }
    if (error.code == 'over_email_send_rate_limit' ||
        lowerMessage.contains('rate limit')) {
      return 'Too many confirmation emails sent. Wait about an hour or turn off email confirmation in Supabase for local testing.';
    }
    return error.message;
  }

  String _readableAuthError(Object error, String action) {
    final String message = error.toString();
    if (message.contains('404') || message.contains('empty response')) {
      return '$action failed: cannot reach Supabase. Check SUPABASE_URL in .env, then stop the app and run "flutter run -d chrome" again (hot reload does not reload .env).';
    }
    return message;
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }
}
