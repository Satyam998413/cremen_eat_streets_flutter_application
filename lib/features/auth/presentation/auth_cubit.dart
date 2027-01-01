import 'package:dio/dio.dart';
import 'package:equatable/equatable.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as sb;
import '../../../core/config/app_config.dart';
import '../../../core/services/firebase_service.dart';

class AuthUser extends Equatable {
  const AuthUser({
    required this.id,
    required this.email,
    required this.fullName,
    this.avatarUrl,
    this.isGuest = false,
  });

  final String id;
  final String email;
  final String fullName;
  final String? avatarUrl;
  final bool isGuest;

  @override
  List<Object?> get props => [id, email, fullName, avatarUrl, isGuest];
}

sealed class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

class AuthInitial extends AuthState {
  const AuthInitial();
}

class AuthLoading extends AuthState {
  const AuthLoading();
}

class AuthUnauthenticated extends AuthState {
  const AuthUnauthenticated({this.errorMessage});
  final String? errorMessage;

  @override
  List<Object?> get props => [errorMessage];
}

class AuthAuthenticated extends AuthState {
  const AuthAuthenticated(this.user);
  final AuthUser user;

  @override
  List<Object?> get props => [user];
}

class AuthCubit extends Cubit<AuthState> {
  AuthCubit() : super(const AuthInitial()) {
    try {
      _authSub = sb.Supabase.instance.client.auth.onAuthStateChange.listen((data) {
        final session = data.session;
        if (session != null && data.event == sb.AuthChangeEvent.signedIn) {
          final user = session.user;
          _ensureProfileSafe(user);
          emit(AuthAuthenticated(_fromSupabaseUser(user)));
        }
      });
    } catch (_) {
      // Skipped in unit tests where Supabase.initialize is not called.
    }
  }

  dynamic _authSub;
  bool _googleInitialized = false;

  @override
  Future<void> close() async {
    await _authSub?.cancel();
    return super.close();
  }

  Future<void> _ensureProfileSafe(sb.User user, {String? idToken}) async {
    final meta = user.userMetadata ?? const <String, dynamic>{};
    final fullName = (meta['full_name'] as String?) ??
        (meta['name'] as String?) ??
        'CremenKart Customer';
    try {
      await sb.Supabase.instance.client.rpc(
        'ensure_customer_profile',
        params: {
          'p_full_name': fullName,
          'p_email': user.email ?? '',
          'p_auth_provider': 'google',
        },
      );
    } catch (_) {}

    try {
      final token = sb.Supabase.instance.client.auth.currentSession?.accessToken;
      await Dio(BaseOptions(baseUrl: AppConfig.apiBaseUrl)).post<void>(
        '/api/auth/mobile-google',
        options: Options(
          headers: token != null ? {'Authorization': 'Bearer $token'} : null,
        ),
        data: {
          'fullName': fullName,
          'idToken': ?idToken,
        },
      );
    } catch (_) {}
  }

  Future<void> checkSession() async {
    emit(const AuthLoading());
    try {
      final sbUser = sb.Supabase.instance.client.auth.currentUser;
      if (sbUser != null) {
        emit(AuthAuthenticated(_fromSupabaseUser(sbUser)));
        return;
      }
      if (FirebaseService.instance.isAvailable) {
        final fbUser = fb.FirebaseAuth.instance.currentUser;
        if (fbUser != null) {
          emit(
            AuthAuthenticated(
              AuthUser(
                id: fbUser.uid,
                email: fbUser.email ?? '',
                fullName: fbUser.displayName ?? 'CremenKart Foodie',
                avatarUrl: fbUser.photoURL,
              ),
            ),
          );
          return;
        }
      }
    } catch (e) {
      debugPrint('Session restore error: $e');
    }
    emit(const AuthUnauthenticated());
  }

  Future<void> _ensureGoogleInitialized() async {
    if (_googleInitialized) return;
    await GoogleSignIn.instance.initialize(
      serverClientId: AppConfig.googleWebClientId,
    );
    _googleInitialized = true;
  }

  /// Single unified Google Sign-In & Sign-Up flow (native account picker, no browser redirect).
  Future<void> signInWithGoogle() async {
    emit(const AuthLoading());
    try {
      await _ensureGoogleInitialized();
      final account = await GoogleSignIn.instance.authenticate();
      final idToken = account.authentication.idToken;
      if (idToken == null || idToken.isEmpty) {
        emit(
          const AuthUnauthenticated(
            errorMessage:
                'Google Sign-In did not return an ID token. Check SHA-1 in Firebase Console.',
          ),
        );
        return;
      }

      String? accessToken;
      try {
        final authz = await account.authorizationClient
            .authorizationForScopes(const ['email', 'profile']);
        accessToken = authz?.accessToken;
      } catch (_) {}

      // 1. Authenticate with Firebase Auth (when google-services.json is configured)
      if (FirebaseService.instance.isAvailable) {
        try {
          final credential = fb.GoogleAuthProvider.credential(
            idToken: idToken,
            accessToken: accessToken,
          );
          await fb.FirebaseAuth.instance.signInWithCredential(credential);
        } catch (e) {
          debugPrint('FirebaseAuth credential sign-in warning: $e');
        }
      }

      // 2. Sync user by email via our API (saves in customer_profiles if new)
      //    and optionally hydrate Supabase session without any browser redirect.
      String resolvedUserId = account.id;
      try {
        final response =
            await sb.Supabase.instance.client.auth.signInWithIdToken(
          provider: sb.OAuthProvider.google,
          idToken: idToken,
          accessToken: accessToken,
        );
        if (response.user != null) {
          resolvedUserId = response.user!.id;
        }
      } catch (e) {
        debugPrint('Supabase signInWithIdToken skipped, using API sync: $e');
      }

      final fullName = account.displayName ?? 'CremenKart Customer';
      final email = account.email;

      try {
        final token =
            sb.Supabase.instance.client.auth.currentSession?.accessToken;
        final apiRes =
            await Dio(BaseOptions(baseUrl: AppConfig.apiBaseUrl)).post<Map<String, dynamic>>(
          '/api/auth/mobile-google/',
          options: Options(
            headers: token != null ? {'Authorization': 'Bearer $token'} : null,
          ),
          data: {
            'fullName': fullName,
            'idToken': idToken,
          },
        );
        final apiUserId = apiRes.data?['user']?['id'] as String?;
        if (apiUserId != null && apiUserId.isNotEmpty) {
          resolvedUserId = apiUserId;
        }
      } catch (e) {
        debugPrint('mobile-google API sync warning: $e');
      }

      await FirebaseService.instance.logLogin(method: 'google');

      emit(
        AuthAuthenticated(
          AuthUser(
            id: resolvedUserId,
            email: email,
            fullName: fullName,
            avatarUrl: account.photoUrl,
          ),
        ),
      );
    } catch (e) {
      debugPrint('GoogleSignIn error: $e');
      final msg = e.toString();
      if (msg.contains('canceled') || msg.contains('cancelled')) {
        emit(
          const AuthUnauthenticated(
            errorMessage:
                'Google Sign-In was cancelled or blocked by missing SHA-1 in Firebase Console.',
          ),
        );
      } else {
        emit(AuthUnauthenticated(errorMessage: 'Google Sign-In failed: $e'));
      }
    }
  }

  void continueAsGuest() {
    emit(
      const AuthAuthenticated(
        AuthUser(
          id: 'guest',
          email: '',
          fullName: 'Guest Foodie',
          isGuest: true,
        ),
      ),
    );
  }

  Future<void> signOut() async {
    emit(const AuthLoading());
    try {
      await GoogleSignIn.instance.signOut();
    } catch (_) {}
    try {
      if (FirebaseService.instance.isAvailable) {
        await fb.FirebaseAuth.instance.signOut();
      }
    } catch (_) {}
    try {
      await sb.Supabase.instance.client.auth.signOut();
    } catch (_) {}
    emit(const AuthUnauthenticated());
  }

  AuthUser _fromSupabaseUser(sb.User user) {
    final meta = user.userMetadata ?? const <String, dynamic>{};
    return AuthUser(
      id: user.id,
      email: user.email ?? '',
      fullName: (meta['full_name'] as String?) ??
          (meta['name'] as String?) ??
          'CremenKart Foodie',
      avatarUrl: meta['avatar_url'] as String?,
    );
  }
}
