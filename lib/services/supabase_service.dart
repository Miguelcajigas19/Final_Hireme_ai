import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../config.dart';

class SupabaseService {
  static Future<void> initialize() async {
    await Supabase.initialize(
      url: AppConfig.supabaseUrl,
      anonKey: AppConfig.supabaseAnonKey,
    );
  }

  static SupabaseClient get client => Supabase.instance.client;

  Future<String> saveCV(String userId, String cvText, String fileName, List<int>? fileBytes) async {
    String? fileUrl;
    if (fileBytes != null) {
      final fileName = 'cv_${DateTime.now().millisecondsSinceEpoch}.pdf';
      await client.storage.from('cvs').uploadBinary(fileName, Uint8List.fromList(fileBytes));
      fileUrl = client.storage.from('cvs').getPublicUrl(fileName);
    }

    final response = await client.from('cvs').insert({
      'user_id': userId,
      'content': cvText,
      'filename': fileName,
      'file_url': fileUrl,
      'created_at': DateTime.now().toIso8601String(),
    }).select('id').single();

    return response['id'] as String;
  }

  Future<List<Map<String, dynamic>>> getUserCVs(String userId) async {
    final response = await client
        .from('cvs')
        .select()
        .eq('user_id', userId)
        .order('created_at', ascending: false);
    return List<Map<String, dynamic>>.from(response);
  }

  Future<void> saveAnalysis(
      String cvId, String analysisType, String result) async {
    await client.from('cv_analyses').insert({
      'cv_id': cvId,
      'analysis_result': result,
      'created_at': DateTime.now().toIso8601String(),
    });
  }

  Future<void> saveInterviewSession(
      String cvId, String jobTitle, Map<String, dynamic> sessionData) async {
    await client.from('interview_sessions').insert({
      'cv_id': cvId,
      'session_data': sessionData.toString(),
      'created_at': DateTime.now().toIso8601String(),
    });
  }

  Future<void> saveUsageMetrics(int usageCount) async {
    await client.from('usage_metrics').insert({
      'action': 'usage_increment',
      'details': 'Usage count: $usageCount',
      'created_at': DateTime.now().toIso8601String(),
    });
  }

  // Authentication methods
  Future<AuthResponse> signUp(String email, String password) async {
    return await client.auth.signUp(
      email: email,
      password: password,
    );
  }

  Future<AuthResponse> signIn(String email, String password) async {
    return await client.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  Future<void> signOut() async {
    await client.auth.signOut();
  }

  User? get currentUser => client.auth.currentUser;

  Stream<AuthState> get authStateChanges => client.auth.onAuthStateChange;
}
