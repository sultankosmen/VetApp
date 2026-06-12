import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/loading_error.dart';
import '../../../models/animal.dart';
import '../../../models/vaccination.dart';
import '../../../services/api_service.dart';
import '../../vaccinations/widgets/vaccination_tile.dart';

/// Detailed view for a single animal including vaccination schedule.
class AnimalDetailScreen extends StatefulWidget {
  const AnimalDetailScreen({
    super.key,
    required this.apiService,
    required this.animalId,
    this.initialAnimal,
  });

  final ApiService apiService;
  final int animalId;
  final Animal? initialAnimal;

  @override
  State<AnimalDetailScreen> createState() => _AnimalDetailScreenState();
}

class _AnimalDetailScreenState extends State<AnimalDetailScreen> {
  Animal? _animal;
  List<Vaccination> _vaccinations = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _animal = widget.initialAnimal;
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final results = await Future.wait([
        widget.apiService.getAnimal(widget.animalId),
        widget.apiService.getVaccinationsByAnimal(widget.animalId),
      ]);
      if (!mounted) return;
      setState(() {
        _animal = results[0] as Animal;
        _vaccinations = results[1] as List<Vaccination>;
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
      appBar: AppBar(title: Text(_animal?.name ?? 'Animal Details')),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_loading && _animal == null) {
      return const LoadingView(message: 'Loading details...');
    }
    if (_error != null && _animal == null) {
      return ErrorView(message: _error!, onRetry: _loadData);
    }

    final animal = _animal!;
    return RefreshIndicator(
      onRefresh: _loadData,
      color: AppTheme.primaryTeal,
      child: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          AppCard(
            child: Column(
              children: [
                CircleAvatar(
                  radius: 40,
                  backgroundColor: AppTheme.accentLight,
                  child: const Icon(
                    Icons.pets,
                    size: 40,
                    color: AppTheme.primaryTeal,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  animal.name,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                _infoRow('Species', animal.species),
                _infoRow('Breed', animal.breed),
                _infoRow('Age', '${animal.age} years'),
                _infoRow('Owner ID', '#${animal.ownerId}'),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text(
              'Vaccination Schedule',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryTeal,
                  ),
            ),
          ),
          if (_vaccinations.isEmpty)
            const AppCard(
              child: Text('No vaccination records for this animal.'),
            )
          else
            ..._vaccinations.map(
              (v) => VaccinationTile(vaccination: v),
            ),
        ],
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: TextStyle(
                color: Colors.grey.shade600,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
