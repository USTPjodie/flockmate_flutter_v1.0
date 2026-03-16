import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../services/supabase_service.dart';

class AuthProvider extends ChangeNotifier {
  User? _user;
  String? _role;
  String? _growerId;
  bool _loading = true;

  User? get user => _user;
  String? get role => _role;
  String? get growerId => _growerId;
  bool get loading => _loading;
  bool get isAuthenticated => _user != null;

  AuthProvider() {
    _init();
  }

  void _init() {
    _user = SupabaseService.currentUser;
    if (_user != null) _fetchRole(_user!.id);

    SupabaseService.authStateChanges.listen((state) async {
      _user = state.session?.user;
      if (_user != null) {
        await _fetchRole(_user!.id);
      } else {
        _role = null;
        _growerId = null;
      }
      _loading = false;
      notifyListeners();
    });
  }

  Future<void> _fetchRole(String userId) async {
    _role = await SupabaseService.getUserRole(userId);
    if (_role == 'grower') {
      final growerData = await SupabaseService.getGrowerByUserId(userId);
      _growerId = growerData?['id'] as String?;
    }
    _loading = false;
    notifyListeners();
  }

  Future<String?> signIn(String email, String password) async {
    try {
      final res = await SupabaseService.signIn(email, password);
      if (res.user == null) return 'Invalid credentials';
      return null;
    } on AuthException catch (e) {
      return e.message;
    } catch (e) {
      return 'An error occurred';
    }
  }

  Future<String?> signUp(
      String email, String password, String fullName, String role) async {
    try {
      final res =
          await SupabaseService.signUp(email, password, fullName, role);
      if (res.user == null) return 'Registration failed';
      return null;
    } on AuthException catch (e) {
      return e.message;
    } catch (e) {
      return 'An error occurred';
    }
  }

  Future<void> signOut() async {
    await SupabaseService.signOut();
    _user = null;
    _role = null;
    _growerId = null;
    notifyListeners();
  }

  String get displayName =>
      _user?.userMetadata?['full_name'] as String? ??
      _user?.email ??
      'User';
}
