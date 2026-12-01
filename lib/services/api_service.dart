import 'dart:async';
import 'package:supabase_flutter/supabase_flutter.dart';

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  final SupabaseClient _supabase = Supabase.instance.client;

  bool get isLoggedIn => _supabase.auth.currentUser != null;

  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final response = await _supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );
      if (response.user == null) {
        throw Exception('Giriş yapılamadı.');
      }
      return {'user': response.user!.toJson()};
    } on AuthException catch (e) {
      if (e.message.contains('Invalid login credentials')) {
        throw Exception('E-posta veya şifre hatalı. Lütfen bilgilerinizi kontrol edin.');
      }
      throw Exception(e.message);
    } catch (e) {
      throw Exception('Bir hata oluştu: $e');
    }
  }

  Future<Map<String, dynamic>> register(
      String fullName, String email, String password) async {
    try {
      final response = await _supabase.auth.signUp(
        email: email,
        password: password,
        data: {'full_name': fullName},
      );
      if (response.user == null) {
        throw Exception('Kayıt olunamadı.');
      }
      return {'user': response.user!.toJson()};
    } on AuthException catch (e) {
      throw Exception(e.message);
    } catch (e) {
      throw Exception('Bir hata oluştu: $e');
    }
  }

  Future<void> logout() async {
    await _supabase.auth.signOut();
  }

  Future<List<dynamic>> fetchCVs() async {
    final userId = _supabase.auth.currentUser?.id;
    if (userId == null) throw Exception('Oturum süresi doldu. Lütfen tekrar giriş yapın.');
    
    final data = await _supabase
        .from('cvs')
        .select()
        .eq('user_id', userId)
        .order('created_at', ascending: false);
    return data;
  }

  Future<Map<String, dynamic>> fetchCVDetail(int id) async {
    final data = await _supabase.from('cvs').select().eq('id', id).single();
    return data;
  }

  Future<Map<String, dynamic>> processLinkedIn(String url) async {
    try {
      final response = await _supabase.functions.invoke(
        'process_linkedin',
        body: {'linkedin_url': url},
      ).timeout(const Duration(seconds: 45));
      if (response.status == 200) {
        return response.data;
      } else {
        throw Exception(response.data['message'] ?? 'Bir hata oluştu');
      }
    } on TimeoutException {
      throw TimeoutException('İşlem zaman aşımına uğradı');
    } catch (e) {
      throw Exception('LinkedIn profili işlenemedi: $e');
    }
  }

  Future<bool> deleteCV(int id) async {
    await _supabase.from('cvs').delete().eq('id', id);
    return true; 
  }

  Future<bool> updateCV(int id, Map<String, dynamic> data) async {
    await _supabase.from('cvs').update(data).eq('id', id);
    return true;
  }

  String getPdfUrl(int id) {
    // TODO: PDF generation should be handled locally or via Supabase Storage
    return 'https://supabase.co/dummy.pdf';
  }

  Future<void> init() async {
    // Initialization is handled in main.dart via Supabase.initialize
  }
}
