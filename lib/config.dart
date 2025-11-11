import 'package:flutter_dotenv/flutter_dotenv.dart';

class AppConfig {
  // Valores por defecto (fallback) en caso de que .env no esté presente
  static const String _defaultGeminiApiKey =
    'AIzaSyAuAAcTYB5jVqc2iyHMUUZ1Xa2w4-2tiUo';
  static const String _defaultSupabaseUrl =
    'https://legbdccaboelrdzvbrio.supabase.co';
  static const String _defaultSupabaseAnonKey =
    'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImxlZ2JkY2NhYm9lbHJkenZicmlvIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTkxODM2MTEsImV4cCI6MjA3NDc1OTYxMX0.qRZmrctKYKKpgv8nX0e2FpIGTrNI9KVvcl2pwSblkG4';

  static String get _geminiApiKey =>
    dotenv.env['GEMINI_API_KEY']?.isNotEmpty == true
      ? dotenv.env['GEMINI_API_KEY']!
      : _defaultGeminiApiKey;

  static String get _supabaseUrl =>
    dotenv.env['SUPABASE_URL']?.isNotEmpty == true
      ? dotenv.env['SUPABASE_URL']!
      : _defaultSupabaseUrl;

  static String get _supabaseAnonKey =>
    dotenv.env['SUPABASE_ANON_KEY']?.isNotEmpty == true
      ? dotenv.env['SUPABASE_ANON_KEY']!
      : _defaultSupabaseAnonKey;

  static bool get hasGeminiKey => _geminiApiKey.isNotEmpty;
  static bool get hasSupabaseConfig =>
    _supabaseUrl.isNotEmpty && _supabaseAnonKey.isNotEmpty;

  static String get geminiApiKey => _geminiApiKey;

  static String get supabaseUrl => _supabaseUrl;

  static String get supabaseAnonKey => _supabaseAnonKey;
}
