import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import '../providers/app_provider.dart';

class CVAnalysisScreen extends StatefulWidget {
  const CVAnalysisScreen({super.key});

  @override
  State<CVAnalysisScreen> createState() => _CVAnalysisScreenState();
}

class _CVAnalysisScreenState extends State<CVAnalysisScreen> {
  String? _analysisResult;
  bool _isAnalyzing = false;

  Future<void> _analyzeCV() async {
    setState(() {
      _isAnalyzing = true;
    });

    try {
      final result = await context.read<AppProvider>().analyzeCV();
      setState(() {
        _analysisResult = result;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      setState(() {
        _isAnalyzing = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Análisis de CV'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_analysisResult == null && !_isAnalyzing) ...[
              const Spacer(),
              const Icon(
                Icons.analytics_outlined,
                size: 80,
                color: Colors.purple,
              ),
              const SizedBox(height: 16),
              const Text(
                'Análisis Inteligente de CV',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'La IA analizará tu CV y te dará\nrecomendaciones personalizadas',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 32),
              ElevatedButton.icon(
                onPressed: _analyzeCV,
                icon: const Icon(Icons.play_arrow),
                label: const Text('Iniciar Análisis'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.all(16),
                  backgroundColor: Colors.purple,
                  foregroundColor: Colors.white,
                ),
              ),
              const Spacer(),
            ] else if (_isAnalyzing) ...[
              const Spacer(),
              const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text(
                      'Analizando tu CV...',
                      style: TextStyle(fontSize: 16, color: Colors.grey),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Esto puede tomar unos segundos',
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ],
                ),
              ),
              const Spacer(),
            ] else if (_analysisResult != null) ...[
              Expanded(
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Markdown(
                      data: _analysisResult!,
                      selectable: true,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () {
                  setState(() {
                    _analysisResult = null;
                  });
                  _analyzeCV();
                },
                icon: const Icon(Icons.refresh),
                label: const Text('Analizar de nuevo'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.all(12),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
