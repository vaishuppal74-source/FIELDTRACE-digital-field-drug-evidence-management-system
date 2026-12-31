
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../domain/entities/officer.dart';

class AuthException implements Exception {
  final String message;

  AuthException(this.message);

  @override
  String toString() => message;
}

class AuthService {
  final SupabaseClient _supabase = Supabase.instance.client;

  Future<Officer> login({
    required String badgeNumber,
    required String password,
  }) async {
    if (badgeNumber.trim().isEmpty || password.isEmpty) {
      throw AuthException(
        'Badge number and password are required.',
      );
    }

    try {
      final response = await _supabase.functions.invoke(
        'badge-login',
        body: {
          'badge_number': badgeNumber.trim().toUpperCase(),
          'password': password,
        },
      );

      final result = Map<String, dynamic>.from(
        response.data as Map,
      );

      final refreshToken = result['refresh_token']?.toString();

      if (refreshToken == null || refreshToken.isEmpty) {
        throw AuthException(
          'Authentication failed. Please try again.',
        );
      }

      await _supabase.auth.setSession(refreshToken);

      return await _loadOfficerProfile();
    } on AuthException {
      rethrow;
    } on FunctionException {
      throw AuthException(
        'Invalid Badge/KGID or password, or account not verified.',
      );
    } on PostgrestException {
      throw AuthException(
        'Officer profile could not be loaded. Contact the administrator.',
      );
    } catch (_) {
      throw AuthException(
        'Unable to sign in. Check your connection and try again.',
      );
    }
  }

  /// Restores an existing authenticated officer session.
  Future<Officer?> getCurrentOfficer() async {
    final user = _supabase.auth.currentUser;

    if (user == null) {
      return null;
    }

    try {
      return await _loadOfficerProfile();
    } catch (_) {
      return null;
    }
  }

  /// Loads the currently authenticated officer's profile.
  Future<Officer> _loadOfficerProfile() async {
    final user = _supabase.auth.currentUser;

    if (user == null) {
      throw AuthException(
        'No active officer session found.',
      );
    }

    final profile = await _supabase
        .from('officers')
        .select()
        .eq('id', user.id)
        .single();

    return Officer(
      id: profile['id'].toString(),
      badgeNumber: profile['badge_number'].toString(),
      fullName: profile['full_name'].toString(),
      rank: profile['rank_role'].toString(),
      department: profile['station_code'].toString(),
    );
  }

  Future<void> logout() async {
    await _supabase.auth.signOut();
  }
}
