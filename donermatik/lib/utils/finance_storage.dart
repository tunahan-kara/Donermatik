import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/expense_model.dart';
import '../models/income_model.dart';

class FinanceStorage {
  static const incomeKey = 'incomes_list';
  static const expenseKey = 'expenses_list';

  static Future<List<IncomeModel>> loadIncomes() async {
    final data =
        (await SharedPreferences.getInstance()).getStringList(incomeKey) ??
        const [];
    return _safeRead(data, IncomeModel.fromMap);
  }

  static Future<void> saveIncomes(List<IncomeModel> values) async =>
      (await SharedPreferences.getInstance()).setStringList(
        incomeKey,
        values.map((e) => jsonEncode(e.toMap())).toList(),
      );

  static Future<List<ExpenseModel>> loadExpenses() async {
    final data =
        (await SharedPreferences.getInstance()).getStringList(expenseKey) ??
        const [];
    return _safeRead(
      data,
      ExpenseModel.fromMap,
    ).where((e) => e.amount.isFinite && e.amount >= 0).toList();
  }

  static Future<void> saveExpenses(List<ExpenseModel> values) async =>
      (await SharedPreferences.getInstance()).setStringList(
        expenseKey,
        values.map((e) => jsonEncode(e.toMap())).toList(),
      );

  static List<T> _safeRead<T>(
    List<String> data,
    T Function(Map<String, dynamic>) decode,
  ) {
    final output = <T>[];
    for (final item in data) {
      try {
        final map = jsonDecode(item);
        if (map is Map) output.add(decode(Map<String, dynamic>.from(map)));
      } catch (_) {
        // A corrupt row must not hide the remaining local records.
      }
    }
    return output;
  }
}
