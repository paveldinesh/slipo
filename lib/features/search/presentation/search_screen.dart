import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'search_controller.dart';
import '../../../theme/app_colors.dart';


class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _textCtrl = TextEditingController();

  @override
  void dispose() {
    _textCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final results = ref.watch(searchResultsProvider);
    final filter = ref.watch(searchFilterProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final bg = isDark ? AppColors.bgDark : AppColors.bgLight;
    final cardBg = isDark ? AppColors.surfaceDark : Colors.white;
    final textPrimary = isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight;
    final textSec = isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;
    final inputBg = isDark ? AppColors.surfaceVariantDark : Colors.white;

    final rupee = NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);

    return Scaffold(
      backgroundColor: bg,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 20),

            // ── Search bar ─────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Container(
                decoration: BoxDecoration(
                  color: inputBg,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: isDark ? AppColors.outlineDark : AppColors.outlineLight)),
                child: TextField(
                  controller: _textCtrl,
                  onChanged: (v) => ref.read(searchQueryProvider.notifier).state = v,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: textPrimary),
                  decoration: InputDecoration(
                    hintText: 'Search merchant, category, amount…',
                    hintStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(color: textSec),
                    prefixIcon: Icon(Icons.search_rounded, color: textSec, size: 22),
                    suffixIcon: _textCtrl.text.isNotEmpty
                        ? IconButton(
                            icon: Icon(Icons.clear_rounded, color: textSec, size: 20),
                            onPressed: () {
                              _textCtrl.clear();
                              ref.read(searchQueryProvider.notifier).state = '';
                            })
                        : null,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 14))))),
            const SizedBox(height: 12),

            // ── Filter chips ───────────────────────────────────────────────
            SizedBox(
              height: 36,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                children: ['All', 'Warranty', 'Electronics', 'Food', 'Fashion', 'Grocery', 'Travel'].map((f) {
                  final sel = filter == f;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: GestureDetector(
                      onTap: () => ref.read(searchFilterProvider.notifier).state = f,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: sel ? AppColors.primary : (isDark ? AppColors.surfaceVariantDark : Colors.white),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: sel ? Colors.transparent : (isDark ? AppColors.outlineDark : AppColors.outlineLight))),
                        child: Text(
                          f,
                          style: TextStyle(
                            fontFamily: 'Roboto',
                            fontWeight: FontWeight.w600,
                            color: sel ? Colors.white : textSec)))));
                }).toList())),
            const SizedBox(height: 16),

            // ── Result count ───────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text(
                '${results.length} results',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(color: textSec, fontWeight: FontWeight.w500))),
            const SizedBox(height: 10),

            // ── Result list ────────────────────────────────────────────────
            Expanded(
              child: results.isEmpty
                  ? Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.search_off_rounded, size: 52, color: textSec.withValues(alpha: 0.3)),
                        const SizedBox(height: 14),
                        Text('No receipts found', style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: textSec)),
                        const SizedBox(height: 6),
                        Text('Try a different search term', style: TextStyle(fontFamily: 'Roboto', color: textSec.withValues(alpha: 0.6))),
                      ])
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 80),
                      itemCount: results.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final r = results[index];
                        final parts = r.merchant.split(' | ');
                        final storeName = parts.last;
                        final catColors = _categoryColors(r.category);

                        String? warrantyLabel;
                        Color? wBg, wFg;
                        if (r.warrantyMonths != null && r.warrantyMonths! > 0) {
                          final exp = r.purchaseDate.add(Duration(days: r.warrantyMonths! * 30));
                          final diff = exp.difference(DateTime.now()).inDays;
                          if (diff > 0) {
                            warrantyLabel = '${diff}D LEFT';
                            wBg = diff <= 30 ? AppColors.warningLight : AppColors.warrantyGreenBg;
                            wFg = diff <= 30 ? AppColors.warning : AppColors.warrantyGreenFg;
                          }
                        }

                        return GestureDetector(
                          onTap: () => context.push('/receipt/${r.id}'),
                          child: Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: cardBg,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: isDark ? AppColors.outlineDark : AppColors.outlineLight)),
                            child: Row(
                              children: [
                                Container(
                                  width: 46,
                                  height: 46,
                                  decoration: BoxDecoration(
                                    color: catColors.$3,
                                    borderRadius: BorderRadius.circular(12)),
                                  child: Icon(_categoryIcon(r.category), color: catColors.$2, size: 22)),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        storeName,
                                        style: TextStyle(fontFamily: 'Roboto', fontWeight: FontWeight.w700, color: textPrimary),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis),
                                      const SizedBox(height: 4),
                                      Row(
                                        children: [
                                          Text(
                                            DateFormat('d MMM yyyy').format(r.purchaseDate),
                                            style: Theme.of(context).textTheme.bodySmall?.copyWith(color: textSec)),
                                          const SizedBox(width: 8),
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                            decoration: BoxDecoration(color: catColors.$3, borderRadius: BorderRadius.circular(5)),
                                            child: Text(
                                              r.category.toUpperCase(),
                                              style: Theme.of(context).textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w700, color: catColors.$2))),
                                        ]),
                                    ])),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      rupee.format(r.totalAmount),
                                      style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700, color: textPrimary)),
                                    if (warrantyLabel != null) ...[
                                      const SizedBox(height: 4),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                        decoration: BoxDecoration(color: wBg, borderRadius: BorderRadius.circular(5)),
                                        child: Text(warrantyLabel, style: Theme.of(context).textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w700, color: wFg))),
                                    ],
                                  ]),
                              ])));
                      })),
          ])));
  }
}

// ── Category helpers ──────────────────────────────────────────────────────────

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

(Color, Color, Color) _categoryColors(String cat) {
  switch (cat.toLowerCase()) {
    case 'electronics': return (AppColors.catElectrFg, AppColors.catElectrFg, AppColors.catElectrBg);
    case 'food': return (AppColors.catFoodFg, AppColors.catFoodFg, AppColors.catFoodBg);
    case 'fashion': return (AppColors.catFashionFg, AppColors.catFashionFg, AppColors.catFashionBg);
    case 'grocery': return (AppColors.catGroceryFg, AppColors.catGroceryFg, AppColors.catGroceryBg);
    case 'travel': return (AppColors.catTravelFg, AppColors.catTravelFg, AppColors.catTravelBg);
    case 'health': return (AppColors.catHealthFg, AppColors.catHealthFg, AppColors.catHealthBg);
    default: return (AppColors.catOtherFg, AppColors.catOtherFg, AppColors.catOtherBg);
  }
}
