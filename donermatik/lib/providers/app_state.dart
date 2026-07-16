import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../models/expense_model.dart';
import '../models/subscription_model.dart';
import '../models/unit_model.dart';
import '../utils/default_units.dart';
import '../utils/finance_storage.dart';
import '../utils/storage_service.dart';

class AppState extends ChangeNotifier {
  final _uuid = const Uuid();
  bool loading = true;
  String? error;
  List<UnitModel> units = [];
  List<ExpenseModel> expenses = [];
  List<SubscriptionModel> subscriptions = [];
  String userName = 'Kullanıcı';
  String avatar = '😎';
  String primaryUnitId = 'doner';
  double monthlyBudget = 0;

  Future<void> load() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      final active = await StorageService.loadActiveUnits();
      final loadedUnits = <UnitModel>[];
      for (final unit in DefaultUnits.units) {
        loadedUnits.add(
          unit.copyWith(
            price: await StorageService.loadUnitPrice(unit.id) ?? unit.price,
            isActive: active?.contains(unit.id) ?? true,
          ),
        );
      }
      for (final map in await StorageService.loadCustomUnits()) {
        try {
          final price = double.tryParse('${map['price']}');
          if (price != null && price > 0) {
            loadedUnits.add(
              UnitModel(
                id: '${map['id']}',
                name: '${map['name']}',
                price: price,
                icon: '${map['icon'] ?? '✨'}',
                isActive: map['isActive'] == true || map['isActive'] == 'true',
              ),
            );
          }
        } catch (_) {}
      }
      units = loadedUnits;
      expenses = await FinanceStorage.loadExpenses();
      subscriptions = (await StorageService.loadSubscriptions())
          .map(SubscriptionModel.fromMap)
          .where((item) => item.price > 0)
          .toList();
      final prefs = await SharedPreferences.getInstance();
      userName =
          prefs.getString('profile_name') ??
          prefs.getString('userName') ??
          'Kullanıcı';
      avatar =
          prefs.getString('profile_avatar') ??
          prefs.getString('avatar') ??
          '😎';
      primaryUnitId =
          prefs.getString('primary_unit_id') ??
          prefs.getString('defaultUnit') ??
          'doner';
      monthlyBudget = prefs.getDouble('monthly_budget') ?? 0;
    } catch (_) {
      error =
          'Veriler yüklenirken bir sorun oluştu. Kayıtların cihazında güvende.';
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  UnitModel? get primaryUnit {
    final active = units.where((u) => u.isActive && u.price > 0).toList();
    if (active.isEmpty) return null;
    return active.firstWhere(
      (u) => u.id == primaryUnitId,
      orElse: () => active.first,
    );
  }

  double get monthExpense {
    final now = DateTime.now();
    return expenses
        .where((e) => e.date.year == now.year && e.date.month == now.month)
        .fold(0, (a, b) => a + b.amount);
  }

  double get previousMonthExpense {
    final now = DateTime.now();
    final previous = DateTime(now.year, now.month - 1);
    return expenses
        .where(
          (e) => e.date.year == previous.year && e.date.month == previous.month,
        )
        .fold(0, (a, b) => a + b.amount);
  }

  double get monthlySubscriptions => subscriptions
      .where((s) => s.isActive)
      .fold(0, (a, b) => a + b.monthlyCost);

  Future<void> saveExpense(ExpenseModel expense) async {
    final index = expenses.indexWhere((e) => e.id == expense.id);
    if (index < 0) {
      expenses.add(expense);
    } else {
      expenses[index] = expense;
    }
    expenses.sort((a, b) => b.date.compareTo(a.date));
    await FinanceStorage.saveExpenses(expenses);
    notifyListeners();
  }

  Future<void> deleteExpense(String id) async {
    expenses.removeWhere((e) => e.id == id);
    await FinanceStorage.saveExpenses(expenses);
    notifyListeners();
  }

  ExpenseModel newExpense({
    required String name,
    required double amount,
    required DateTime date,
    required String categoryId,
    String note = '',
  }) => ExpenseModel(
    id: _uuid.v4(),
    name: name,
    amount: amount,
    date: date,
    categoryId: categoryId,
    note: note,
  );

  Future<void> saveSubscription(SubscriptionModel item) async {
    final index = subscriptions.indexWhere((s) => s.id == item.id);
    if (index < 0) {
      subscriptions.add(item);
    } else {
      subscriptions[index] = item;
    }
    await StorageService.saveSubscriptions(
      subscriptions.map((s) => s.toMap()).toList(),
    );
    notifyListeners();
  }

  Future<void> deleteSubscription(String id) async {
    subscriptions.removeWhere((s) => s.id == id);
    await StorageService.saveSubscriptions(
      subscriptions.map((s) => s.toMap()).toList(),
    );
    notifyListeners();
  }

  SubscriptionModel newSubscription({
    required String name,
    required double price,
    required String icon,
    required BillingPeriod period,
    DateTime? renewalDate,
  }) => SubscriptionModel(
    id: _uuid.v4(),
    name: name,
    price: price,
    icon: icon,
    period: period,
    renewalDate: renewalDate,
  );

  Future<void> saveUnits() async {
    await StorageService.saveActiveUnits(
      units.where((u) => u.isActive).map((u) => u.id).toList(),
    );
    for (final unit in units) {
      await StorageService.saveUnitPrice(unit.id, unit.price);
    }
    final defaults = DefaultUnits.units.map((u) => u.id).toSet();
    await StorageService.saveCustomUnits(
      units
          .where((u) => !defaults.contains(u.id))
          .map((u) => u.toMap())
          .toList(),
    );
    notifyListeners();
  }

  Future<void> setPrimaryUnit(String id) async {
    primaryUnitId = id;
    await (await SharedPreferences.getInstance()).setString(
      'primary_unit_id',
      id,
    );
    notifyListeners();
  }

  Future<void> saveProfile(String name, String icon, double budget) async {
    userName = name.trim().isEmpty ? 'Kullanıcı' : name.trim();
    avatar = icon;
    monthlyBudget = budget;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('profile_name', userName);
    await prefs.setString('profile_avatar', avatar);
    await prefs.setDouble('monthly_budget', budget);
    notifyListeners();
  }
}
