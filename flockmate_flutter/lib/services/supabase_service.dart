import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/models.dart';

class SupabaseService {
  static final _client = Supabase.instance.client;

  // ── AUTH ──────────────────────────────────────────────────────────────────
  static Future<AuthResponse> signIn(String email, String password) =>
      _client.auth.signInWithPassword(email: email, password: password);

  static Future<AuthResponse> signUp(
      String email, String password, String fullName, String role) async {
    final res = await _client.auth.signUp(
      email: email,
      password: password,
      data: {'full_name': fullName, 'role': role},
    );
    if (res.user != null) {
      await _client.from('users').upsert({
        'id': res.user!.id,
        'email': email,
        'full_name': fullName,
        'role': role,
      });
    }
    return res;
  }

  static Future<void> signOut() => _client.auth.signOut();

  static User? get currentUser => _client.auth.currentUser;

  static Stream<AuthState> get authStateChanges =>
      _client.auth.onAuthStateChange;

  // ── USER ROLE ─────────────────────────────────────────────────────────────
  static Future<String?> getUserRole(String userId) async {
    try {
      final data = await _client
          .from('users')
          .select('role')
          .eq('id', userId)
          .single();
      return data['role'] as String?;
    } catch (_) {
      return _client.auth.currentUser?.userMetadata?['role'] as String?;
    }
  }

  // ── CYCLES ────────────────────────────────────────────────────────────────
  static Future<List<Cycle>> getAllCycles() async {
    final data = await _client.from('production_cycles').select('''
      *, growers(id, user_id), farms(name, location)
    ''').order('start_date', ascending: false);
    return (data as List).map((e) => Cycle.fromJson(e)).toList();
  }

  static Future<List<Cycle>> getCyclesByGrowerId(String growerId) async {
    final data = await _client
        .from('production_cycles')
        .select('*, farms(name, location)')
        .eq('grower_id', growerId)
        .order('start_date', ascending: false);
    return (data as List).map((e) => Cycle.fromJson(e)).toList();
  }

  static Future<Map<String, dynamic>> getDashboardStats(
      String? growerId, String role) async {
    try {
      final cyclesQuery = role == 'grower' && growerId != null
          ? _client
              .from('production_cycles')
              .select('id, status, total_chicks, current_birds, mortality_count')
              .eq('grower_id', growerId)
          : _client.from('production_cycles').select(
              'id, status, total_chicks, current_birds, mortality_count');

      final cycles = await cyclesQuery;
      final active = (cycles as List)
          .where((c) => c['status'] == 'active')
          .length;
      final totalBirds = cycles.fold<int>(
          0, (s, c) => s + ((c['current_birds'] ?? 0) as int));
      final totalChicks = cycles.fold<int>(
          0, (s, c) => s + ((c['total_chicks'] ?? 0) as int));
      final mortality = cycles.fold<int>(
          0, (s, c) => s + ((c['mortality_count'] ?? 0) as int));
      final survivalRate =
          totalChicks > 0 ? ((totalBirds / totalChicks) * 100) : 0.0;

      int growersCount = 0;
      if (role != 'grower') {
        final growers =
            await _client.from('growers').select('id');
        growersCount = (growers as List).length;
      }

      return {
        'activeCycles': active,
        'totalBirds': totalBirds,
        'survivalRate': survivalRate,
        'totalCycles': cycles.length,
        'growersCount': growersCount,
        'mortality': mortality,
      };
    } catch (_) {
      return {
        'activeCycles': 0,
        'totalBirds': 0,
        'survivalRate': 0.0,
        'totalCycles': 0,
        'growersCount': 0,
        'mortality': 0,
      };
    }
  }

  // ── CYCLE WRITE ───────────────────────────────────────────────────────────
  static Future<void> createCycle({
    required String name,
    required String startDate,
    required int totalChicks,
    required String growerId,
  }) async {
    await _client.from('production_cycles').insert({
      'name': name,
      'start_date': startDate,
      'total_chicks': totalChicks,
      'current_birds': totalChicks,
      'mortality_count': 0,
      'grower_id': growerId,
      'status': 'active',
    });
  }

  // ── GROWERS ───────────────────────────────────────────────────────────────
  static Future<List<Grower>> getAllGrowers() async {
    final data = await _client.from('growers').select('''
      *, users(full_name, email), farms(name, location)
    ''').order('created_at', ascending: false);
    return (data as List).map((e) => Grower.fromJson(e)).toList();
  }

  static Future<Map<String, dynamic>?> getGrowerByUserId(
      String userId) async {
    try {
      final data = await _client
          .from('growers')
          .select('*')
          .eq('user_id', userId)
          .single();
      return data;
    } catch (_) {
      return null;
    }
  }
}
