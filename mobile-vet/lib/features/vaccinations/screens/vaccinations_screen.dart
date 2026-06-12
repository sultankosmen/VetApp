import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/loading_error.dart';
import '../../../models/vaccination.dart';
import '../../../services/api_service.dart';
import '../widgets/vaccination_tile.dart';

/// Vaccination tracking with upcoming highlights.
class VaccinationsScreen extends StatefulWidget {
  const VaccinationsScreen({super.key, required this.apiService});

  final ApiService apiService;

  @override
  State<VaccinationsScreen> createState() => _VaccinationsScreenState();
}

class _VaccinationsScreenState extends State<VaccinationsScreen> {
  List<Vaccination> _vaccinations = [];
  bool _loading = true;
  String? _error;
  bool _showUpcomingOnly = false;

  @override
  void initState() {
    super.initState();
    _loadVaccinations();
  }

  Future<void> _loadVaccinations() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final vaccinations = await widget.apiService.getVaccinations();
      if (!mounted) return;
      setState(() {
        _vaccinations = vaccinations;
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

  List<Vaccination> get _filtered {
    if (!_showUpcomingOnly) return _vaccinations;
    return _vaccinations.where((v) => v.isUpcoming()).toList();
  }

  @override
  Widget build(BuildContext context) {
    final upcomingCount =
        _vaccinations.where((v) => v.isUpcoming()).length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Vaccinations'),
        actions: [
          FilterChip(
            label: Text('Upcoming ($upcomingCount)'),
            selected: _showUpcomingOnly,
            onSelected: (value) =>
                setState(() => _showUpcomingOnly = value),
            selectedColor: AppTheme.accentLight,
            checkmarkColor: AppTheme.primaryTeal,
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const LoadingView(message: 'Loading vaccinations...');
    }
    if (_error != null) {
      return ErrorView(message: _error!, onRetry: _loadVaccinations);
    }
    if (_filtered.isEmpty) {
      return EmptyView(
        message: _showUpcomingOnly
            ? 'No upcoming vaccinations in the next 7 days.'
            : 'No vaccination records found.',
        icon: Icons.vaccines,
      );
    }

    return RefreshIndicator(
      onRefresh: _loadVaccinations,
      color: AppTheme.primaryTeal,
      child: ListView.builder(
        padding: const EdgeInsets.only(bottom: 24, top: 8),
        itemCount: _filtered.length,
        itemBuilder: (context, index) =>
            VaccinationTile(vaccination: _filtered[index]),
      ),
    );
  }
}
