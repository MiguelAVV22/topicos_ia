import 'package:flutter/material.dart';
import 'dart:convert';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Modelo IA',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const ModelDemoPage(),
    );
  }
}

class ModelDemoPage extends StatefulWidget {
  const ModelDemoPage({super.key});

  @override
  State<ModelDemoPage> createState() => _ModelDemoPageState();
}

class _ModelDemoPageState extends State<ModelDemoPage> {
  final TextEditingController _promptController = TextEditingController();
  bool _isLoading = false;
  String? _jsonResult;

  void _submitPrompt() async {
    final prompt = _promptController.text;
    if (prompt.isEmpty) return;

    setState(() {
      _isLoading = true;
      _jsonResult = null;
    });

    // Simulamos un tiempo de espera para representar el procesamiento del modelo
    await Future.delayed(const Duration(seconds: 2));

    // Simulamos una respuesta JSON del modelo local (por ejemplo llama-cpp-python)
    final mockResponse = {
      "status": "success",
      "model": "llama-cpp-python",
      "prompt": prompt,
      "response": {
        "text": "Esta es una respuesta generada a partir de tu petición: $prompt",
        "tokens_used": 42,
        "finish_reason": "stop"
      },
      "metadata": {
        "temperature": 0.7,
        "max_tokens": 256
      }
    };

    setState(() {
      _isLoading = false;
      // Formateamos el JSON para que se vea bien ordenado (con indentación)
      _jsonResult = const JsonEncoder.withIndent('  ').convert(mockResponse);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Interacción con Modelo IA'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Prueba el modelo enviando una petición:',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _promptController,
              decoration: const InputDecoration(
                labelText: 'Introduce tu petición',
                border: OutlineInputBorder(),
                hintText: 'Ej. ¿Cuál es el sentido de la vida?',
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _isLoading ? null : _submitPrompt,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.all(16.0),
              ),
              child: _isLoading 
                  ? const SizedBox(
                      height: 20, 
                      width: 20, 
                      child: CircularProgressIndicator(strokeWidth: 2)
                    )
                  : const Text('Enviar Petición', style: TextStyle(fontSize: 16)),
            ),
            const SizedBox(height: 24),
            const Text(
              'Respuesta del Modelo (Formato JSON):',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: SingleChildScrollView(
                  child: _jsonResult == null
                      ? const Text(
                          'El JSON de respuesta aparecerá aquí una vez que envíes la petición...', 
                          style: TextStyle(color: Colors.grey, fontStyle: FontStyle.italic)
                        )
                      : SelectableText(
                          _jsonResult!,
                          style: const TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 14,
                            color: Colors.black87,
                          ),
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _promptController.dispose();
    super.dispose();
  }
}
