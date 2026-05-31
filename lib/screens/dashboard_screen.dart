// lib/screens/dashboard_screen.dart
// NOVA FUNCIONALIDADE: Tela de Dashboard com gráfico de produtividade semanal

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../models/task_provider.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F0E1A),
      body: Consumer<TaskProvider>(
        builder: (context, provider, _) {
          final stats = provider.stats;
          final total = stats['total'] ?? 0;
          final done  = stats['completed'] ?? 0;
          final pct   = total == 0 ? 0.0 : done / total;

          return CustomScrollView(
            slivers: [
              _buildAppBar(),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                sliver: SliverList(delegate: SliverChildListDelegate([
                  _buildProgressCard(done, total, pct),
                  const SizedBox(height: 16),
                  _buildStatsRow(stats),
                  const SizedBox(height: 20),
                  _buildSectionLabel('Tarefas concluídas — últimos 7 dias'),
                  const SizedBox(height: 10),
                  _buildBarChart(provider.completedByDay),
                  const SizedBox(height: 20),
                  _buildSectionLabel('Distribuição por categoria'),
                  const SizedBox(height: 10),
                  _buildCategoryList(provider.byCategory),
                ])),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildAppBar() {
    return SliverAppBar(
      backgroundColor: const Color(0xFF0F0E1A),
      pinned: true,
      title: Text('Dashboard', style: GoogleFonts.poppins(
        color: Colors.white, fontWeight: FontWeight.bold, fontSize: 20)),
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 16),
          child: Icon(Icons.insights_rounded, color: Colors.white.withOpacity(0.7)),
        ),
      ],
    );
  }

  Widget _buildProgressCard(int done, int total, double pct) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1C1B2E),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.07)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Progresso geral', style: GoogleFonts.poppins(
              color: Colors.white.withOpacity(0.6), fontSize: 13)),
            const SizedBox(height: 4),
            Text('$done de $total tarefas', style: GoogleFonts.poppins(
              color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
          ])),
          SizedBox(
            width: 64, height: 64,
            child: Stack(alignment: Alignment.center, children: [
              CircularProgressIndicator(
                value: pct,
                strokeWidth: 6,
                backgroundColor: Colors.white.withOpacity(0.1),
                valueColor: const AlwaysStoppedAnimation(Color(0xFF6C63FF)),
              ),
              Text('${(pct * 100).round()}%',
                style: GoogleFonts.poppins(color: Colors.white,
                  fontSize: 13, fontWeight: FontWeight.bold)),
            ]),
          ),
        ]),
        const SizedBox(height: 16),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: pct,
            minHeight: 8,
            backgroundColor: Colors.white.withOpacity(0.1),
            valueColor: const AlwaysStoppedAnimation(Color(0xFF6C63FF)),
          ),
        ),
      ]),
    );
  }

  Widget _buildStatsRow(Map<String, int> stats) {
    return Row(children: [
      _miniStat('Pendentes', '${stats['pending'] ?? 0}', const Color(0xFFFFA41B), Icons.pending_outlined),
      const SizedBox(width: 10),
      _miniStat('Atrasadas', '${stats['overdue'] ?? 0}', const Color(0xFFFF5252), Icons.warning_amber_rounded),
      const SizedBox(width: 10),
      _miniStat('Concluídas', '${stats['completed'] ?? 0}', const Color(0xFF4CAF50), Icons.task_alt_rounded),
    ]);
  }

  Widget _miniStat(String label, String value, Color color, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFF1C1B2E),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 8),
          Text(value, style: GoogleFonts.poppins(
            color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
          Text(label, style: GoogleFonts.poppins(
            color: Colors.white.withOpacity(0.5), fontSize: 11)),
        ]),
      ),
    );
  }

  Widget _buildSectionLabel(String label) {
    return Text(label, style: GoogleFonts.poppins(
      color: Colors.white.withOpacity(0.5), fontSize: 12,
      fontWeight: FontWeight.w500, letterSpacing: 0.5));
  }

  /// Gráfico de barras — tarefas concluídas por dia (fl_chart)
  Widget _buildBarChart(List<Map<String, dynamic>> data) {
    // Gera os 7 últimos dias como base
    final today = DateTime.now();
    final days = List.generate(7, (i) => today.subtract(Duration(days: 6 - i)));
    final Map<String, int> countByDay = {
      for (final d in days) DateFormat('yyyy-MM-dd').format(d): 0
    };
    for (final row in data) {
      final key = row['day'] as String? ?? '';
      if (countByDay.containsKey(key)) {
        countByDay[key] = (row['count'] as int? ?? 0);
      }
    }
    final vals = countByDay.values.toList();
    final maxY = (vals.reduce((a, b) => a > b ? a : b) + 1).toDouble();

    return Container(
      height: 180,
      padding: const EdgeInsets.fromLTRB(8, 16, 8, 8),
      decoration: BoxDecoration(
        color: const Color(0xFF1C1B2E),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.07)),
      ),
      child: BarChart(BarChartData(
        maxY: maxY < 2 ? 3 : maxY,
        gridData: FlGridData(
          show: true,
          horizontalInterval: 1,
          getDrawingHorizontalLine: (_) => FlLine(
            color: Colors.white.withOpacity(0.06), strokeWidth: 1),
          drawVerticalLine: false,
        ),
        borderData: FlBorderData(show: false),
        titlesData: FlTitlesData(
          leftTitles: AxisTitles(sideTitles: SideTitles(
            showTitles: true,
            interval: 1,
            reservedSize: 22,
            getTitlesWidget: (v, _) => Text('${v.toInt()}',
              style: GoogleFonts.poppins(
                color: Colors.white.withOpacity(0.35), fontSize: 10)),
          )),
          bottomTitles: AxisTitles(sideTitles: SideTitles(
            showTitles: true,
            getTitlesWidget: (val, _) {
              final idx = val.toInt();
              if (idx < 0 || idx >= days.length) return const SizedBox.shrink();
              return Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(DateFormat('E', 'pt_BR').format(days[idx]),
                  style: GoogleFonts.poppins(
                    color: Colors.white.withOpacity(0.4), fontSize: 10)),
              );
            },
          )),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        barGroups: List.generate(7, (i) {
          final v = vals[i].toDouble();
          return BarChartGroupData(x: i, barRods: [
            BarChartRodData(
              toY: v,
              color: v > 0 ? const Color(0xFF6C63FF) : Colors.white.withOpacity(0.1),
              width: 22,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
            ),
          ]);
        }),
      )),
    );
  }

  /// Lista de categorias com barra de progresso
  Widget _buildCategoryList(List<Map<String, dynamic>> data) {
    if (data.isEmpty) {
      return Center(child: Text('Sem dados ainda',
        style: GoogleFonts.poppins(color: Colors.white38)));
    }
    final colors = [
      const Color(0xFF6C63FF),
      const Color(0xFF4CAF50),
      const Color(0xFFFFA41B),
      const Color(0xFFFF5252),
      const Color(0xFF29B6F6),
      const Color(0xFFEC407A),
    ];
    return Column(
      children: List.generate(data.length, (i) {
        final row = data[i];
        final total = row['total'] as int? ?? 0;
        final done  = row['done'] as int? ?? 0;
        final pct   = total == 0 ? 0.0 : done / total;
        final color = colors[i % colors.length];
        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFF1C1B2E),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Colors.white.withOpacity(0.06)),
          ),
          child: Column(children: [
            Row(children: [
              Container(width: 10, height: 10,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
              const SizedBox(width: 8),
              Expanded(child: Text(row['category'] as String? ?? '',
                style: GoogleFonts.poppins(color: Colors.white, fontSize: 13,
                  fontWeight: FontWeight.w500))),
              Text('$done/$total',
                style: GoogleFonts.poppins(
                  color: Colors.white.withOpacity(0.5), fontSize: 12)),
            ]),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: pct, minHeight: 5,
                backgroundColor: Colors.white.withOpacity(0.08),
                valueColor: AlwaysStoppedAnimation(color),
              ),
            ),
          ]),
        );
      }),
    );
  }
}
