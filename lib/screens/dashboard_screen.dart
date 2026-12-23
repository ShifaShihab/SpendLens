import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';
import '../providers/expense_provider.dart';
import 'add_expense_screen.dart';
import '../widgets/budget_alert_card.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  String _searchQuery = '';
  String _selectedCategory = 'All';
  final _searchController = TextEditingController();

  final List<String> _filterCategories = [
    'All',
    'Food',
    'Travel',
    'Bills',
    'Shopping',
    'Other',
  ];

  Color _categoryColor(String category) {
    switch (category) {
      case 'Food':
        return const Color(0xFFEC4B00);
      case 'Travel':
        return const Color(0xFF624DA1);
      case 'Bills':
        return const Color(0xFFEC302E);
      case 'Shopping':
        return Colors.tealAccent;
      default:
        return Colors.blueGrey;
    }
  }

  void _showEditBudgetDialog(String category, double currentCap) {
    final controller =
    TextEditingController(text: currentCap.toStringAsFixed(0));
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Set Monthly $category Budget'),
        content: TextField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(
            prefixText: '₹ ',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final newCap = double.tryParse(controller.text.trim());
              if (newCap != null && newCap > 0) {
                Hive.box('budgets_box').put(category, newCap);
                setState(() {});
              }
              Navigator.pop(ctx);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final allExpenses = ref.watch(expenseProvider);
    final now = DateTime.now();

    // Load user-editable monthly budget limit from Hive (defaults to ₹5000)
    final budgetsBox = Hive.box('budgets_box');
    final double foodCap =
    (budgetsBox.get('Food', defaultValue: 5000.0) as num).toDouble();

    // Total spent in 'Food' this month
    final foodSpent = allExpenses
        .where((e) =>
    e.category == 'Food' &&
        e.date.month == now.month &&
        e.date.year == now.year)
        .fold(0.0, (sum, e) => sum + e.amount);

    // Last 7 days daily spend for the sparkline
    final last7DaysFood = List.generate(7, (index) {
      final day = now.subtract(Duration(days: 6 - index));
      return allExpenses
          .where((e) =>
      e.category == 'Food' &&
          e.date.year == day.year &&
          e.date.month == day.month &&
          e.date.day == day.day)
          .fold(0.0, (sum, e) => sum + e.amount);
    });

    // Filter expenses by selected category AND search query
    final filteredExpenses = allExpenses.where((e) {
      final matchesCategory =
          _selectedCategory == 'All' || e.category == _selectedCategory;
      final matchesSearch =
      e.merchant.toLowerCase().contains(_searchQuery.toLowerCase());
      return matchesCategory && matchesSearch;
    }).toList();

    final totalSpent =
    filteredExpenses.fold<double>(0, (sum, e) => sum + e.amount);

    // Group totals by category for the chart
    final Map<String, double> categoryTotals = {};
    for (final e in filteredExpenses) {
      categoryTotals[e.category] = (categoryTotals[e.category] ?? 0) + e.amount;
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'SpendLens',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: allExpenses.isEmpty
          ? const Center(
        child: Text(
          'No expenses yet.\nTap + to scan a receipt or add one!',
          textAlign: TextAlign.center,
        ),
      )
          : Column(
        children: [
          // Tap the card to edit the monthly Food budget
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: GestureDetector(
              onTap: () => _showEditBudgetDialog('Food', foodCap),
              child: BudgetAlertCard(
                category: 'Food',
                spent: foodSpent,
                budgetCap: foodCap,
                last7DaysSpend: last7DaysFood,
              ),
            ),
          ),

          // Search Bar
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              controller: _searchController,
              onChanged: (val) => setState(() => _searchQuery = val),
              decoration: InputDecoration(
                hintText: 'Search merchant...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _searchController.clear();
                    setState(() => _searchQuery = '');
                  },
                )
                    : null,
                isDense: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),

          // Horizontal Category Filter Chips
          SizedBox(
            height: 44,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _filterCategories.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final cat = _filterCategories[index];
                final isSelected = _selectedCategory == cat;
                return ChoiceChip(
                  label: Text(cat),
                  selected: isSelected,
                  onSelected: (_) =>
                      setState(() => _selectedCategory = cat),
                );
              },
            ),
          ),

          // Summary Card + Pie Chart + Legend
          if (filteredExpenses.isNotEmpty)
            Card(
              margin: const EdgeInsets.all(16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _selectedCategory == 'All'
                                    ? 'Total Spent'
                                    : '$_selectedCategory Spent',
                                style: const TextStyle(
                                  color: Colors.grey,
                                  fontSize: 13,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                '₹${totalSpent.toStringAsFixed(2)}',
                                style: const TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: -0.5,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${filteredExpenses.length} transaction${filteredExpenses.length == 1 ? '' : 's'}',
                                style: TextStyle(
                                  color: Colors.grey.shade400,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(
                          height: 105,
                          width: 105,
                          child: PieChart(
                            PieChartData(
                              sectionsSpace: 3,
                              centerSpaceRadius: 24,
                              sections:
                              categoryTotals.entries.map((entry) {
                                return PieChartSectionData(
                                  value: entry.value,
                                  color: _categoryColor(entry.key),
                                  radius: 20,
                                  showTitle: false,
                                );
                              }).toList(),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 24),
                    Wrap(
                      spacing: 14,
                      runSpacing: 8,
                      children: categoryTotals.entries.map((entry) {
                        return Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 10,
                              height: 10,
                              decoration: BoxDecoration(
                                color: _categoryColor(entry.key),
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              '${entry.key} (₹${entry.value.toStringAsFixed(0)})',
                              style: const TextStyle(fontSize: 12),
                            ),
                          ],
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            ),

          // Filtered Expense List
          Expanded(
            child: filteredExpenses.isEmpty
                ? const Center(
              child: Text('No matching transactions found.'),
            )
                : ListView.builder(
              itemCount: filteredExpenses.length,
              itemBuilder: (context, index) {
                final item = filteredExpenses[index];
                return Dismissible(
                  key: Key(item.id),
                  direction: DismissDirection.endToStart,
                  onDismissed: (_) => ref
                      .read(expenseProvider.notifier)
                      .deleteExpense(item.id),
                  background: Container(
                    color: Colors.red,
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 20),
                    child: const Icon(Icons.delete,
                        color: Colors.white),
                  ),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor:
                      _categoryColor(item.category),
                      child: Text(
                        item.category[0],
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                    title: Text(
                      item.merchant,
                      style: const TextStyle(
                          fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(
                      '${item.category} • ${DateFormat('dd MMM yyyy').format(item.date)}',
                    ),
                    trailing: Text(
                      '₹${item.amount.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AddExpenseScreen()),
        ),
        child: const Icon(Icons.add),
      ),
    );
  }
}
