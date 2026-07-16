// ignore_for_file: curly_braces_in_flow_control_structures, deprecated_member_use, unnecessary_underscores
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/category_model.dart';
import '../models/expense_model.dart';
import '../models/subscription_model.dart';
import '../models/unit_model.dart';
import '../providers/app_state.dart';
import '../providers/settings_provider.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});
  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int index = 0;
  final pages = const [
    DashboardPage(),
    ExpensesPage(),
    ConverterPage(),
    SubscriptionsPage(),
    ProfilePage(),
  ];
  @override
  Widget build(BuildContext context) => Scaffold(
    body: IndexedStack(index: index, children: pages),
    bottomNavigationBar: NavigationBar(
      selectedIndex: index,
      onDestinationSelected: (value) => setState(() => index = value),
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.home_outlined),
          selectedIcon: Icon(Icons.home_rounded),
          label: 'Özet',
        ),
        NavigationDestination(
          icon: Icon(Icons.receipt_long_outlined),
          selectedIcon: Icon(Icons.receipt_long),
          label: 'Harcamalar',
        ),
        NavigationDestination(
          icon: Icon(Icons.currency_exchange_outlined),
          selectedIcon: Icon(Icons.currency_exchange),
          label: 'Dönüştür',
        ),
        NavigationDestination(
          icon: Icon(Icons.autorenew_outlined),
          selectedIcon: Icon(Icons.autorenew),
          label: 'Abonelikler',
        ),
        NavigationDestination(
          icon: Icon(Icons.person_outline),
          selectedIcon: Icon(Icons.person),
          label: 'Profil',
        ),
      ],
    ),
    floatingActionButton: index == 0 || index == 1
        ? FloatingActionButton(
            tooltip: 'Harcama ekle',
            onPressed: () => showExpenseEditor(context),
            child: const Icon(Icons.add_rounded),
          )
        : null,
  );
}

class PageFrame extends StatelessWidget {
  final String title;
  final Widget child;
  final List<Widget>? actions;
  const PageFrame({
    super.key,
    required this.title,
    required this.child,
    this.actions,
  });
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
      actions: actions,
    ),
    body: SafeArea(top: false, child: child),
  );
}

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});
  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    if (state.loading)
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    if (state.error != null)
      return ErrorView(message: state.error!, retry: state.load);
    final now = DateTime.now();
    final greeting = now.hour < 12
        ? 'Günaydın'
        : now.hour < 18
        ? 'İyi günler'
        : 'İyi akşamlar';
    final unit = state.primaryUnit;
    final month = state.monthExpense;
    final difference = month - state.previousMonthExpense;
    final recent = state.expenses.take(4).toList();
    return PageFrame(
      title: 'Dönermatik',
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 16),
          child: Center(
            child: Text(state.avatar, style: const TextStyle(fontSize: 26)),
          ),
        ),
      ],
      child: RefreshIndicator(
        onRefresh: state.load,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 110),
          children: [
            Text(
              '$greeting, ${state.userName}',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'BU AY TOPLAM HARCAMA',
                      style: Theme.of(
                        context,
                      ).textTheme.labelMedium?.copyWith(letterSpacing: 1.1),
                    ),
                    const SizedBox(height: 8),
                    FittedBox(
                      child: Text(
                        AppFormatters.money(month),
                        style: const TextStyle(
                          fontSize: 38,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    if (unit != null)
                      Text(
                        '${AppFormatters.decimal(month / unit.price)} ${unit.name.toLowerCase()} harcadın.',
                        style: const TextStyle(
                          color: AppColors.accent,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Icon(
                          difference <= 0 ? Icons.south_east : Icons.north_east,
                          size: 18,
                          color: difference <= 0
                              ? AppColors.success
                              : AppColors.danger,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            state.previousMonthExpense == 0
                                ? 'Karşılaştırma için geçen ay verisi bekleniyor.'
                                : 'Geçen aya göre ${AppFormatters.money(difference.abs())} ${difference <= 0 ? 'daha az' : 'daha fazla'}.',
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: MetricCard(
                    label: 'Abonelikler',
                    value: AppFormatters.money(state.monthlySubscriptions),
                    icon: Icons.autorenew,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: MetricCard(
                    label: 'Aylık bütçe',
                    value: state.monthlyBudget > 0
                        ? AppFormatters.money(state.monthlyBudget)
                        : 'Belirlenmedi',
                    icon: Icons.savings_outlined,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            SectionTitle(
              title: 'Son harcamalar',
              trailing: '${state.expenses.length} kayıt',
            ),
            const SizedBox(height: 10),
            if (recent.isEmpty)
              const EmptyView(
                icon: Icons.receipt_long_outlined,
                title: 'Henüz harcama eklemedin',
                message:
                    'İlk harcamanı ekle, kaç döner ettiğini birlikte görelim.',
              )
            else
              ...recent.map((e) => ExpenseTile(expense: e, compact: true)),
            const SizedBox(height: 20),
            InsightCard(text: _insight(state)),
          ],
        ),
      ),
    );
  }

  String _insight(AppState state) {
    if (state.expenses.isEmpty)
      return 'Düzenli kayıt, harcama alışkanlıklarını görünür kılmanın en kolay yolu.';
    final totals = <String, double>{};
    for (final e in state.expenses.where(
      (e) =>
          e.date.month == DateTime.now().month &&
          e.date.year == DateTime.now().year,
    )) {
      totals[e.categoryId] = (totals[e.categoryId] ?? 0) + e.amount;
    }
    if (totals.isEmpty)
      return 'Bu ay henüz kayıt yok. Yeni bir başlangıç için iyi zaman.';
    final top = totals.entries.reduce((a, b) => a.value >= b.value ? a : b);
    return 'Bu ay en yüksek pay ${DefaultCategories.byId(top.key).name.toLowerCase()} kategorisinde: ${AppFormatters.money(top.value)}.';
  }
}

class ExpensesPage extends StatefulWidget {
  const ExpensesPage({super.key});
  @override
  State<ExpensesPage> createState() => _ExpensesPageState();
}

class _ExpensesPageState extends State<ExpensesPage> {
  String search = '';
  String category = 'all';
  bool descending = true;
  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    var items = state.expenses
        .where(
          (e) =>
              (category == 'all' || e.categoryId == category) &&
              (search.isEmpty ||
                  e.name.toLowerCase().contains(search.toLowerCase())),
        )
        .toList();
    items.sort(
      (a, b) => descending
          ? b.amount.compareTo(a.amount)
          : a.amount.compareTo(b.amount),
    );
    final categoryTotals = <String, double>{};
    for (final e in state.expenses) {
      categoryTotals[e.categoryId] =
          (categoryTotals[e.categoryId] ?? 0) + e.amount;
    }
    final maxTotal = categoryTotals.values.fold<double>(0, math.max);
    return PageFrame(
      title: 'Harcamalar',
      actions: [
        IconButton(
          tooltip: 'Sıralamayı değiştir',
          onPressed: () => setState(() => descending = !descending),
          icon: Icon(descending ? Icons.south_rounded : Icons.north_rounded),
        ),
      ],
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 110),
        children: [
          TextField(
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.search),
              hintText: 'Harcamalarda ara',
            ),
            onChanged: (v) => setState(() => search = v),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 42,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                ChoiceChip(
                  label: const Text('Tümü'),
                  selected: category == 'all',
                  onSelected: (_) => setState(() => category = 'all'),
                ),
                const SizedBox(width: 8),
                ...DefaultCategories.categories.map(
                  (c) => Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text('${c.icon} ${c.name}'),
                      selected: category == c.id,
                      onSelected: (_) => setState(() => category = c.id),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          if (categoryTotals.isNotEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children:
                      [
                        const Text(
                          'Kategori dağılımı',
                          style: TextStyle(fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 14),
                        ...categoryTotals.entries.toList()
                          ..sort((a, b) => b.value.compareTo(a.value)),
                      ].expand((item) {
                        if (item is MapEntry<String, double>) {
                          final c = DefaultCategories.byId(item.key);
                          return [
                            Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: Column(
                                children: [
                                  Row(
                                    children: [
                                      Text('${c.icon} ${c.name}'),
                                      const Spacer(),
                                      Text(
                                        AppFormatters.money(item.value),
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 5),
                                  LinearProgressIndicator(
                                    value: maxTotal == 0
                                        ? 0
                                        : item.value / maxTotal,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ],
                              ),
                            ),
                          ];
                        }
                        return [item as Widget];
                      }).toList(),
                ),
              ),
            ),
          const SizedBox(height: 20),
          SectionTitle(title: 'Kayıtlar', trailing: '${items.length} sonuç'),
          const SizedBox(height: 8),
          if (items.isEmpty)
            const EmptyView(
              icon: Icons.search_off,
              title: 'Kayıt bulunamadı',
              message: 'Arama veya kategori filtresini değiştirebilirsin.',
            )
          else
            ...items.map((e) => ExpenseTile(expense: e)),
        ],
      ),
    );
  }
}

class ConverterPage extends StatefulWidget {
  const ConverterPage({super.key});
  @override
  State<ConverterPage> createState() => _ConverterPageState();
}

class _ConverterPageState extends State<ConverterPage> {
  final controller = TextEditingController();
  double? amount;
  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final units = state.units.where((u) => u.isActive && u.price > 0).toList();
    return PageFrame(
      title: 'Dönüştür',
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Bir tutarın gerçek hayattaki karşılığı',
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Tutarı gir; aktif tüm birimleri aynı anda gör.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 18),
                  TextField(
                    controller: controller,
                    autofocus: false,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                    ),
                    decoration: const InputDecoration(
                      prefixText: '₺ ',
                      hintText: '1.500,50',
                    ),
                    onChanged: (v) =>
                        setState(() => amount = AppFormatters.parseMoney(v)),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          SectionTitle(
            title: 'Karşılıklar',
            trailing: '${units.length} aktif birim',
          ),
          const SizedBox(height: 10),
          if (units.isEmpty)
            const EmptyView(
              icon: Icons.toggle_off_outlined,
              title: 'Aktif birim yok',
              message: 'Profil ekranından en az bir birimi etkinleştir.',
            )
          else
            ...units.map(
              (u) => Card(
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 10,
                  ),
                  leading: Text(u.icon, style: const TextStyle(fontSize: 30)),
                  title: Text(
                    u.name,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(
                    '1 ${u.name.toLowerCase()} = ${AppFormatters.money(u.price)}',
                  ),
                  trailing: TweenAnimationBuilder<double>(
                    tween: Tween(end: amount == null ? 0 : amount! / u.price),
                    duration: const Duration(milliseconds: 350),
                    builder: (_, value, __) => Text(
                      amount == null ? '—' : AppFormatters.decimal(value),
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        color: AppColors.accent,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          if (amount != null && amount! > 0) ...[
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: () =>
                  showExpenseEditor(context, initialAmount: amount!),
              icon: const Icon(Icons.add),
              label: const Text('Harcama olarak kaydet'),
            ),
          ],
        ],
      ),
    );
  }
}

class SubscriptionsPage extends StatelessWidget {
  const SubscriptionsPage({super.key});
  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final unit = state.primaryUnit;
    return PageFrame(
      title: 'Abonelikler',
      actions: [
        IconButton(
          tooltip: 'Abonelik ekle',
          onPressed: () => showSubscriptionEditor(context),
          icon: const Icon(Icons.add),
        ),
      ],
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'AYLIK ORTALAMA',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1,
                    ),
                  ),
                  const SizedBox(height: 6),
                  FittedBox(
                    child: Text(
                      AppFormatters.money(state.monthlySubscriptions),
                      style: const TextStyle(
                        fontSize: 34,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Yıllık karşılığı ${AppFormatters.money(state.monthlySubscriptions * 12)}${unit == null ? '' : ' • ${AppFormatters.decimal(state.monthlySubscriptions / unit.price)} ${unit.name.toLowerCase()}'}',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 22),
          SectionTitle(
            title: 'Aboneliklerin',
            trailing:
                '${state.subscriptions.where((s) => s.isActive).length} aktif',
          ),
          const SizedBox(height: 10),
          if (state.subscriptions.isEmpty)
            const EmptyView(
              icon: Icons.autorenew,
              title: 'Abonelik eklenmedi',
              message:
                  'Düzenli ödemelerini ekleyerek gerçek aylık maliyetini gör.',
            )
          else
            ...state.subscriptions.map(
              (s) => Card(
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  leading: Text(s.icon, style: const TextStyle(fontSize: 28)),
                  title: Text(
                    s.name,
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      decoration: s.isActive
                          ? null
                          : TextDecoration.lineThrough,
                    ),
                  ),
                  subtitle: Text(
                    '${AppFormatters.money(s.price)} / ${s.period == BillingPeriod.monthly ? 'ay' : 'yıl'}${s.renewalDate == null ? '' : ' • ${DateFormat('d MMM', 'tr_TR').format(s.renewalDate!)}'}',
                  ),
                  trailing: PopupMenuButton<String>(
                    onSelected: (v) {
                      if (v == 'edit')
                        showSubscriptionEditor(context, existing: s);
                      if (v == 'toggle')
                        state.saveSubscription(
                          s.copyWith(isActive: !s.isActive),
                        );
                      if (v == 'delete') state.deleteSubscription(s.id);
                    },
                    itemBuilder: (_) => [
                      PopupMenuItem(
                        value: 'toggle',
                        child: Text(s.isActive ? 'Pasif yap' : 'Aktif yap'),
                      ),
                      const PopupMenuItem(
                        value: 'edit',
                        child: Text('Düzenle'),
                      ),
                      const PopupMenuItem(value: 'delete', child: Text('Sil')),
                    ],
                  ),
                ),
              ),
            ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: () => showSubscriptionEditor(context),
            icon: const Icon(Icons.add),
            label: const Text('Abonelik ekle'),
          ),
        ],
      ),
    );
  }
}

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});
  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final settings = context.watch<SettingsProvider>();
    return PageFrame(
      title: 'Profil ve ayarlar',
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Card(
            child: ListTile(
              contentPadding: const EdgeInsets.all(18),
              leading: CircleAvatar(
                radius: 28,
                backgroundColor: AppColors.accent.withValues(alpha: .18),
                child: Text(state.avatar, style: const TextStyle(fontSize: 28)),
              ),
              title: Text(
                state.userName,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 19,
                ),
              ),
              subtitle: Text(
                state.monthlyBudget > 0
                    ? 'Aylık hedef: ${AppFormatters.money(state.monthlyBudget)}'
                    : 'Aylık hedef belirlenmedi',
              ),
              trailing: IconButton(
                onPressed: () => showProfileEditor(context),
                icon: const Icon(Icons.edit_outlined),
              ),
            ),
          ),
          const SizedBox(height: 20),
          const SectionTitle(title: 'Görünüm'),
          const SizedBox(height: 8),
          Card(
            child: SwitchListTile(
              title: const Text('Koyu tema'),
              subtitle: const Text('Göz yormayan kömür tonları'),
              value: settings.settings.darkMode,
              onChanged: (_) => settings.toggleTheme(),
              secondary: const Icon(Icons.dark_mode_outlined),
            ),
          ),
          const SizedBox(height: 20),
          const SectionTitle(title: 'Birimler'),
          const SizedBox(height: 8),
          ...state.units.map(
            (u) => Card(
              child: ListTile(
                leading: Text(u.icon, style: const TextStyle(fontSize: 26)),
                title: Text(
                  u.name,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: Text(AppFormatters.money(u.price)),
                onTap: () => showUnitEditor(context, u),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Radio<String>(
                      value: u.id,
                      groupValue: state.primaryUnit?.id,
                      onChanged: u.isActive
                          ? (v) => state.setPrimaryUnit(v!)
                          : null,
                    ),
                    Switch(
                      value: u.isActive,
                      onChanged: (value) {
                        final i = state.units.indexOf(u);
                        state.units[i] = u.copyWith(isActive: value);
                        state.saveUnits();
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: () => showUnitEditor(context, null),
            icon: const Icon(Icons.add),
            label: const Text('Özel birim ekle'),
          ),
          const SizedBox(height: 24),
          Card(
            child: const Padding(
              padding: EdgeInsets.all(18),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.verified_user_outlined, color: AppColors.success),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Finans verilerin yalnızca bu cihazda saklanır. Dönermatik hesap, reklam veya izleme sistemi kullanmaz.',
                    ),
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

class ExpenseTile extends StatelessWidget {
  final ExpenseModel expense;
  final bool compact;
  const ExpenseTile({super.key, required this.expense, this.compact = false});
  @override
  Widget build(BuildContext context) {
    final category = DefaultCategories.byId(expense.categoryId);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Card(
        child: ListTile(
          onTap: compact
              ? null
              : () => showExpenseEditor(context, existing: expense),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 6,
          ),
          leading: CircleAvatar(
            backgroundColor: Theme.of(
              context,
            ).colorScheme.surfaceContainerHighest,
            child: Text(category.icon),
          ),
          title: Text(
            expense.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          subtitle: Text(
            '${category.name} • ${DateFormat('d MMM, HH:mm', 'tr_TR').format(expense.date)}',
          ),
          trailing: Text(
            AppFormatters.money(expense.amount),
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
        ),
      ),
    );
  }
}

class MetricCard extends StatelessWidget {
  final String label, value;
  final IconData icon;
  const MetricCard({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
  });
  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.accent),
          const SizedBox(height: 14),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 17),
          ),
          const SizedBox(height: 3),
          Text(label, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    ),
  );
}

class SectionTitle extends StatelessWidget {
  final String title;
  final String? trailing;
  const SectionTitle({super.key, required this.title, this.trailing});
  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Text(
          title,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
        ),
      ),
      if (trailing != null)
        Text(trailing!, style: Theme.of(context).textTheme.bodySmall),
    ],
  );
}

class InsightCard extends StatelessWidget {
  final String text;
  const InsightCard({super.key, required this.text});
  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(18),
      child: Row(
        children: [
          const Icon(Icons.lightbulb_outline, color: AppColors.accent),
          const SizedBox(width: 12),
          Expanded(child: Text(text)),
        ],
      ),
    ),
  );
}

class EmptyView extends StatelessWidget {
  final IconData icon;
  final String title, message;
  const EmptyView({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
  });
  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        children: [
          Icon(icon, size: 38, color: AppColors.accent),
          const SizedBox(height: 12),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17),
          ),
          const SizedBox(height: 6),
          Text(message, textAlign: TextAlign.center),
        ],
      ),
    ),
  );
}

class ErrorView extends StatelessWidget {
  final String message;
  final Future<void> Function() retry;
  const ErrorView({super.key, required this.message, required this.retry});
  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 48),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 18),
            FilledButton(onPressed: retry, child: const Text('Tekrar dene')),
          ],
        ),
      ),
    ),
  );
}

Future<void> showExpenseEditor(
  BuildContext context, {
  ExpenseModel? existing,
  double? initialAmount,
}) async {
  final state = context.read<AppState>();
  final name = TextEditingController(text: existing?.name ?? '');
  final amount = TextEditingController(
    text:
        existing?.amount.toString().replaceAll('.', ',') ??
        initialAmount?.toString().replaceAll('.', ',') ??
        '',
  );
  final note = TextEditingController(text: existing?.note ?? '');
  var category = existing?.categoryId ?? 'food';
  var date = existing?.date ?? DateTime.now();
  var saving = false;
  await showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (sheetContext) => StatefulBuilder(
      builder: (context, setModalState) => Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          20,
          20,
          MediaQuery.viewInsetsOf(context).bottom + 20,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                existing == null ? 'Harcama ekle' : 'Harcamayı düzenle',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 18),
              TextField(
                controller: amount,
                autofocus: true,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Tutar',
                  prefixText: '₺ ',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: name,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Açıklama',
                  hintText: 'Örn. Öğle yemeği',
                ),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: category,
                decoration: const InputDecoration(labelText: 'Kategori'),
                items: DefaultCategories.categories
                    .map(
                      (c) => DropdownMenuItem(
                        value: c.id,
                        child: Text('${c.icon} ${c.name}'),
                      ),
                    )
                    .toList(),
                onChanged: (v) => category = v!,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: note,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Not (isteğe bağlı)',
                ),
              ),
              const SizedBox(height: 12),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.calendar_today_outlined),
                title: const Text('Tarih'),
                subtitle: Text(
                  DateFormat('d MMMM y, HH:mm', 'tr_TR').format(date),
                ),
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    firstDate: DateTime(2020),
                    lastDate: DateTime.now(),
                    initialDate: date,
                  );
                  if (picked != null)
                    setModalState(
                      () => date = DateTime(
                        picked.year,
                        picked.month,
                        picked.day,
                        date.hour,
                        date.minute,
                      ),
                    );
                },
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  if (existing != null)
                    TextButton(
                      onPressed: saving
                          ? null
                          : () async {
                              await state.deleteExpense(existing.id);
                              if (sheetContext.mounted)
                                Navigator.pop(sheetContext);
                            },
                      child: const Text('Sil'),
                    ),
                  const Spacer(),
                  FilledButton(
                    onPressed: saving
                        ? null
                        : () async {
                            final parsed = AppFormatters.parseMoney(
                              amount.text,
                            );
                            if (parsed == null ||
                                parsed <= 0 ||
                                name.text.trim().isEmpty) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Lütfen geçerli bir tutar ve açıklama gir.',
                                  ),
                                ),
                              );
                              return;
                            }
                            setModalState(() => saving = true);
                            final item =
                                existing?.copyWith(
                                  name: name.text.trim(),
                                  amount: parsed,
                                  date: date,
                                  categoryId: category,
                                  note: note.text.trim(),
                                ) ??
                                state.newExpense(
                                  name: name.text.trim(),
                                  amount: parsed,
                                  date: date,
                                  categoryId: category,
                                  note: note.text.trim(),
                                );
                            await state.saveExpense(item);
                            if (sheetContext.mounted)
                              Navigator.pop(sheetContext);
                          },
                    child: Text(saving ? 'Kaydediliyor…' : 'Kaydet'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
  );
  name.dispose();
  amount.dispose();
  note.dispose();
}

Future<void> showSubscriptionEditor(
  BuildContext context, {
  SubscriptionModel? existing,
}) async {
  final state = context.read<AppState>();
  final name = TextEditingController(text: existing?.name ?? '');
  final price = TextEditingController(
    text: existing?.price.toString().replaceAll('.', ',') ?? '',
  );
  var period = existing?.period ?? BillingPeriod.monthly;
  var renewal = existing?.renewalDate;
  var icon = existing?.icon ?? '📱';
  await showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (sheetContext) => StatefulBuilder(
      builder: (context, setModalState) => Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          20,
          20,
          MediaQuery.viewInsetsOf(context).bottom + 20,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  existing == null ? 'Abonelik ekle' : 'Aboneliği düzenle',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              const SizedBox(height: 18),
              TextField(
                controller: name,
                decoration: const InputDecoration(labelText: 'Abonelik adı'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: price,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Tutar',
                  prefixText: '₺ ',
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<BillingPeriod>(
                      initialValue: period,
                      decoration: const InputDecoration(labelText: 'Dönem'),
                      items: const [
                        DropdownMenuItem(
                          value: BillingPeriod.monthly,
                          child: Text('Aylık'),
                        ),
                        DropdownMenuItem(
                          value: BillingPeriod.yearly,
                          child: Text('Yıllık'),
                        ),
                      ],
                      onChanged: (v) => period = v!,
                    ),
                  ),
                  const SizedBox(width: 12),
                  SizedBox(
                    width: 90,
                    child: DropdownButtonFormField<String>(
                      initialValue: icon,
                      decoration: const InputDecoration(labelText: 'İkon'),
                      items: ['📱', '🎬', '🎵', '☁️', '🎮', '🏋️']
                          .map(
                            (e) => DropdownMenuItem(value: e, child: Text(e)),
                          )
                          .toList(),
                      onChanged: (v) => icon = v!,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.event_repeat),
                title: const Text('Yenileme tarihi'),
                subtitle: Text(
                  renewal == null
                      ? 'Belirlenmedi'
                      : DateFormat('d MMMM y', 'tr_TR').format(renewal!),
                ),
                onTap: () async {
                  final d = await showDatePicker(
                    context: context,
                    firstDate: DateTime.now().subtract(
                      const Duration(days: 365),
                    ),
                    lastDate: DateTime.now().add(const Duration(days: 3650)),
                    initialDate: renewal ?? DateTime.now(),
                  );
                  if (d != null) setModalState(() => renewal = d);
                },
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () async {
                    final parsed = AppFormatters.parseMoney(price.text);
                    if (name.text.trim().isEmpty ||
                        parsed == null ||
                        parsed <= 0) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Lütfen geçerli bir ad ve tutar gir.'),
                        ),
                      );
                      return;
                    }
                    final item =
                        existing?.copyWith(
                          name: name.text.trim(),
                          price: parsed,
                          icon: icon,
                          period: period,
                          renewalDate: renewal,
                        ) ??
                        state.newSubscription(
                          name: name.text.trim(),
                          price: parsed,
                          icon: icon,
                          period: period,
                          renewalDate: renewal,
                        );
                    await state.saveSubscription(item);
                    if (sheetContext.mounted) Navigator.pop(sheetContext);
                  },
                  child: const Text('Kaydet'),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
  name.dispose();
  price.dispose();
}

Future<void> showProfileEditor(BuildContext context) async {
  final state = context.read<AppState>();
  final name = TextEditingController(text: state.userName);
  final budget = TextEditingController(
    text: state.monthlyBudget == 0 ? '' : state.monthlyBudget.toString(),
  );
  var avatar = state.avatar;
  await showDialog(
    context: context,
    builder: (dialogContext) => StatefulBuilder(
      builder: (context, setModalState) => AlertDialog(
        title: const Text('Profili düzenle'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: name,
                decoration: const InputDecoration(labelText: 'Adın'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: budget,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Aylık harcama hedefi',
                  prefixText: '₺ ',
                ),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                children: ['😎', '🙂', '🧑‍💻', '🦊', '🐼', '🥙']
                    .map(
                      (e) => ChoiceChip(
                        label: Text(e, style: const TextStyle(fontSize: 22)),
                        selected: avatar == e,
                        onSelected: (_) => setModalState(() => avatar = e),
                      ),
                    )
                    .toList(),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Vazgeç'),
          ),
          FilledButton(
            onPressed: () async {
              await state.saveProfile(
                name.text,
                avatar,
                AppFormatters.parseMoney(budget.text) ?? 0,
              );
              if (dialogContext.mounted) Navigator.pop(dialogContext);
            },
            child: const Text('Kaydet'),
          ),
        ],
      ),
    ),
  );
  name.dispose();
  budget.dispose();
}

Future<void> showUnitEditor(BuildContext context, UnitModel? existing) async {
  final state = context.read<AppState>();
  final name = TextEditingController(text: existing?.name ?? '');
  final price = TextEditingController(
    text: existing?.price.toString().replaceAll('.', ',') ?? '',
  );
  var icon = existing?.icon ?? '✨';
  await showDialog(
    context: context,
    builder: (dialogContext) => StatefulBuilder(
      builder: (context, setModalState) => AlertDialog(
        title: Text(existing == null ? 'Özel birim ekle' : 'Birimi düzenle'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (existing == null)
                TextField(
                  controller: name,
                  decoration: const InputDecoration(labelText: 'Birim adı'),
                ),
              if (existing == null) const SizedBox(height: 12),
              TextField(
                controller: price,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Birim fiyatı',
                  prefixText: '₺ ',
                ),
              ),
              if (existing == null) ...[
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: icon,
                  decoration: const InputDecoration(labelText: 'Simge'),
                  items: ['✨', '🍔', '🎮', '🎟️', '⛽', '📚', '🚕']
                      .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                      .toList(),
                  onChanged: (v) => icon = v!,
                ),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Vazgeç'),
          ),
          FilledButton(
            onPressed: () async {
              final parsed = AppFormatters.parseMoney(price.text);
              if (parsed == null ||
                  parsed <= 0 ||
                  (existing == null && name.text.trim().isEmpty)) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Fiyat sıfırdan büyük olmalı.')),
                );
                return;
              }
              if (existing == null) {
                state.units.add(
                  UnitModel(
                    id: 'custom_${DateTime.now().microsecondsSinceEpoch}',
                    name: name.text.trim(),
                    price: parsed,
                    icon: icon,
                  ),
                );
              } else {
                final i = state.units.indexOf(existing);
                state.units[i] = existing.copyWith(price: parsed);
              }
              await state.saveUnits();
              if (dialogContext.mounted) Navigator.pop(dialogContext);
            },
            child: const Text('Kaydet'),
          ),
        ],
      ),
    ),
  );
  name.dispose();
  price.dispose();
}
