import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

class BudgetAlertCard extends StatelessWidget {
  final String category;
  final double spent;
  final double budgetCap;
  final List<double> last7DaysSpend;

  const BudgetAlertCard({
    super.key,
    required this.category,
    required this.spent,
    required this.budgetCap,
    required this.last7DaysSpend,
  });

  @override
  Widget build(BuildContext context) {
    final ratio = budgetCap > 0 ? (spent / budgetCap).clamp(0.0, 1.0) : 0.0;
    final percent = (spent / (budgetCap == 0 ? 1 : budgetCap) * 100).round();

    Color statusColor = const Color(0xFF10B981);
    if (percent >= 100) {
      statusColor = const Color(0xFFEF4444); // Red alert
    } else if (percent >= 80) {
      statusColor = const Color(0xFFF59E0B); // Amber warning
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF141821),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(category,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600)),
              Text(
                '₹${spent.toStringAsFixed(0)} / ₹${budgetCap.toStringAsFixed(0)} ($percent%)',
                style: TextStyle(color: statusColor, fontSize: 13),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: ratio,
              minHeight: 7,
              backgroundColor: Colors.white12,
              valueColor: AlwaysStoppedAnimation<Color>(statusColor),
            ),
          ),
          if (percent >= 80) ...[
            const SizedBox(height: 6),
            Text(
              percent >= 100
                  ? 'Budget exceeded for $category'
                  : 'Approaching monthly limit ($percent%)',
              style: TextStyle(color: statusColor, fontSize: 12),
            ),
          ],
          const SizedBox(height: 14),
          SizedBox(
            height: 44,
            child: LineChart(
              LineChartData(
                gridData: const FlGridData(show: false),
                titlesData: const FlTitlesData(show: false),
                borderData: FlBorderData(show: false),
                lineBarsData: [
                  LineChartBarData(
                    isCurved: true,
                    color: statusColor,
                    barWidth: 2,
                    dotData: const FlDotData(show: false),
                    spots: last7DaysSpend
                        .asMap()
                        .entries
                        .map((e) => FlSpot(e.key.toDouble(), e.value))
                        .toList(),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
