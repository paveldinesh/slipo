import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'analytics_controller.dart';
import '../../../theme/app_colors.dart';

class AnalyticsScreen extends ConsumerWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(analyticsDataProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final bg = isDark ? AppColors.bgDark : AppColors.bgLight;
    final cardBg = isDark ? AppColors.surfaceDark : Colors.white;
    final textPrimary = isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight;
    final textSec = isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;

    final rupee = NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);

    double maxBar = 1.0;
    for (final p in data.monthlyTrend) {
      if (p.amount > maxBar) maxBar = p.amount;
    }

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        elevation: 0,
        centerTitle: false,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded, color: textPrimary, size: 20),
          onPressed: () => context.pop())),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Summary cards ──────────────────────────────────────────────
            Row(
              children: [
                Expanded(
                  child: _SummaryCard(
                    label: 'Yearly Spend',
                    value: rupee.format(data.totalSpendYear),
                    icon: Icons.account_balance_wallet_outlined,
                    iconColor: AppColors.primary,
                    iconBg: AppColors.primaryLight,
                    cardBg: cardBg,
                    textPrimary: textPrimary,
                    textSec: textSec,
                    isDark: isDark)),
                const SizedBox(width: 12),
                Expanded(
                  child: _SummaryCard(
                    label: 'Monthly Avg',
                    value: rupee.format(data.averageMonthlySpend),
                    icon: Icons.trending_up_rounded,
                    iconColor: AppColors.catGroceryFg,
                    iconBg: AppColors.catGroceryBg,
                    cardBg: cardBg,
                    textPrimary: textPrimary,
                    textSec: textSec,
                    isDark: isDark)),
              ]),
            const SizedBox(height: 20),

            // ── Monthly bar chart ──────────────────────────────────────────
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: isDark ? AppColors.outlineDark : AppColors.outlineLight)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Monthly Spending', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700, color: textPrimary)),
                  const SizedBox(height: 20),
                  SizedBox(
                    height: 140,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: List.generate(data.monthlyTrend.length, (i) {
                        final p = data.monthlyTrend[i];
                        final ratio = (p.amount / maxBar).clamp(0.04, 1.0);
                        final now = DateTime.now();
                        final isCurrentMonth = i == now.month - 1;
                        return Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 2),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                AnimatedContainer(
                                  duration: const Duration(milliseconds: 400),
                                  height: 110 * ratio,
                                  decoration: BoxDecoration(
                                    color: isCurrentMonth
                                        ? AppColors.primary
                                        : (isDark ? AppColors.outlineDark : const Color(0xFFD1E9DC)),
                                    borderRadius: BorderRadius.circular(6))),
                                const SizedBox(height: 8),
                                Text(
                                  p.label,
                                  style: TextStyle(
                                    fontFamily: 'Roboto',
                                    fontWeight: isCurrentMonth ? FontWeight.w700 : FontWeight.w400,
                                    color: isCurrentMonth ? AppColors.primary : textSec)),
                              ])));
                      }))),
                ])),
            const SizedBox(height: 20),

            // ── Category breakdown ─────────────────────────────────────────
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: isDark ? AppColors.outlineDark : AppColors.outlineLight)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Category Breakdown', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700, color: textPrimary)),
                  const SizedBox(height: 18),
                  if (data.categoryDistribution.isEmpty)
                    Center(child: Text('No data yet', style: TextStyle(color: textSec)))
                  else
                    ...(() {
                      final sorted = data.categoryDistribution.entries.toList()
                        ..sort((a, b) => b.value.compareTo(a.value));
                      return sorted.map((entry) {
                        final pct = data.totalSpendYear > 0 ? entry.value / data.totalSpendYear : 0.0;
                        final barColor = _catProgressColor(entry.key);
                        final catBg = _catBg(entry.key);
                        final catIcon = _categoryIcon(entry.key);
                        final catFg = _catFg(entry.key);
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  Container(
                                    width: 28,
                                    height: 28,
                                    decoration: BoxDecoration(color: catBg, borderRadius: BorderRadius.circular(7)),
                                    child: Icon(catIcon, color: catFg, size: 14)),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(entry.key,
                                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600, color: textPrimary))),
                                  Text(
                                    '${rupee.format(entry.value)}  ${(pct * 100).round()}%',
                                    style: Theme.of(context).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w700, color: textPrimary)),
                                ]),
                              const SizedBox(height: 8),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(6),
                                child: LinearProgressIndicator(
                                  value: pct,
                                  minHeight: 7,
                                  backgroundColor: isDark ? AppColors.outlineDark : AppColors.outlineLight,
                                  valueColor: AlwaysStoppedAnimation<Color>(barColor))),
                            ]));
                      }).toList();
                    })(),
                ])),
            const SizedBox(height: 20),

            // ── Top merchants ──────────────────────────────────────────────
            if (data.merchantDistribution.isNotEmpty)
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: cardBg,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: isDark ? AppColors.outlineDark : AppColors.outlineLight)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Top Merchants', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700, color: textPrimary)),
                    const SizedBox(height: 16),
                    ...((() {
                      final sorted = data.merchantDistribution.entries.toList()
                        ..sort((a, b) => b.value.compareTo(a.value));
                      return sorted.take(5).toList().asMap().entries.map((e) {
                        final rank = e.key + 1;
                        final entry = e.value;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Row(
                            children: [
                              Container(
                                width: 28,
                                height: 28,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: rank == 1 ? AppColors.primaryLight : (isDark ? AppColors.outlineDark : AppColors.surfaceVariantLight),
                                  borderRadius: BorderRadius.circular(7)),
                                child: Text(
                                  '$rank',
                                  style: TextStyle(
                                    fontFamily: 'Roboto',
                                    fontWeight: FontWeight.w800,
                                    color: rank == 1 ? AppColors.primary : textSec))),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(entry.key,
                                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500, color: textPrimary))),
                              Text(rupee.format(entry.value),
                                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700, color: textPrimary)),
                            ]));
                      }).toList();
                    })()),
                  ])),
          ])));
  }
}

// ── Widgets ───────────────────────────────────────────────────────────────────

class _SummaryCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final Color cardBg;
  final Color textPrimary;
  final Color textSec;
  final bool isDark;

  const _SummaryCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.cardBg,
    required this.textPrimary,
    required this.textSec,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isDark ? AppColors.outlineDark : AppColors.outlineLight)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(color: iconBg, borderRadius: BorderRadius.circular(10)),
            child: Icon(icon, color: iconColor, size: 18)),
          const SizedBox(height: 12),
          Text(label, style: Theme.of(context).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w500, color: textSec)),
          const SizedBox(height: 4),
          Text(value, style: TextStyle(fontFamily: 'Roboto', fontWeight: FontWeight.w800, color: textPrimary)),
        ]));
  }
}

// ── Helpers ───────────────────────────────────────────────────────────────────

Color _catProgressColor(String cat) {
  switch (cat.toLowerCase()) {
    case 'electronics': return AppColors.catElectrFg;
    case 'food': return AppColors.catFoodFg;
    case 'fashion': return AppColors.catFashionFg;
    case 'grocery': return AppColors.catGroceryFg;
    case 'travel': return AppColors.catTravelFg;
    case 'health': return AppColors.catHealthFg;
    default: return AppColors.catOtherFg;
  }
}

Color _catBg(String cat) {
  switch (cat.toLowerCase()) {
    case 'electronics': return AppColors.catElectrBg;
    case 'food': return AppColors.catFoodBg;
    case 'fashion': return AppColors.catFashionBg;
    case 'grocery': return AppColors.catGroceryBg;
    case 'travel': return AppColors.catTravelBg;
    case 'health': return AppColors.catHealthBg;
    default: return AppColors.catOtherBg;
  }
}

Color _catFg(String cat) => _catProgressColor(cat);

IconData _categoryIcon(String cat) {
  switch (cat.toLowerCase()) {
    case 'electronics': return Icons.electrical_services_rounded;
    case 'food': return Icons.restaurant_rounded;
    case 'fashion': return Icons.shopping_bag_rounded;
    case 'grocery': return Icons.shopping_cart_rounded;
    case 'travel': return Icons.flight_takeoff_rounded;
    case 'health': return Icons.local_hospital_rounded;
    default: return Icons.receipt_long_rounded;
  }
}
