import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../config.dart';
import '../services/gemini_service.dart';
import '../services/pdf_service.dart';
import '../services/supabase_service.dart';

class AppProvider with ChangeNotifier {
  final GeminiService _geminiService = GeminiService();
  final SupabaseService _supabaseService = SupabaseService();

  String? _currentCVText;
  String? _currentCVFileName;
  String? _currentCVId;
  bool _isLoading = false;
  String? _errorMessage;
  int _usageCount = 0;

  String? get currentCVText => _currentCVText;
  String? get currentCVFileName => _currentCVFileName;
  String? get currentCVId => _currentCVId;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  int get usageCount => _usageCount;

  void setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void setError(String? message) {
    _errorMessage = message;
    notifyListeners();
  }

  void incrementUsage() {
    _usageCount++;
    notifyListeners();

    // Guardar métricas de uso en Supabase
    if (AppConfig.hasSupabaseConfig) {
      try {
        _supabaseService.saveUsageMetrics(_usageCount);
      } catch (e) {
        print('Error al guardar métricas de uso en Supabase: $e');
      }
    }
  }

  Future<void> loadCVFromPdfBytes(Uint8List bytes, String fileName) async {
    try {
      setLoading(true);
      setError(null);
      _currentCVText = await PdfService.extractTextFromPdfBytes(bytes);
      _currentCVFileName = fileName;

      // Guardar CV en Supabase
      if (AppConfig.hasSupabaseConfig) {
        try {
          _currentCVId = await _supabaseService.saveCV(
            'user_${DateTime.now().millisecondsSinceEpoch}', // ID de usuario temporal
            _currentCVText!,
            fileName,
            bytes,
          );
        } catch (e) {
          print('Error al guardar CV en Supabase: $e');
        }
      }

      notifyListeners();
    } catch (e) {
      setError('Error al cargar el PDF: $e');
    } finally {
      setLoading(false);
    }
  }

  void loadCVFromText(String text) {
    _currentCVText = text;
    _currentCVFileName = 'texto_manual.txt';
    notifyListeners();
  }

  Future<String> analyzeCV() async {
    if (_currentCVText == null || _currentCVText!.isEmpty) {
      setError('No hay CV cargado para analizar');
      throw Exception('No hay CV cargado para analizar');
    }

    try {
      setLoading(true);
      setError(null);
      final result = await _geminiService.analyzeCV(_currentCVText!);

      // Guardar análisis en Supabase
      if (AppConfig.hasSupabaseConfig && _currentCVId != null) {
        try {
          await _supabaseService.saveAnalysis(
            _currentCVId!,
            'cv_analysis',
            result,
          );
          incrementUsage();
        } catch (e) {
          print('Error al guardar análisis en Supabase: $e');
        }
      }

      return result;
    } catch (e) {
      final errorMsg = e.toString().contains('API key')
          ? 'Por favor, configura tu API key de Gemini en Configuración'
          : 'Error al analizar el CV: $e';
      setError(errorMsg);
      return 'Error: $errorMsg';
    } finally {
      setLoading(false);
    }
  }

  Future<String> compareWithJob(String jobDescription) async {
    if (_currentCVText == null || _currentCVText!.isEmpty) {
      setError('No hay CV cargado para comparar');
      throw Exception('No hay CV cargado para comparar');
    }

    try {
      setLoading(true);
      setError(null);
      final result =
          await _geminiService.compareWithJob(_currentCVText!, jobDescription);

      // Guardar comparación en Supabase
      if (AppConfig.hasSupabaseConfig && _currentCVId != null) {
        try {
          await _supabaseService.saveAnalysis(
            _currentCVId!,
            'job_comparison',
            result,
          );
          incrementUsage();
        } catch (e) {
          print('Error al guardar comparación en Supabase: $e');
        }
      }

      return result;
    } catch (e) {
      final errorMsg = e.toString().contains('API key')
          ? 'Por favor, configura tu API key de Gemini en Configuración'
          : 'Error al comparar con la oferta: $e';
      setError(errorMsg);
      return 'Error: $errorMsg';
    } finally {
      setLoading(false);
    }
  }

  Future<List<String>> generateInterviewQuestions(String jobTitle) async {
    if (_currentCVText == null || _currentCVText!.isEmpty) {
      setError('No hay CV cargado');
      throw Exception('No hay CV cargado');
    }

    try {
      setLoading(true);
      setError(null);
      final questions = await _geminiService.generateInterviewQuestions(
          _currentCVText!, jobTitle);

      // Guardar sesión de entrevista en Supabase
      if (AppConfig.hasSupabaseConfig && _currentCVId != null) {
        try {
          await _supabaseService.saveInterviewSession(
            _currentCVId!,
            jobTitle,
            {
              'questions': questions,
              'generated_at': DateTime.now().toIso8601String(),
            },
          );
          incrementUsage();
        } catch (e) {
          print('Error al guardar sesión de entrevista en Supabase: $e');
        }
      }

      return questions;
    } catch (e) {
      final errorMsg = e.toString().contains('API key')
          ? 'Por favor, configura tu API key de Gemini en Configuración'
          : 'Error al generar preguntas: $e';
      setError(errorMsg);
      return ['Error: $errorMsg'];
    } finally {
      setLoading(false);
    }
  }

  Future<String> evaluateAnswer(String question, String answer) async {
    if (_currentCVText == null || _currentCVText!.isEmpty) {
      setError('No hay CV cargado');
      throw Exception('No hay CV cargado');
    }

    try {
      setLoading(true);
      setError(null);
      final evaluation = await _geminiService.evaluateAnswer(
          question, answer, _currentCVText!);

      // Guardar evaluación en Supabase
      if (AppConfig.hasSupabaseConfig && _currentCVId != null) {
        try {
          await _supabaseService.saveAnalysis(
            _currentCVId!,
            'interview_evaluation',
            evaluation,
          );
          incrementUsage();
        } catch (e) {
          print('Error al guardar evaluación en Supabase: $e');
        }
      }

      return evaluation;
    } catch (e) {
      final errorMsg = e.toString().contains('API key')
          ? 'Por favor, configura tu API key de Gemini en Configuración'
          : 'Error al evaluar la respuesta: $e';
      setError(errorMsg);
      return 'Error: $errorMsg';
    } finally {
      setLoading(false);
    }
  }

  Future<String> analyzeCVWithCustomPrompt(String prompt) async {
    try {
      setLoading(true);
      setError(null);
      final result = await _geminiService.analyzeCVWithCustomPrompt(prompt);

      // Guardar análisis en Supabase
      if (AppConfig.hasSupabaseConfig && _currentCVId != null) {
        try {
          await _supabaseService.saveAnalysis(
            _currentCVId!,
            'custom_analysis',
            result,
          );
          incrementUsage();
        } catch (e) {
          print('Error al guardar análisis personalizado en Supabase: $e');
        }
      }

      return result;
    } catch (e) {
      final errorMsg = e.toString().contains('API key')
          ? 'Por favor, configura tu API key de Gemini en Configuración'
          : 'Error al analizar: $e';
      setError(errorMsg);
      return 'Error: $errorMsg';
    } finally {
      setLoading(false);
    }
  }

  void clearCV() {
    _currentCVText = null;
    _currentCVFileName = null;
    _currentCVId = null;
    _errorMessage = null;
    notifyListeners();
  }
}
