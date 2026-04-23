import 'dart:math';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/alert_banner.dart';
import '../../../shared/glass_card.dart';
import '../../../shared/health_gauge.dart';
import '../../../shared/section_header.dart';
import '../../../shared/stat_card.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  bool _alertDismissed = false;

  // Simulated data — with realistic fluctuation
  final _random = Random();
  late final double _temperature = 27.5 + _random.nextDouble() * 2;
  late final double _humidity = 68 + _random.nextDouble() * 8;
  late final int _healthyPlants = 20;
  late final int _warningPlants = 3;
  late final int _infectedPlants = 1;
  late final int _totalPlants = _healthyPlants + _warningPlants + _infectedPlants;

  // Health Score = 70% plant health + 30% last scan result
  // For MVP, last scan confidence is simulated
  double get _healthScore {
    final plantRatio = _healthyPlants / _totalPlants;
    const lastScanHealthy = 0.85; // 85% confidence the last scan was healthy
    return ((plantRatio * 0.7) + (lastScanHealthy * 0.3)) * 100;
  }

  // Simulated trend data (infections over 7 days)
  List<FlSpot> get _trendData => [
        const FlSpot(0, 0),
        const FlSpot(1, 1),
        const FlSpot(2, 0),
        const FlSpot(3, 2),
        const FlSpot(4, 1),
        const FlSpot(5, 3),
        FlSpot(6, _infectedPlants.toDouble()),
      ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── App Bar ──
                  _buildAppBar(),
                  const SizedBox(height: 20),

                  // ── 1. Health Score (Hero — glass) ──
                  _buildHealthScoreHero(),
                  const SizedBox(height: 16),

                  // ── 2. Alert (if any) ──
                  if (!_alertDismissed && _infectedPlants > 0) ...[
                    AlertBanner(
                      message:
                          '$_infectedPlants plant${_infectedPlants > 1 ? 's' : ''} infected in Zone B → Immediate action required',
                      severity: AlertSeverity.critical,
                      onDismiss: () => setState(() => _alertDismissed = true),
                      onTap: () => context.push('/map'),
                    ).animate().fadeIn(delay: 200.ms).slideX(begin: -0.1),
                    const SizedBox(height: 16),
                  ],

                  // ── 3. AI Insight (glass) ──
                  _buildInsightCard(),
                  const SizedBox(height: 24),

                  // ── 4. Stats (solid surface) ──
                  const SectionHeader(title: 'Environment'),
                  const SizedBox(height: 12),
                  _buildStatsRow(),
                  const SizedBox(height: 24),

                  // ── 5. Trend Chart ──
                  SectionHeader(
                    title: 'Infection Trend',
                    actionLabel: '7 days',
                  ),
                  const SizedBox(height: 12),
                  _buildTrendChart(),
                  const SizedBox(height: 24),

                  // ── 6. Recent Scan ──
                  const SectionHeader(title: 'Last Scan'),
                  const SizedBox(height: 12),
                  _buildRecentScan(),
                ],
              ),
            ),

            // ── Floating Scan Button ──
            _buildScanFAB(),
          ],
        ),
      ),
    );
  }

  Widget _buildAppBar() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Central Melon',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
            ),
            const SizedBox(height: 2),
            Text(
              'Greenhouse Control Center',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        Row(
          children: [
            GestureDetector(
              onTap: () => context.push('/map'),
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(LucideIcons.layoutGrid, size: 20, color: AppColors.textSecondary),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Stack(
                children: [
                  const Icon(LucideIcons.bell, size: 20, color: AppColors.textSecondary),
                  if (_infectedPlants > 0)
                    Positioned(
                      right: 0,
                      top: 0,
                      child: Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: AppColors.danger,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ],
    ).animate().fadeIn(duration: 400.ms);
  }

  Widget _buildHealthScoreHero() {
    return GlassCard(
      padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Greenhouse Health',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.accent.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'LIVE',
                  style: TextStyle(
                    color: AppColors.accent,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.5,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          HealthGauge(score: _healthScore),
          const SizedBox(height: 16),
          Text(
            '$_healthyPlants healthy · $_warningPlants warning · $_infectedPlants infected',
            style: const TextStyle(
              color: AppColors.textMuted,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 500.ms).slideY(begin: 0.05);
  }

  Widget _buildInsightCard() {
    return GlassCard(
      borderColor: AppColors.accent.withValues(alpha: 0.2),
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.accent.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(LucideIcons.brain, color: AppColors.accent, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'AI Insight',
                  style: TextStyle(
                    color: AppColors.accent,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                  ),
                ),
                const SizedBox(height: 4),
                RichText(
                  text: TextSpan(
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      height: 1.4,
                    ),
                    children: [
                      const TextSpan(text: 'High humidity detected → '),
                      TextSpan(
                        text: 'Downy Mildew risk increased',
                        style: TextStyle(
                          color: AppColors.warning,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      TextSpan(
                        text: '. Reduce to below ${_humidity.toInt() - 10}%.',
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 300.ms, duration: 500.ms).slideY(begin: 0.05);
  }

  Widget _buildStatsRow() {
    return Row(
      children: [
        Expanded(
          child: StatCard(
            icon: LucideIcons.thermometer,
            iconColor: AppColors.warning,
            value: '${_temperature.toStringAsFixed(1)}°',
            label: 'Temperature',
            trend: '+0.5°',
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: StatCard(
            icon: LucideIcons.droplets,
            iconColor: const Color(0xFF60A5FA),
            value: '${_humidity.toStringAsFixed(0)}%',
            label: 'Humidity',
            trend: '+3%',
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: StatCard(
            icon: LucideIcons.leaf,
            iconColor: AppColors.healthy,
            value: '$_healthyPlants',
            label: 'Healthy',
          ),
        ),
      ],
    ).animate().fadeIn(delay: 400.ms, duration: 500.ms).slideY(begin: 0.05);
  }

  Widget _buildTrendChart() {
    return Container(
      height: 160,
      padding: const EdgeInsets.fromLTRB(12, 16, 16, 8),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.surfaceLight, width: 1),
      ),
      child: LineChart(
        LineChartData(
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: 1,
            getDrawingHorizontalLine: (_) => FlLine(
              color: AppColors.surfaceLight,
              strokeWidth: 1,
            ),
          ),
          titlesData: FlTitlesData(
            leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 28,
                interval: 1,
                getTitlesWidget: (value, _) {
                  const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
                  if (value.toInt() >= 0 && value.toInt() < days.length) {
                    return Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        days[value.toInt()],
                        style: const TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 10,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    );
                  }
                  return const SizedBox();
                },
              ),
            ),
          ),
          borderData: FlBorderData(show: false),
          minX: 0,
          maxX: 6,
          minY: 0,
          maxY: 5,
          lineBarsData: [
            LineChartBarData(
              spots: _trendData,
              isCurved: true,
              curveSmoothness: 0.36,
              color: AppColors.danger,
              barWidth: 2.5,
              isStrokeCapRound: true,
              dotData: FlDotData(
                show: true,
                getDotPainter: (spot, xPercentage, barData, index) => FlDotCirclePainter(
                  radius: 3,
                  color: AppColors.danger,
                  strokeWidth: 0,
                ),
              ),
              belowBarData: BarAreaData(
                show: true,
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppColors.danger.withValues(alpha: 0.15),
                    AppColors.danger.withValues(alpha: 0.0),
                  ],
                ),
              ),
            ),
          ],
          lineTouchData: LineTouchData(
            touchTooltipData: LineTouchTooltipData(
              getTooltipColor: (_) => AppColors.surfaceLight,
              getTooltipItems: (spots) => spots
                  .map((s) => LineTooltipItem(
                        '${s.y.toInt()} infected',
                        const TextStyle(
                          color: AppColors.danger,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ))
                  .toList(),
            ),
          ),
        ),
      ),
    ).animate().fadeIn(delay: 500.ms, duration: 500.ms).slideY(begin: 0.05);
  }

  Widget _buildRecentScan() {
    return GestureDetector(
      onTap: () {
        // Could navigate to last scan result
      },
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.surfaceLight, width: 1),
        ),
        child: Row(
          children: [
            // Thumbnail placeholder
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(LucideIcons.leaf, color: AppColors.healthy, size: 24),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Healthy Leaf',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Confidence: 92.3% · 2 mins ago',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.healthy.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text(
                'Healthy',
                style: TextStyle(
                  color: AppColors.healthy,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    ).animate().fadeIn(delay: 600.ms, duration: 500.ms).slideY(begin: 0.05);
  }

  Widget _buildScanFAB() {
    return Positioned(
      bottom: 28,
      left: 0,
      right: 0,
      child: Center(
        child: GestureDetector(
          onTap: () => context.push('/scanner'),
          child: Container(
            height: 64,
            width: 64,
            decoration: BoxDecoration(
              color: AppColors.accent,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppColors.accent.withValues(alpha: 0.4),
                  blurRadius: 24,
                  spreadRadius: 4,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: const Icon(LucideIcons.scan, color: AppColors.background, size: 28),
          ),
        ),
      ).animate().fadeIn(delay: 700.ms).scale(begin: const Offset(0.8, 0.8)),
    );
  }
}
