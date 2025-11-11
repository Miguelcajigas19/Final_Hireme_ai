import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import '../providers/app_provider.dart';

class InterviewSimulatorScreen extends StatefulWidget {
  const InterviewSimulatorScreen({super.key});

  @override
  State<InterviewSimulatorScreen> createState() =>
      _InterviewSimulatorScreenState();
}

class _InterviewSimulatorScreenState extends State<InterviewSimulatorScreen> {
  final _jobTitleController = TextEditingController();
  final _answerController = TextEditingController();
  List<String>? _questions;
  int _currentQuestionIndex = 0;
  String? _currentEvaluation;
  bool _isGenerating = false;
  bool _isEvaluating = false;

  @override
  void dispose() {
    _jobTitleController.dispose();
    _answerController.dispose();
    super.dispose();
  }

  Future<void> _generateQuestions() async {
    if (_jobTitleController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Por favor, ingresa un título de puesto')),
      );
      return;
    }

    setState(() {
      _isGenerating = true;
    });

    try {
      final questions = await context
          .read<AppProvider>()
          .generateInterviewQuestions(_jobTitleController.text);
      setState(() {
        _questions = questions;
        _currentQuestionIndex = 0;
        _currentEvaluation = null;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      setState(() {
        _isGenerating = false;
      });
    }
  }

  Future<void> _evaluateAnswer() async {
    if (_answerController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Por favor, escribe una respuesta')),
      );
      return;
    }

    setState(() {
      _isEvaluating = true;
    });

    try {
      final evaluation = await context.read<AppProvider>().evaluateAnswer(
            _questions![_currentQuestionIndex],
            _answerController.text,
          );
      setState(() {
        _currentEvaluation = evaluation;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      setState(() {
        _isEvaluating = false;
      });
    }
  }

  void _nextQuestion() {
    if (_currentQuestionIndex < _questions!.length - 1) {
      setState(() {
        _currentQuestionIndex++;
        _answerController.clear();
        _currentEvaluation = null;
      });
    } else {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('¡Entrevista Completada!'),
          content: const Text(
              'Has respondido todas las preguntas. ¿Quieres generar una nueva entrevista?'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                Navigator.pop(context);
              },
              child: const Text('Salir'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                setState(() {
                  _questions = null;
                  _jobTitleController.clear();
                  _answerController.clear();
                  _currentEvaluation = null;
                });
              },
              child: const Text('Nueva Entrevista'),
            ),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Simulador de Entrevistas'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: _questions == null ? _buildSetupView() : _buildInterviewView(),
      ),
    );
  }

  Widget _buildSetupView() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Icon(
          Icons.psychology_outlined,
          size: 80,
          color: Colors.teal,
        ),
        const SizedBox(height: 16),
        const Text(
          'Simulador de Entrevistas',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        const Text(
          'Practica tus respuestas y recibe feedback de IA',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.grey),
        ),
        const SizedBox(height: 40),
        const Text(
          'Título del puesto',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _jobTitleController,
          decoration: const InputDecoration(
            hintText: 'Ej: Desarrollador Full Stack, Product Manager, etc.',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 24),
        if (_isGenerating)
          const Center(
            child: Column(
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 8),
                Text('Generando preguntas...',
                    style: TextStyle(color: Colors.grey)),
              ],
            ),
          )
        else
          ElevatedButton.icon(
            onPressed: _generateQuestions,
            icon: const Icon(Icons.play_arrow),
            label: const Text('Iniciar Simulación'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.all(16),
              backgroundColor: Colors.teal,
              foregroundColor: Colors.white,
            ),
          ),
      ],
    );
  }

  Widget _buildInterviewView() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LinearProgressIndicator(
          value: (_currentQuestionIndex + 1) / _questions!.length,
          backgroundColor: Colors.grey[300],
          valueColor: const AlwaysStoppedAnimation<Color>(Colors.teal),
        ),
        const SizedBox(height: 8),
        Text(
          'Pregunta ${_currentQuestionIndex + 1} de ${_questions!.length}',
          style: const TextStyle(color: Colors.grey, fontSize: 12),
        ),
        const SizedBox(height: 16),
        Card(
          color: Colors.teal.shade50,
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              _questions![_currentQuestionIndex],
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
            ),
          ),
        ),
        const SizedBox(height: 16),
        if (_currentEvaluation == null) ...[
          const Text(
            'Tu respuesta:',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _answerController,
            maxLines: 6,
            decoration: const InputDecoration(
              hintText: 'Escribe tu respuesta aquí...',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          if (_isEvaluating)
            const Center(
              child: Column(
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 8),
                  Text('Evaluando respuesta...',
                      style: TextStyle(color: Colors.grey)),
                ],
              ),
            )
          else
            ElevatedButton.icon(
              onPressed: _evaluateAnswer,
              icon: const Icon(Icons.check),
              label: const Text('Evaluar Respuesta'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.all(16),
                backgroundColor: Colors.teal,
                foregroundColor: Colors.white,
              ),
            ),
        ] else ...[
          const Text(
            'Evaluación:',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Markdown(
                  data: _currentEvaluation!,
                  selectable: true,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: _nextQuestion,
            icon: const Icon(Icons.arrow_forward),
            label: Text(_currentQuestionIndex < _questions!.length - 1
                ? 'Siguiente Pregunta'
                : 'Finalizar'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.all(16),
              backgroundColor: Colors.teal,
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ],
    );
  }
}
