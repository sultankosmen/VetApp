import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/loading_error.dart';
import '../../../models/animal.dart';
import '../../../services/api_service.dart';
import 'animal_detail_screen.dart';

/// Lists all animals fetched from the API.
class AnimalsListScreen extends StatefulWidget {
  const AnimalsListScreen({super.key, required this.apiService});

  final ApiService apiService;

  @override
  State<AnimalsListScreen> createState() => _AnimalsListScreenState();
}

class _AnimalsListScreenState extends State<AnimalsListScreen> {
  List<Animal> _animals = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadAnimals();
  }

  Future<void> _loadAnimals() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final animals = await widget.apiService.getAnimals();
      if (!mounted) return;
      setState(() {
        _animals = animals;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Animals')),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_loading) return const LoadingView(message: 'Loading animals...');
    if (_error != null) {
      return ErrorView(message: _error!, onRetry: _loadAnimals);
    }
    if (_animals.isEmpty) {
      return const EmptyView(
        message: 'No animals registered yet.',
        icon: Icons.pets,
      );
    }

    return RefreshIndicator(
      onRefresh: _loadAnimals,
      color: AppTheme.primaryTeal,
      child: ListView.builder(
        padding: const EdgeInsets.only(bottom: 24, top: 8),
        itemCount: _animals.length,
        itemBuilder: (context, index) {
          final animal = _animals[index];
          return AppCard(
            onTap: () => _openDetail(animal),
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: AppTheme.accentLight,
                  radius: 28,
                  child: Icon(
                    _speciesIcon(animal.species),
                    color: AppTheme.primaryTeal,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        animal.name,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${animal.species} • ${animal.breed}',
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 14,
                        ),
                      ),
                      Text(
                        'Age: ${animal.age} yrs • Owner #${animal.ownerId}',
                        style: TextStyle(
                          color: Colors.grey.shade500,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, color: AppTheme.primaryTeal),
              ],
            ),
          );
        },
      ),
    );
  }

  void _openDetail(Animal animal) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AnimalDetailScreen(
          apiService: widget.apiService,
          animalId: animal.id,
          initialAnimal: animal,
        ),
      ),
    );
  }

  IconData _speciesIcon(String species) {
    final lower = species.toLowerCase();
    if (lower.contains('dog')) return Icons.pets;
    if (lower.contains('cat')) return Icons.cruelty_free;
    if (lower.contains('bird')) return Icons.flutter_dash;
    return Icons.pets;
  }
}
