import 'package:donermatik/models/expense_model.dart';
import 'package:donermatik/models/subscription_model.dart';
import 'package:donermatik/utils/formatters.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Türkçe para girişi', () {
    test('yaygın biçimleri güvenle ayrıştırır', () {
      expect(AppFormatters.parseMoney('150'), 150);
      expect(AppFormatters.parseMoney('150,50'), 150.5);
      expect(AppFormatters.parseMoney('1.500'), 1500);
      expect(AppFormatters.parseMoney('1.500,50 ₺'), 1500.5);
    });

    test('geçersiz değerleri reddeder', () {
      expect(AppFormatters.parseMoney(''), isNull);
      expect(AppFormatters.parseMoney('abc'), isNull);
    });
  });

  test('eski harcama kaydı yeni modele taşınır', () {
    final expense = ExpenseModel.fromMap({
      'id': 'legacy',
      'name': 'Market',
      'amount': '250.5',
      'date': '2026-01-02T10:00:00.000',
      'categoryId': 'market',
    });
    expect(expense.amount, 250.5);
    expect(expense.note, isEmpty);
    expect(expense.recurring, isFalse);
  });

  test('yıllık aboneliği aylık ortalamaya dönüştürür', () {
    final item = SubscriptionModel(
      id: '1',
      name: 'Servis',
      price: 1200,
      icon: '📱',
      period: BillingPeriod.yearly,
    );
    expect(item.monthlyCost, 100);
  });
}
