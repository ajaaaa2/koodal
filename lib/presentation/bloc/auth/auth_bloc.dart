// lib/presentation/bloc/auth/auth_bloc.dart

// --- 1. ADD THESE IMPORTS ---
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_application_1/core/services/auth_storage.dart';
import 'package:flutter_application_1/core/utils/constants.dart'; // <-- Your new constants file
// ----------------------------

import 'package:flutter_application_1/presentation/bloc/auth/auth_event.dart';
import 'package:flutter_application_1/presentation/bloc/auth/auth_state.dart'
    show
        AuthState,
        AuthInitial,
        AuthLoading,
        AuthAuthenticated,
        AuthError,
        AuthUnauthenticated;
import 'package:flutter_bloc/flutter_bloc.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  // --- 2. ADD THE AUTH STORAGE SERVICE ---
  final AuthStorage _authStorage = AuthStorage();
  // We also need an http client
  final http.Client _httpClient = http.Client();

  AuthBloc() : super(AuthInitial()) {
    on<LoginEvent>(_onLogin);
    on<SignUpEvent>(_onSignUp);
    on<LogoutEvent>(_onLogout);

    // You can add an event here to check if user is already logged in on app start
    // e.g., on<CheckAuthStatus>(_onCheckAuthStatus);
  }

  // --- 3. REPLACE _onLogin ---
  Future<void> _onLogin(LoginEvent event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      final response = await _httpClient.post(
        Uri.parse('${AppConstants.baseUrl}/auth/login'), // <-- Use constant
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': event.email, 'password': event.password}),
      );

      final responseBody = jsonDecode(response.body);

      if (response.statusCode == 200) {
        // Backend returns id, token, etc.
        final String token = responseBody['token'];
        final String userId = responseBody['id']
            .toString(); // Backend returns id as int

        // Save token and user ID
        await _authStorage.saveTokenAndId(token, userId);

        emit(AuthAuthenticated(userId));
      } else {
        // Use message from backend response
        emit(AuthError(responseBody['message'] ?? 'Login Failed'));
      }
    } catch (e) {
      // Handle network errors or server being down
      emit(AuthError('Failed to connect to server. Is it running?'));
    }
  }

  // --- 4. REPLACE _onSignUp ---
  Future<void> _onSignUp(SignUpEvent event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      // Your backend registration API
      final response = await _httpClient.post(
        Uri.parse('${AppConstants.baseUrl}/auth/register'), // <-- Use constant
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'name': event.email.split(
            '@',
          )[0], // Use email prefix as a default name
          'email': event.email,
          'password': event.password,
          // 'interests': [], // This will be handled by the interests_page
        }),
      );

      final responseBody = jsonDecode(response.body);

      if (response.statusCode == 201) {
        // 201 Created
        // Backend returns id, token, etc.
        final String token = responseBody['token'];
        final String userId = responseBody['id'].toString();

        await _authStorage.saveTokenAndId(token, userId);

        emit(AuthAuthenticated(userId));
      } else {
        emit(AuthError(responseBody['message'] ?? 'Sign Up Failed'));
      }
    } catch (e) {
      print("!!! AUTH BLOC ERROR: $e");
      emit(AuthError('Failed to connect to server. Is it running?'));
    }
  }

  // --- 5. REPLACE _onLogout ---
  Future<void> _onLogout(LogoutEvent event, Emitter<AuthState> emit) async {
    // No API call needed, just delete local token
    await _authStorage.deleteAll();
    emit(AuthUnauthenticated());
  }

  // --- 6. (Optional) Add a way to check auth status when the app starts ---
  // To do this, you would add a new event to auth_event.dart:
  // class CheckAuthStatus extends AuthEvent {}
  // And then add this handler in your AuthBloc:
  /*
  Future<void> _onCheckAuthStatus(CheckAuthStatus event, Emitter<AuthState> emit) async {
    final userId = await _authStorage.getUserId();
    if (userId != null) {
      emit(AuthAuthenticated(userId));
    } else {
      emit(AuthUnauthenticated());
    }
  }
  */
  // You would dispatch this event in your main.dart or a splash screen.
  // For now, we'll keep it simple.
}
