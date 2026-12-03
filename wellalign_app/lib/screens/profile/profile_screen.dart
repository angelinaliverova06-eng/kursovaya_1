import 'package:flutter/material.dart';

import '../../services/api_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _heightController = TextEditingController();
  final _weightController = TextEditingController();
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  void _loadProfile() async {
    try {
      final data = await ApiService.getProfile();
      if (mounted) {
        setState(() {
          if (data != null) {
            _firstNameController.text = data['profile']['first_name'] ?? '';
            _lastNameController.text = data['profile']['last_name'] ?? '';
            _heightController.text =
                data['profile']['height']?.toString() ?? '';
            _weightController.text =
                data['profile']['weight']?.toString() ?? '';
          }
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Сессия истекла. Нажмите "Выйти" и зайдите снова.'),
          ),
        );
      }
    }
  }

  void _saveProfile() async {
    final success = await ApiService.updateProfile({
      "first_name": _firstNameController.text,
      "last_name": _lastNameController.text,
      "height": double.tryParse(_heightController.text) ?? 0,
      "weight": double.tryParse(_weightController.text) ?? 0,
    });

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(success ? 'Данные сохранены!' : 'Ошибка сохранения'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return const Center(child: CircularProgressIndicator());

    return Scaffold(
      appBar: AppBar(title: const Text('Личный кабинет')),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          const Text(
            'Личная информация',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 15),
          TextField(
            controller: _firstNameController,
            decoration: const InputDecoration(labelText: 'Имя'),
          ),
          TextField(
            controller: _lastNameController,
            decoration: const InputDecoration(labelText: 'Фамилия'),
          ),
          const SizedBox(height: 20),
          const Text(
            'Антропометрия (для ИИ)',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 15),
          TextField(
            controller: _heightController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Рост (см)'),
          ),
          TextField(
            controller: _weightController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Вес (кг)'),
          ),
          const SizedBox(height: 30),
          ElevatedButton.icon(
            onPressed: _saveProfile,
            icon: const Icon(Icons.save),
            label: const Text('Сохранить изменения'),
          ),
        ],
      ),
    );
  }
}
