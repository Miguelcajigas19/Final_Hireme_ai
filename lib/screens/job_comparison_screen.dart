import 'package:flutter/material.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../providers/app_provider.dart';

class JobComparisonScreen extends StatefulWidget {
  const JobComparisonScreen({super.key});

  @override
  State<JobComparisonScreen> createState() => _JobComparisonScreenState();
}

class _JobComparisonScreenState extends State<JobComparisonScreen> {
  final _jobDescriptionController = TextEditingController();
  final _jobUrlController = TextEditingController();
  String? _comparisonResult;
  bool _isComparing = false;
  bool _isSearchingJobs = false;
  List<Map<String, dynamic>> _jobOffers = [];
  bool _showJobOffers = false;

  @override
  void dispose() {
    _jobDescriptionController.dispose();
    _jobUrlController.dispose();
    super.dispose();
  }

  Future<void> _compareWithJob() async {
    if (_jobDescriptionController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Por favor, ingresa una descripción de trabajo')),
      );
      return;
    }

    setState(() {
      _isComparing = true;
    });

    try {
      final result = await context
          .read<AppProvider>()
          .compareWithJob(_jobDescriptionController.text);
      setState(() {
        _comparisonResult = result;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      setState(() {
        _isComparing = false;
      });
    }
  }

  Future<void> _searchJobOffers() async {
    setState(() {
      _isSearchingJobs = true;
      _jobOffers = [];
    });

    try {
      // Usar Gemini para buscar ofertas de trabajo reales en internet
      final cvText = context.read<AppProvider>().currentCVText;
      if (cvText == null) {
        throw Exception('No hay CV cargado');
      }

      final prompt = '''
Basándote en este CV, busca ofertas de trabajo reales y actuales en internet (LinkedIn, Indeed, Glassdoor, Computrabajo, etc.) que sean relevantes para el perfil del candidato.

CV:
$cvText

Por favor:
1. Busca ofertas de trabajo reales y actuales que coincidan con las habilidades y experiencia del CV
2. Para cada oferta encontrada, proporciona:
   - Título del puesto
   - Empresa
   - Ubicación
   - Salario (si está disponible)
   - Nivel de coincidencia con el CV (porcentaje)
   - Razones por las que es una buena coincidencia
   - Habilidades requeridas que el candidato tiene
   - Habilidades que faltan
   - **Enlace a la oferta**: Proporciona una URL real y funcional de la oferta de trabajo (por ejemplo: https://www.linkedin.com/jobs/view/123456789/)

IMPORTANTE:
- Solo incluye ofertas de trabajo REALES y ACTUALES que existan actualmente en plataformas de empleo.
- No inventes ofertas ni URLs. Si no puedes encontrar ofertas específicas reales, sugiere términos de búsqueda específicos para que el usuario busque manualmente.
- Formatea los enlaces como [Texto del enlace](URL) para que sean clickeables.
- Incluye al menos 3-5 ofertas reales cuando sea posible.

Formato la respuesta en Markdown con secciones claras para cada oferta, usando encabezados y listas.
''';

      final result = await context.read<AppProvider>().analyzeCVWithCustomPrompt(prompt);
      setState(() {
        _comparisonResult = result;
        _showJobOffers = true;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al buscar ofertas: $e')),
        );
      }
    } finally {
      setState(() {
        _isSearchingJobs = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Buscar ofertas'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.blue.shade700,
        elevation: 0,
        shadowColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_comparisonResult == null) ...[
              // Sección para buscar ofertas de trabajo
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [const Color(0xFFE3F2FD), const Color(0xFFBBDEFB)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFF90CAF9)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.search, color: const Color(0xFF1565C0), size: 24),
                        const SizedBox(width: 8),
                        const Text(
                          'Buscar Ofertas de Trabajo',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1565C0)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'La IA buscará automáticamente ofertas de trabajo reales y actuales en plataformas como LinkedIn, Indeed, Glassdoor, Computrabajo, etc., basándose en tu CV',
                      style: TextStyle(color: Color(0xFF424242), fontSize: 13, height: 1.4),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              if (_isSearchingJobs)
                const Center(
                  child: Column(
                    children: [
                      CircularProgressIndicator(),
                      SizedBox(height: 8),
                      Text('Buscando ofertas...',
                          style: TextStyle(color: Colors.grey)),
                    ],
                  ),
                )
              else
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.blue.withOpacity(0.3),
                        spreadRadius: 1,
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: ElevatedButton.icon(
                    onPressed: _searchJobOffers,
                    icon: const Icon(Icons.search),
                    label: const Text('Buscar Ofertas Relevantes'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.all(16),
                      backgroundColor: Colors.blue.shade600,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ),
              const SizedBox(height: 24),
              const Divider(),
              const SizedBox(height: 16),
              // Sección para comparación manual
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF3E0),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFFFCC02)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.compare_arrows, color: const Color(0xFFF57C00), size: 20),
                        const SizedBox(width: 8),
                        const Text(
                          'Comparación Manual',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFFF57C00)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'O pega la descripción de un trabajo específico para analizar',
                      style: TextStyle(color: Color(0xFF424242), fontSize: 12),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: TextField(
                  controller: _jobDescriptionController,
                  maxLines: null,
                  expands: true,
                  textAlignVertical: TextAlignVertical.top,
                  decoration: const InputDecoration(
                    hintText:
                        'Ejemplo:\n\nTítulo: Desarrollador Full Stack\n\nRequisitos:\n- 3+ años de experiencia con React\n- Conocimiento de Node.js\n- Experiencia con bases de datos SQL\n...',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              if (_isComparing)
                const Center(
                  child: Column(
                    children: [
                      CircularProgressIndicator(),
                      SizedBox(height: 8),
                      Text('Comparando...',
                          style: TextStyle(color: Colors.grey)),
                    ],
                  ),
                )
              else
                ElevatedButton.icon(
                  onPressed: _compareWithJob,
                  icon: const Icon(Icons.compare_arrows),
                  label: const Text('Comparar CV con Oferta'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.all(16),
                    backgroundColor: Colors.orange,
                    foregroundColor: Colors.white,
                  ),
                ),
            ] else ...[
              Row(
                children: [
                  Expanded(
                    child: Text(
                      _showJobOffers ? 'Ofertas de Trabajo Encontradas' : 'Resultado de la Comparación',
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () {
                      setState(() {
                        _comparisonResult = null;
                        _showJobOffers = false;
                      });
                    },
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Expanded(
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Markdown(
                      data: _comparisonResult!,
                      selectable: true,
                      onTapLink: (text, href, title) async {
                        if (href != null) {
                          final Uri url = Uri.parse(href);
                          try {
                            await launch(url.toString());
                          } catch (e) {
                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('No se pudo abrir el enlace: $href')),
                              );
                            }
                          }
                        }
                      },
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
