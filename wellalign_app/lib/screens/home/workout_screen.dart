import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../services/api_service.dart';

class WorkoutScreen extends StatefulWidget {
  const WorkoutScreen({super.key});

  @override
  State<WorkoutScreen> createState() => _WorkoutScreenState();
}

class _WorkoutScreenState extends State<WorkoutScreen> {
  File? _image;
  bool _isLoading = false;
  Map<String, dynamic>? _aiResult;

  Future<void> _pickImage() async {
    final pickedFile = await ImagePicker().pickImage(
      source: ImageSource.gallery,
    );
    if (pickedFile != null) {
      setState(() {
        _image = File(pickedFile.path);
        _aiResult = null;
      });
    }
  }

  Future<void> _analyze() async {
    if (_image == null) return;

    setState(() => _isLoading = true);

    final result = await ApiService.analyzeWorkout(_image!, 'squat');

    setState(() {
      _isLoading = false;
      _aiResult = result;
    });

    if (result == null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ошибка анализа. Проверьте сервера.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('ИИ-Трекер')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Container(
              height: 300,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(12),
              ),
              child: _image != null
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.file(_image!, fit: BoxFit.cover),
                    )
                  : const Center(child: Text('Выберите фото упражнения')),
            ),
            const SizedBox(height: 20),

            ElevatedButton.icon(
              onPressed: _pickImage,
              icon: const Icon(Icons.photo),
              label: const Text('Выбрать фото'),
            ),
            const SizedBox(height: 10),

            ElevatedButton.icon(
              onPressed: _image == null || _isLoading ? null : _analyze,
              icon: const Icon(Icons.analytics),
              label: const Text('Анализировать ИИ'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
              ),
            ),

            const SizedBox(height: 30),

            if (_isLoading) const CircularProgressIndicator(),

            if (_aiResult != null) ...[
              const Text(
                'Результат анализа:',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              Card(
                elevation: 4,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Упражнение: ${_aiResult!['exercise']}',
                        style: const TextStyle(fontSize: 16),
                      ),
                      Text(
                        'Повторений: ${_aiResult!['reps_counted']}',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.green,
                        ),
                      ),
                      Text(
                        'Качество техники: ${(_aiResult!['form_score'] * 100).toStringAsFixed(1)}%',
                      ),
                      const Divider(),
                      const Text(
                        'Ошибки:',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      if (_aiResult!['errors_json'].isEmpty)
                        const Text('Ошибок не найдено! Отличная работа.')
                      else
                        ...(_aiResult!['errors_json'] as List).map(
                          (e) => Text(
                            '• $e',
                            style: const TextStyle(color: Colors.red),
                          ),
                        ),
                    ],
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
