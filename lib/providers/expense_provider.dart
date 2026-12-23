import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_ce/hive_ce.dart';
import '../models/expense.dart';

class ExpenseNotifier extends Notifier<List<Expense>> {
  late final Box _box;

  @override
  List<Expense> build() {
    _box = Hive.box('expenses_box');
    final items = _box.values.map((e) => Expense.fromMap(e)).toList();
    items.sort((a, b) => b.date.compareTo(a.date));
    return items;
  }

  Future<void> addExpense(Expense expense) async {
    await _box.put(expense.id, expense.toMap());
    state = [expense, ...state];
  }

  Future<void> deleteExpense(String id) async {
    await _box.delete(id);
    state = state.where((item) => item.id != id).toList();
  }
}

final expenseProvider =
NotifierProvider<ExpenseNotifier, List<Expense>>(ExpenseNotifier.new);