import 'package:google_generative_ai/google_generative_ai.dart';

import '../config.dart';

class GeminiService {
  GenerativeModel? _model;

  GenerativeModel get model {
    if (_model == null) {
      if (!AppConfig.hasGeminiKey) {
        throw Exception('Gemini API key no configurada');
      }
      _model = GenerativeModel(
        model: 'gemini-2.0-flash-exp',
        apiKey: AppConfig.geminiApiKey,
      );
    }
    return _model!;
  }

  Future<String> analyzeCV(String cvText) async {
    final prompt = '''
Analiza el siguiente CV y proporciona un análisis detallado:

CV:
$cvText

Por favor proporciona:
1. Puntos fuertes del CV
2. Áreas de mejora
3. Sugerencias específicas para mejorar cada sección
4. Palabras clave que faltan para roles profesionales
5. Formato y estructura recomendados

Formato la respuesta en Markdown.
''';

    final content = [Content.text(prompt)];
    final response = await model.generateContent(content);
    return response.text ?? 'No se pudo generar el análisis.';
  }

  Future<String> improveCV(String cvText, String section) async {
    final prompt = '''
Reescribe la siguiente sección del CV para mejorarla:

Sección: $section

Contenido actual:
$cvText

Proporciona una versión mejorada que sea:
- Más profesional
- Con verbos de acción
- Cuantificada cuando sea posible
- Orientada a resultados
- ATS-friendly (optimizada para sistemas de seguimiento de candidatos)
''';

    final content = [Content.text(prompt)];
    final response = await model.generateContent(content);
    return response.text ?? 'No se pudo mejorar la sección.';
  }

  Future<String> compareWithJob(String cvText, String jobDescription) async {
    final prompt = '''
Compara el siguiente CV con la descripción del puesto de trabajo:

CV:
$cvText

Descripción del puesto:
$jobDescription

Proporciona:
1. Porcentaje de coincidencia (estimado)
2. Habilidades que coinciden
3. Habilidades que faltan
4. Experiencias relevantes del CV
5. Recomendaciones específicas para adaptar el CV a este puesto
6. Palabras clave del puesto que deberían incluirse en el CV

Formato la respuesta en Markdown.
''';

    final content = [Content.text(prompt)];
    final response = await model.generateContent(content);
    return response.text ?? 'No se pudo comparar.';
  }

  Future<List<String>> generateInterviewQuestions(
      String cvText, String jobTitle) async {
    final prompt = '''
Basándote en este CV y el puesto de "$jobTitle", genera 5 preguntas de entrevista desafiantes pero realistas:

CV:
$cvText

Proporciona solo las preguntas, una por línea, sin numeración.
''';

    final content = [Content.text(prompt)];
    final response = await model.generateContent(content);
    final text = response.text ?? '';
    return text
        .split('\n')
        .where((line) => line.trim().isNotEmpty)
        .map((line) => line.replaceAll(RegExp(r'^\d+\.\s*'), '').trim())
        .toList();
  }

  Future<String> evaluateAnswer(
      String question, String answer, String cvText) async {
    final prompt = '''
Evalúa esta respuesta a una pregunta de entrevista:

Pregunta: $question

Respuesta del candidato: $answer

Contexto del CV:
$cvText

Proporciona:
1. Puntuación (1-10)
2. Puntos fuertes de la respuesta
3. Áreas de mejora
4. Sugerencia de una mejor respuesta
5. Consejos para mejorar la técnica de respuesta

Formato la respuesta en Markdown.
''';

    final content = [Content.text(prompt)];
    final response = await model.generateContent(content);
    return response.text ?? 'No se pudo evaluar la respuesta.';
  }

  Future<String> analyzeCVWithCustomPrompt(String prompt) async {
    final content = [Content.text(prompt)];
    final response = await model.generateContent(content);
    return response.text ?? 'No se pudo generar el análisis.';
  }
}
