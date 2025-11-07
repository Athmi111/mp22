import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mime/mime.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import 'package:http/http.dart' as http;

import 'env.dart';
import 'models/food_item.dart';
import 'state/calories_provider.dart';

class CalorieScanner extends StatefulWidget {
  const CalorieScanner({super.key});

  @override
  State<CalorieScanner> createState() => _CalorieScannerState();
}

class _CalorieScannerState extends State<CalorieScanner> {
  final ImagePicker _picker = ImagePicker();
  final Uuid _uuid = const Uuid();

  File? _image;
  bool _loading = false;
  List<_ScanItem> _results = [];
  MealType _meal = MealType.lunch;

  // Models to try in v1 first (newest first)
  static const _modelsV1 = <String>[
    'gemini-1.5-flash-latest',
    'gemini-1.5-flash',
    'gemini-1.5-pro',
  ];

  // Legacy models to try in v1beta
  static const _modelsV1beta = <String>[
    'gemini-pro-vision',
    'gemini-pro',
    'gemini-1.5-flash',
    'gemini-1.5-pro',
  ];

  Future<void> _pick(ImageSource source) async {
    try {
      final x = await _picker.pickImage(
        source: source,
        imageQuality: 85,
        maxWidth: 2000,
      );
      if (x == null) return;
      setState(() {
        _image = File(x.path);
        _results = [];
      });
    } catch (e) {
      _toast('Could not pick image: $e');
    }
  }

  Future<void> _analyze() async {
    if (_image == null) return;
    if (geminiApiKey.isEmpty) {
      _toast('Missing Gemini API key in lib/env.dart');
      return;
    }

    setState(() {
      _loading = true;
      _results = [];
    });

    try {
      // 1) Try SDK (v1) if your plugin actually supports it
      final parsedSdk = await _analyzeWithSdkV1();
      if (parsedSdk.isNotEmpty) {
        setState(() => _results = parsedSdk);
        if (_results.isEmpty) {
          _toast('No foods recognized. Try a clearer photo.');
        }
        return;
      }

      // 2) Try REST v1
      final parsedV1 = await _analyzeWithRest(
        apiVersion: 'v1',
        models: _modelsV1,
      );
      if (parsedV1.isNotEmpty) {
        setState(() => _results = parsedV1);
        if (_results.isEmpty) {
          _toast('No foods recognized. Try a clearer photo.');
        }
        return;
      }

      // 3) Fallback: REST v1beta (legacy keys)
      final parsedV1beta = await _analyzeWithRest(
        apiVersion: 'v1beta',
        models: _modelsV1beta,
      );
      setState(() => _results = parsedV1beta);
      if (_results.isEmpty) _toast('No foods recognized. Try a clearer photo.');
    } catch (e) {
      _toast('Analysis failed: $e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  // ---- SDK v1 path (safe to ignore errors; we fall back) ----
  Future<List<_ScanItem>> _analyzeWithSdkV1() async {
    try {
      final bytes = await _image!.readAsBytes();
      final mime = lookupMimeType(_image!.path) ?? 'image/jpeg';

      const prompt = _prompt;

      GenerativeModel? model;
      for (final name in _modelsV1) {
        try {
          final m = GenerativeModel(
            model: name,
            apiKey: geminiApiKey,
            generationConfig: GenerationConfig(temperature: 0.2),
          );
          await m.generateContent([Content.text('ping')]);
          model = m;
          break;
        } catch (_) {
          /* try next */
        }
      }
      if (model == null) return <_ScanItem>[];

      final response = await model.generateContent([
        Content.multi([TextPart(prompt), DataPart(mime, bytes)]),
      ]);

      final raw = (response.text ?? '').trim();
      return _parseJsonArray(raw);
    } catch (_) {
      return <_ScanItem>[];
    }
  }

  // ---- REST path; tries a list of models on the chosen API version ----
  Future<List<_ScanItem>> _analyzeWithRest({
    required String apiVersion, // 'v1' or 'v1beta'
    required List<String> models,
  }) async {
    final bytes = await _image!.readAsBytes();
    final mime = lookupMimeType(_image!.path) ?? 'image/jpeg';
    final b64 = base64Encode(bytes);

    for (final model in models) {
      final uri = Uri.parse(
        'https://generativelanguage.googleapis.com/$apiVersion/models/$model:generateContent?key=$geminiApiKey',
      );

      final body = {
        "contents": [
          {
            "parts": [
              {"text": _prompt},
              {
                "inline_data": {"mime_type": mime, "data": b64},
              },
            ],
          },
        ],
      };

      final resp = await http.post(
        uri,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(body),
      );

      if (resp.statusCode == 200) {
        final decoded = jsonDecode(resp.body) as Map<String, dynamic>;
        final candidates = decoded['candidates'] as List<dynamic>?;
        if (candidates == null || candidates.isEmpty) return <_ScanItem>[];

        String textOut = '';
        try {
          final content = candidates.first['content'] as Map<String, dynamic>;
          final parts = content['parts'] as List<dynamic>;
          textOut = (parts.first['text'] ?? '').toString();
        } catch (_) {
          /* keep empty */
        }

        final parsed = _parseJsonArray(textOut);
        if (parsed.isNotEmpty) return parsed;
        // If parsed empty, keep trying next model before giving up.
      } else {
        // 404 or unsupported → try next model in the list
        debugPrint(
          'REST $apiVersion $model → ${resp.statusCode}: ${resp.body}',
        );
        continue;
      }
    }
    return <_ScanItem>[];
  }

  List<_ScanItem> _parseJsonArray(String raw) {
    final start = raw.indexOf('[');
    final end = raw.lastIndexOf(']');
    if (start == -1 || end == -1 || end <= start) return [];
    final slice = raw.substring(start, end + 1);

    try {
      final list = jsonDecode(slice);
      if (list is! List) return [];
      return list
          .map<_ScanItem?>((e) {
            if (e is Map<String, dynamic>) {
              final name = (e['name'] ?? '').toString().trim();
              final cRaw = e['calories'];
              final calories = (cRaw is num)
                  ? cRaw.toInt()
                  : int.tryParse('$cRaw') ?? 0;
              if (name.isNotEmpty && calories > 0) {
                return _ScanItem(name: name, calories: calories);
              }
            }
            return null;
          })
          .whereType<_ScanItem>()
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> _saveAll(CaloriesProvider provider) async {
    if (_results.isEmpty) {
      _toast('Nothing to save');
      return;
    }
    final now = DateTime.now();
    for (final r in _results) {
      await provider.add(
        FoodItem(
          id: _uuid.v4(),
          name: r.name,
          calories: r.calories,
          meal: _meal,
          createdAt: now,
        ),
      );
    }
    if (!mounted) return;
    Navigator.pop(context);
  }

  void _toast(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CaloriesProvider>();

    return Scaffold(
      backgroundColor: const Color(0xFF140D2F),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('Scan meal'),
        actions: [
          IconButton(
            icon: const Icon(Icons.check),
            onPressed: _results.isEmpty ? null : () => _saveAll(provider),
            tooltip: 'Save results',
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Container(
              height: 220,
              width: double.infinity,
              alignment: Alignment.center,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFF1D1541),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white24),
              ),
              child: _image == null
                  ? Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.image_outlined,
                          color: Colors.white70,
                          size: 36,
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Pick an image of your meal',
                          style: TextStyle(color: Colors.white70),
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 12,
                          children: [
                            OutlinedButton.icon(
                              onPressed: () => _pick(ImageSource.gallery),
                              icon: const Icon(Icons.photo_library_outlined),
                              label: const Text('Gallery'),
                            ),
                            OutlinedButton.icon(
                              onPressed: () => _pick(ImageSource.camera),
                              icon: const Icon(Icons.photo_camera_outlined),
                              label: const Text('Camera'),
                            ),
                          ],
                        ),
                      ],
                    )
                  : ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.file(
                        _image!,
                        fit: BoxFit.cover,
                        width: double.infinity,
                      ),
                    ),
            ),
            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<MealType>(
                    initialValue: _meal,
                    onChanged: (v) =>
                        setState(() => _meal = v ?? MealType.lunch),
                    decoration: const InputDecoration(
                      labelText: 'Save to meal',
                      filled: true,
                      fillColor: Color(0xFF1D1541),
                      border: OutlineInputBorder(borderSide: BorderSide.none),
                      labelStyle: TextStyle(color: Colors.white70),
                    ),
                    dropdownColor: const Color(0xFF1D1541),
                    items: MealType.values.map((m) {
                      final label =
                          m.name[0].toUpperCase() + m.name.substring(1);
                      return DropdownMenuItem(
                        value: m,
                        child: Text(
                          label,
                          style: const TextStyle(color: Colors.white),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(width: 12),
                ElevatedButton.icon(
                  onPressed: (_image == null || _loading) ? null : _analyze,
                  icon: const Icon(Icons.auto_awesome),
                  label: const Text('Analyze'),
                ),
              ],
            ),

            const SizedBox(height: 12),
            if (_loading) const LinearProgressIndicator(),

            Expanded(
              child: _results.isEmpty
                  ? const Center(
                      child: Text(
                        'No items yet. Pick an image and tap Analyze.',
                        style: TextStyle(color: Colors.white54),
                        textAlign: TextAlign.center,
                      ),
                    )
                  : ListView.separated(
                      itemCount: _results.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (_, i) {
                        final r = _results[i];
                        return Card(
                          color: const Color(0xFF1D1541),
                          child: ListTile(
                            title: Text(
                              r.name,
                              style: const TextStyle(color: Colors.white),
                            ),
                            trailing: Text(
                              '${r.calories} kcal',
                              style: const TextStyle(color: Colors.white70),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ScanItem {
  final String name;
  final int calories;
  const _ScanItem({required this.name, required this.calories});
}

// One place for the prompt text
const String _prompt = '''
Return ONLY a JSON array describing foods and calories in the photo.
Each item: {"name": string, "calories": integer kcal for a typical single serving}.
Example: [{"name":"idli","calories":150},{"name":"sambar","calories":90}]
''';
