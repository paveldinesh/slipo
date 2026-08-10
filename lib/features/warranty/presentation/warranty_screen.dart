import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../home/presentation/dashboard_controller.dart';
import '../../../theme/app_colors.dart';



final warrantyFilterProvider = StateProvider<String>((ref) => 'All');

class WarrantyScreen extends ConsumerWidget {
  const WarrantyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final receipts = ref.watch(dashboardReceiptsProvider).value ?? [];
    final filter = ref.watch(warrantyFilterProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final bg = isDark ? AppColors.bgDark : AppColors.bgLight;
    final cardBg = isDark ? AppColors.surfaceDark : Colors.white;
    final textPrimary = isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight;
    final textSec = isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;

    final now = DateTime.now();
    final warrantyItems = receipts.where((r) => r.warrantyMonths != null && r.warrantyMonths! > 0).toList();

    int active = 0, expiring = 0, expired = 0;
    for (final r in warrantyItems) {
      final exp = r.purchaseDate.add(Duration(days: r.warrantyMonths! * 30));
      if (exp.isBefore(now)) {
        expired++;
      } else {
        active++;
        if (exp.difference(now).inDays <= 30) expiring++;
      }
    }

    final filtered = warrantyItems.where((r) {
      final exp = r.purchaseDate.add(Duration(days: r.warrantyMonths! * 30));
      final isExp = exp.isBefore(now);
      final diff = exp.difference(now).inDays;
      switch (filter) {
        case 'Active': return !isExp;
        case 'Expiring': return !isExp && diff <= 30;
        case 'Expired': return isExp;
        default: return true;
      }
    }).toList()
      ..sort((a, b) {
        final expA = a.purchaseDate.add(Duration(days: a.warrantyMonths! * 30));
        final expB = b.purchaseDate.add(Duration(days: b.warrantyMonths! * 30));
        final isExpA = expA.isBefore(now);
        final isExpB = expB.isBefore(now);
        // Active before expired
        if (isExpA != isExpB) return isExpA ? 1 : -1;
        // Active: soonest-expiring first (ascending diff)
        // Expired: most recently expired first (descending, i.e. diff is negative — closer to 0 is more recent)
        return expA.compareTo(expB);
      });

    return Scaffold(
      backgroundColor: bg,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            const SliverToBoxAdapter(
              child: SizedBox(height: 20),
            ),

            // ── Stats row ──────────────────────────────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: Row(
                  children: [
                    Expanded(
                      child: _WarrantyStat(
                        label: 'Active',
                        count: active,
                        color: AppColors.primary,
                        bg: AppColors.primaryLight,
                        isDark: isDark)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _WarrantyStat(
                        label: 'Expiring',
                        count: expiring,
                        color: AppColors.warning,
                        bg: AppColors.warningLight,
                        isDark: isDark)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _WarrantyStat(
                        label: 'Expired',
                        count: expired,
                        color: AppColors.error,
                        bg: AppColors.errorLight,
                        isDark: isDark)),
                  ]))),

            // ── Filter pills ───────────────────────────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: Container(
                  height: 42,
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.surfaceVariantDark : AppColors.surfaceVariantLight,
                    borderRadius: BorderRadius.circular(12)),
                  padding: const EdgeInsets.all(4),
                  child: Row(
                    children: ['All', 'Active', 'Expiring', 'Expired'].map((f) {
                      final sel = f == filter;
                      return Expanded(
                        child: GestureDetector(
                          onTap: () => ref.read(warrantyFilterProvider.notifier).state = f,
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            decoration: BoxDecoration(
                              color: sel ? (isDark ? AppColors.surfaceDark : Colors.white) : Colors.transparent,
                              borderRadius: BorderRadius.circular(8),
                              boxShadow: sel ? [const BoxShadow(color: Color(0x18000000), blurRadius: 4)] : []),
                            alignment: Alignment.center,
                            child: Text(
                              f,
                              style: TextStyle(
                                fontFamily: 'Roboto',
                                fontWeight: sel ? FontWeight.w700 : FontWeight.w500,
                                color: sel ? (isDark ? AppColors.textPrimaryDark : AppColors.primary) : textSec)))));
                    }).toList())))),

            // ── List ──────────────────────────────────────────────────────
            if (filtered.isEmpty)
              SliverPadding(
                padding: const EdgeInsets.only(top: 60),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    children: [
                      Icon(Icons.shield_outlined, size: 52, color: textSec.withValues(alpha: 0.3)),
                      const SizedBox(height: 14),
                      Text('No $filter warranties', style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: textSec)),
                    ])))
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final r = filtered[index];
                      final exp = r.purchaseDate.add(Duration(days: r.warrantyMonths! * 30));
                      final isExp = exp.isBefore(now);
                      final diff = exp.difference(now).inDays;
                      final parts = r.merchant.split(' | ');
                      final title = parts.first;
                      final store = parts.length > 1 ? parts.last : '';

                      Color badgeBg, badgeFg;
                      String badgeLabel;
                      if (isExp) {
                        badgeBg = AppColors.errorLight;
                        badgeFg = AppColors.error;
                        badgeLabel = 'EXPIRED';
                      } else if (diff <= 30) {
                        badgeBg = AppColors.warningLight;
                        badgeFg = AppColors.warning;
                        badgeLabel = '${diff}D LEFT';
                      } else {
                        badgeBg = AppColors.warrantyGreenBg;
                        badgeFg = AppColors.warrantyGreenFg;
                        badgeLabel = '${diff}D LEFT';
                      }

                      final catColors = _categoryColors(r.category);

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Container(
                          decoration: BoxDecoration(
                            color: cardBg,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: isDark ? AppColors.outlineDark : AppColors.outlineLight)),
                          child: InkWell(
                            onTap: () => context.push('/receipt/${r.id}'),
                            borderRadius: BorderRadius.circular(16),
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(16, 14, 4, 14),
                              child: Row(
                                children: [
                                  // Category icon
                                  Container(
                                    width: 44,
                                    height: 44,
                                    decoration: BoxDecoration(
                                      color: catColors.$3,
                                      borderRadius: BorderRadius.circular(12)),
                                    child: Icon(_categoryIcon(r.category), color: catColors.$2, size: 22)),
                                  const SizedBox(width: 14),
                                  // Title + subtitle
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          title,
                                          style: TextStyle(
                                            fontFamily: 'Roboto',
                                            fontWeight: FontWeight.w700,
                                            color: textPrimary),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis),
                                        const SizedBox(height: 4),
                                        Text(
                                          '${store.isNotEmpty ? '$store • ' : ''}Expires ${DateFormat('d MMM yyyy').format(exp)}',
                                          style: Theme.of(context).textTheme.bodySmall?.copyWith(color: textSec)),
                                      ])),
                                  const SizedBox(width: 10),
                                  // Countdown badge
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(color: badgeBg, borderRadius: BorderRadius.circular(8)),
                                    child: Text(
                                      badgeLabel,
                                      style: Theme.of(context).textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w700, color: badgeFg))),
                                  const SizedBox(width: 2),
                                  // ⋮ Quick actions
                                  PopupMenuButton<String>(
                                    icon: Icon(Icons.more_vert_rounded, color: textSec, size: 20),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                                    color: cardBg,
                                    elevation: 6,
                                    padding: EdgeInsets.zero,
                                    onSelected: (value) {
                                      if (value == 'view') {
                                        context.push('/receipt/${r.id}');
                                      } else if (value == 'pdf') {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          const SnackBar(
                                            content: Text('PDF export coming soon'),
                                            duration: Duration(seconds: 2)));
                                      }
                                    },
                                    itemBuilder: (_) => [
                                      PopupMenuItem(
                                        value: 'view',
                                        child: Row(
                                          children: [
                                            Icon(Icons.receipt_long_outlined, size: 18, color: textPrimary),
                                            const SizedBox(width: 10),
                                            Text('View Full Receipt', style: TextStyle(fontFamily: 'Roboto', color: textPrimary)),
                                          ])),
                                      PopupMenuItem(
                                        value: 'pdf',
                                        child: Row(
                                          children: [
                                            const Icon(Icons.picture_as_pdf_outlined, size: 18, color: AppColors.primary),
                                            const SizedBox(width: 10),
                                            Text('Share PDF', style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.primary)),
                                          ])),
                                    ]),
                                ])))));
                    },
                    childCount: filtered.length))),
          ])));
  }
}

class _WarrantyStat extends StatelessWidget {
  final String label;
  final int count;
  final Color color;
  final Color bg;
  final bool isDark;

  const _WarrantyStat({
    required this.label,
    required this.count,
    required this.color,
    required this.bg,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 14),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceVariantDark : bg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.2))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: Theme.of(context).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600, color: color)),
          const SizedBox(height: 6),
          Text('$count', style: Theme.of(context).textTheme.displayMedium?.copyWith(fontWeight: FontWeight.w800, color: color)),
        ]));
  }
}

// ── Category helpers ──────────────────────────────────────────────────────────

IconData _categoryIcon(String cat) {
  switch (cat.toLowerCase()) {
    case 'electronics': return Icons.laptop_mac_rounded;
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

