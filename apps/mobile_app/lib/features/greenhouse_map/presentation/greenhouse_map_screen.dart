import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../../core/theme/app_colors.dart';

enum PlantStatus { healthy, warning, infected }

class _Plant {
  final String id;
  final String zone;
  final PlantStatus status;
  final String? disease;
  final double? confidence;
  final String lastScan;

  const _Plant({required this.id, required this.zone, required this.status, this.disease, this.confidence, required this.lastScan});
}

class GreenhouseMapScreen extends StatefulWidget {
  const GreenhouseMapScreen({super.key});

  @override
  State<GreenhouseMapScreen> createState() => _GreenhouseMapScreenState();
}

class _GreenhouseMapScreenState extends State<GreenhouseMapScreen> {
  final _random = Random();

  late final List<_Plant> _plants = _generatePlants();

  List<_Plant> _generatePlants() {
    final statuses = <PlantStatus>[
      ...List.filled(20, PlantStatus.healthy),
      ...List.filled(3, PlantStatus.warning),
      PlantStatus.infected,
    ]..shuffle();

    final zones = ['A', 'A', 'A', 'A', 'A', 'A', 'B', 'B', 'B', 'B', 'B', 'B', 'C', 'C', 'C', 'C', 'C', 'C', 'D', 'D', 'D', 'D', 'D', 'D'];
    final diseases = {'warning': 'Powdery Mildew', 'infected': 'Downy Mildew'};
    final times = ['2 min ago', '5 min ago', '12 min ago', '18 min ago', '30 min ago', '1h ago'];

    return List.generate(24, (i) {
      final s = statuses[i];
      return _Plant(
        id: 'P-${(i + 1).toString().padLeft(2, '0')}',
        zone: zones[i],
        status: s,
        disease: s == PlantStatus.warning ? diseases['warning'] : (s == PlantStatus.infected ? diseases['infected'] : null),
        confidence: s != PlantStatus.healthy ? 0.5 + _random.nextDouble() * 0.45 : null,
        lastScan: times[i % times.length],
      );
    });
  }

  int get _healthyCount => _plants.where((p) => p.status == PlantStatus.healthy).length;
  int get _warningCount => _plants.where((p) => p.status == PlantStatus.warning).length;
  int get _infectedCount => _plants.where((p) => p.status == PlantStatus.infected).length;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: [
                  GestureDetector(
                    onTap: () => context.pop(),
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(14)),
                      child: const Icon(LucideIcons.arrowLeft, size: 20, color: AppColors.textSecondary),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Disease Spread Map', style: TextStyle(color: AppColors.textPrimary, fontSize: 18, fontWeight: FontWeight.w800)),
                        Text('Last updated: ${_plants.first.lastScan}', style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
                      ],
                    ),
                  ),
                ],
              ).animate().fadeIn(duration: 400.ms),

              const SizedBox(height: 20),

              // Legend
              _buildLegend().animate().fadeIn(delay: 200.ms),

              const SizedBox(height: 20),

              // Grid
              Expanded(
                child: GridView.builder(
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 6,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                  ),
                  itemCount: _plants.length,
                  itemBuilder: (context, i) {
                    return _PlantNode(plant: _plants[i], index: i, onTap: () => _showDetail(_plants[i]));
                  },
                ),
              ),

              const SizedBox(height: 12),

              // Summary bar
              _buildSummary().animate().fadeIn(delay: 600.ms).slideY(begin: 0.1),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLegend() {
    return Row(
      children: [
        _legendDot(AppColors.healthy, 'Healthy'),
        const SizedBox(width: 16),
        _legendDot(AppColors.warning, 'Warning'),
        const SizedBox(width: 16),
        _legendDot(AppColors.danger, 'Infected'),
      ],
    );
  }

  Widget _legendDot(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 10, height: 10, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12, fontWeight: FontWeight.w500)),
      ],
    );
  }

  Widget _buildSummary() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.surfaceLight),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _summaryItem('$_healthyCount', 'Healthy', AppColors.healthy),
          Container(width: 1, height: 28, color: AppColors.surfaceLight),
          _summaryItem('$_warningCount', 'Warning', AppColors.warning),
          Container(width: 1, height: 28, color: AppColors.surfaceLight),
          _summaryItem('$_infectedCount', 'Infected', AppColors.danger),
        ],
      ),
    );
  }

  Widget _summaryItem(String val, String label, Color color) {
    return Column(
      children: [
        Text(val, style: TextStyle(color: color, fontSize: 20, fontWeight: FontWeight.w800)),
        Text(label, style: const TextStyle(color: AppColors.textMuted, fontSize: 11)),
      ],
    );
  }

  void _showDetail(_Plant plant) {
    final color = _statusColor(plant.status);
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: AppColors.surfaceLight, borderRadius: BorderRadius.circular(2)))),
              const SizedBox(height: 20),
              Row(children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(14)),
                  child: Icon(LucideIcons.leaf, color: color, size: 24),
                ),
                const SizedBox(width: 14),
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(plant.id, style: const TextStyle(color: AppColors.textPrimary, fontSize: 18, fontWeight: FontWeight.w800)),
                  Text('Zone ${plant.zone} · ${plant.lastScan}', style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                ]),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(8)),
                  child: Text(_statusLabel(plant.status), style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w700)),
                ),
              ]),
              if (plant.disease != null) ...[
                const SizedBox(height: 16),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Detected: ${plant.disease!}', style: const TextStyle(color: AppColors.textPrimary, fontSize: 14, fontWeight: FontWeight.w700)),
                      const SizedBox(height: 4),
                      Text('Confidence: ${(plant.confidence! * 100).toStringAsFixed(1)}%', style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                    ],
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Color _statusColor(PlantStatus s) {
    switch (s) {
      case PlantStatus.healthy: return AppColors.healthy;
      case PlantStatus.warning: return AppColors.warning;
      case PlantStatus.infected: return AppColors.danger;
    }
  }

  String _statusLabel(PlantStatus s) {
    switch (s) {
      case PlantStatus.healthy: return 'Healthy';
      case PlantStatus.warning: return 'Warning';
      case PlantStatus.infected: return 'Infected';
    }
  }
}

class _PlantNode extends StatefulWidget {
  final _Plant plant;
  final int index;
  final VoidCallback onTap;

  const _PlantNode({required this.plant, required this.index, required this.onTap});

  @override
  State<_PlantNode> createState() => _PlantNodeState();
}

class _PlantNodeState extends State<_PlantNode> with SingleTickerProviderStateMixin {
  late AnimationController? _pulseCtrl;

  @override
  void initState() {
    super.initState();
    if (widget.plant.status == PlantStatus.infected) {
      _pulseCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200))..repeat(reverse: true);
    } else {
      _pulseCtrl = null;
    }
  }

  @override
  void dispose() {
    _pulseCtrl?.dispose();
    super.dispose();
  }

  Color get _color {
    switch (widget.plant.status) {
      case PlantStatus.healthy: return AppColors.healthy;
      case PlantStatus.warning: return AppColors.warning;
      case PlantStatus.infected: return AppColors.danger;
    }
  }

  @override
  Widget build(BuildContext context) {
    Widget node = GestureDetector(
      onTap: widget.onTap,
      child: Container(
        decoration: BoxDecoration(
          color: _color.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: _color.withValues(alpha: 0.4), width: 1.5),
          boxShadow: [
            if (widget.plant.status == PlantStatus.infected)
              BoxShadow(color: _color.withValues(alpha: 0.3), blurRadius: 12),
          ],
        ),
        child: Center(
          child: Icon(LucideIcons.leaf, color: _color, size: 18),
        ),
      ),
    );

    if (_pulseCtrl != null) {
      node = AnimatedBuilder(
        animation: _pulseCtrl!,
        builder: (_, child) => Opacity(opacity: 0.6 + 0.4 * _pulseCtrl!.value, child: child),
        child: node,
      );
    }

    return node.animate().fadeIn(delay: Duration(milliseconds: 50 * widget.index)).scale(begin: const Offset(0.8, 0.8));
  }
}
