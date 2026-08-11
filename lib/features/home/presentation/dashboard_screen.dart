import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../theme/app_colors.dart';
import 'dashboard_controller.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../receipt/domain/receipt_model.dart';
import '../../../core/constants/spacing.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  String _selectedFilter = 'All';

  @override
  Widget build(BuildContext context) {
    final stats = ref.watch(dashboardStatsProvider);
    final authState = ref.watch(authControllerProvider);
    final user = authState.value;
    final displayName = user?.displayName ?? 'Pavel';
    final photoUrl = user?.photoUrl;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final totalFormatted = stats.totalSpendMonth.toStringAsFixed(2);
    final totalMain = totalFormatted.split('.')[0];
    final totalCents = totalFormatted.split('.')[1];

    return Scaffold(
        backgroundColor: AppColors.heroDark,
        body: Column(children: [
          // ─────────────────────────────────────────────────────────────────
          // 1. Dark Hero Header with Ambient Glow & Balance Stack (Static)
          // ─────────────────────────────────────────────────────────────────
          Container(
              color: AppColors.heroDark,
              child: SafeArea(
                  bottom: false,
                  child: Padding(
                      padding: const EdgeInsets.fromLTRB(
                          spaceLg, spaceSm, spaceLg, spaceLg),
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Top Row: User Avatar & Notification Action
                            Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  GestureDetector(
                                      onTap: () => context.go('/profile'),
                                      child: Row(children: [
                                        Container(
                                            padding: const EdgeInsets.all(2),
                                            decoration: BoxDecoration(
                                                shape: BoxShape.circle,
                                                border: Border.all(
                                                    color: AppColors.dotCyan
                                                        .withValues(alpha: 0.6),
                                                    width: 1.5)),
                                            child: CircleAvatar(
                                                radius: 20,
                                                backgroundColor: Colors.white24,
                                                backgroundImage:
                                                    photoUrl != null && photoUrl.isNotEmpty
                                                        ? NetworkImage(photoUrl)
                                                        : null,
                                                child: (photoUrl == null || photoUrl.isEmpty)
                                                    ? Text(
                                                        displayName.isNotEmpty
                                                            ? displayName
                                                                .substring(0, 1)
                                                                .toUpperCase()
                                                            : 'P',
                                                        style: Theme.of(context)
                                                            .textTheme
                                                            .bodyLarge
                                                            ?.copyWith(
                                                                color: Colors.white,
                                                                fontWeight: FontWeight.bold))
                                                    : null)),
                                      ])),
                                  GestureDetector(
                                      onTap: () => context.go('/profile'),
                                      child: Container(
                                          width: 40,
                                          height: 40,
                                          decoration: BoxDecoration(
                                              color: Colors.white
                                                  .withValues(alpha: 0.08),
                                              shape: BoxShape.circle),
                                          child: const Icon(
                                              Icons.notifications_none_rounded,
                                              color: Colors.white70,
                                              size: 20))),
                                ]),
                            const SizedBox(height: spaceLg),

                            // Middle: Current Month Spending (Hero Section - Swapped)
                            Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Current Month Spending',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(
                                              color: Colors.white
                                                  .withValues(alpha: 0.65),
                                              fontWeight: FontWeight.w500)),
                                  const SizedBox(height: spaceXs),
                                  Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.baseline,
                                      textBaseline: TextBaseline.alphabetic,
                                      children: [
                                        Text('₹ $totalMain',
                                            style: Theme.of(context)
                                                .textTheme
                                                .displayLarge
                                                ?.copyWith(
                                                    color: Colors.white,
                                                    letterSpacing: -0.5)),
                                        Text(' .$totalCents',
                                            style: Theme.of(context)
                                                .textTheme
                                                .titleLarge
                                                ?.copyWith(
                                                    color: Colors.white
                                                        .withValues(
                                                            alpha: 0.45),
                                                    fontWeight:
                                                        FontWeight.w600)),
                                      ]),
                                ]),
                            const SizedBox(height: spaceLg),

                            // Sub-Metrics Card: Total Spend & Active Warranties (Swapped Detail & Cleaned up FAB)
                            Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(spaceMd),
                                decoration: BoxDecoration(
                                    color: AppColors.heroCardDark,
                                    borderRadius: BorderRadius.circular(24),
                                    border: Border.all(
                                        color: Colors.white
                                            .withValues(alpha: 0.06))),
                                child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text('Total Spend',
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .bodySmall
                                                    ?.copyWith(
                                                        color: Colors.white
                                                            .withValues(
                                                                alpha: 0.6))),
                                            const SizedBox(height: spaceXs),
                                            Text(
                                                '₹${stats.totalSpendAllTime.toStringAsFixed(0)}',
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .bodyLarge
                                                    ?.copyWith(
                                                        color: Colors.white,
                                                        fontWeight:
                                                            FontWeight.bold)),
                                          ]),
                                      Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text('Active Warranties',
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .bodySmall
                                                    ?.copyWith(
                                                        color: Colors.white
                                                            .withValues(
                                                                alpha: 0.6))),
                                            const SizedBox(height: spaceXs),
                                            Text('${stats.activeWarranties}',
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .bodyLarge
                                                    ?.copyWith(
                                                        color: Colors.white,
                                                        fontWeight:
                                                            FontWeight.bold)),
                                          ]),
                                    ])),
                          ])))),

          // ─────────────────────────────────────────────────────────────────
          // 2. White/Dark Top-Rounded Bottom Sheet Container (Expanded & Indepently Scrollable Transactions)
          // ─────────────────────────────────────────────────────────────────
          Expanded(
              child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                      color: isDark ? AppColors.surfaceDark : Colors.white,
                      borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(32))),
                  padding:
                      const EdgeInsets.fromLTRB(spaceLg, spaceLg, spaceLg, 0),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Clean Transactions Heading & View all Action (Static)
                        Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Transactions',
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleLarge
                                      ?.copyWith(
                                          color: isDark
                                              ? AppColors.textPrimaryDark
                                              : AppColors.textPrimaryLight,
                                          fontWeight: FontWeight.w300)),
                              TextButton(
                                  onPressed: () => context.go('/search'),
                                  child: Text('View all',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyMedium
                                          ?.copyWith(
                                              color: isDark
                                                  ? AppColors.neonCyan
                                                  : AppColors.primary,
                                              fontWeight: FontWeight.w600))),
                            ]),
                        const SizedBox(height: spaceSm),

                        // Clean Filter Action Bar positioned below the primary metric section (Static)
                        SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                                children: [
                              'All',
                              'Electronics',
                              'Food',
                              'Fashion',
                              'Grocery'
                            ].map((filter) {
                              final isSelected = _selectedFilter == filter;
                              return Padding(
                                  padding:
                                      const EdgeInsets.only(right: spaceSm),
                                  child: ChoiceChip(
                                      label: Text(filter),
                                      selected: isSelected,
                                      onSelected: (selected) {
                                        setState(
                                            () => _selectedFilter = filter);
                                      },
                                      backgroundColor: isDark
                                          ? AppColors.surfaceVariantDark
                                          : AppColors.primaryLight,
                                      selectedColor: isDark
                                          ? AppColors.neonCyan
                                          : AppColors.primary,
                                      labelStyle: Theme.of(context)
                                          .textTheme
                                          .labelSmall
                                          ?.copyWith(
                                              color: isSelected
                                                  ? (isDark
                                                      ? Colors.black
                                                      : Colors.white)
                                                  : (isDark
                                                      ? Colors.white70
                                                      : AppColors.primary),
                                              fontWeight: isSelected
                                                  ? FontWeight.bold
                                                  : FontWeight.normal),
                                      shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(16),
                                          side: BorderSide(
                                              color: isSelected
                                                  ? (isDark
                                                      ? AppColors.neonCyan
                                                      : AppColors.primary)
                                                  : Colors.transparent)),
                                      showCheckmark: false));
                            }).toList())),
                        const SizedBox(height: spaceMd),

                        // Expiring Warranty Alert Banner (Static)
                        if (stats.expiringWarranties.isNotEmpty)
                          GestureDetector(
                              onTap: () => context.go('/warranty'),
                              child: Container(
                                  margin:
                                      const EdgeInsets.only(bottom: spaceMd),
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: spaceMd, vertical: 14),
                                  decoration: BoxDecoration(
                                      color: AppColors.warrantyAmberBg,
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(
                                          color: AppColors.warrantyAmberFg
                                              .withValues(alpha: 0.3))),
                                  child: Row(children: [
                                    const Icon(Icons.shield_rounded,
                                        color: AppColors.warrantyAmberFg,
                                        size: 20),
                                    const SizedBox(width: spaceSm),
                                    Expanded(
                                        child: Text(
                                            '${stats.expiringWarranties.length} ${stats.expiringWarranties.length == 1 ? 'warranty' : 'warranties'} expiring soon',
                                            style: Theme.of(context)
                                                .textTheme
                                                .bodyMedium
                                                ?.copyWith(
                                                    color: AppColors
                                                        .warrantyAmberFg,
                                                    fontWeight:
                                                        FontWeight.w600))),
                                    const Icon(Icons.arrow_forward_ios_rounded,
                                        color: AppColors.warrantyAmberFg,
                                        size: 14),
                                  ]))),

                        // Scrollable Filtered Transactions List Feed
                        Expanded(
                            child: ListView(
                                padding: const EdgeInsets.only(bottom: 120),
                                physics: const AlwaysScrollableScrollPhysics(),
                                children: stats.recentReceipts.isNotEmpty
                                    ? stats.recentReceipts
                                        .where((r) =>
                                            _selectedFilter == 'All' ||
                                            r.category.toLowerCase().contains(
                                                _selectedFilter.toLowerCase()))
                                        .map((r) => _buildFintechReceiptCard(
                                            r, isDark, context))
                                        .toList()
                                    : [
                                        if (_selectedFilter == 'All' ||
                                            _selectedFilter ==
                                                'Electronics') ...[
                                          _buildSampleReceiptCard(
                                              logoText: '',
                                              title: 'Apple Store',
                                              date: '14 July',
                                              category: 'ELECTRONICS',
                                              amount: '-₹1,42,990',
                                              dotColor: AppColors.dotCyan,
                                              badgeText: '186D LEFT',
                                              isDark: isDark,
                                              context: context),
                                          _buildSampleReceiptCard(
                                              logoText: 'RD',
                                              title: 'Reliance Digital',
                                              date: '10 July',
                                              category: 'ELECTRONICS',
                                              amount: '-₹18,500',
                                              dotColor: AppColors.dotCyan,
                                              badgeText: '365D LEFT',
                                              isDark: isDark,
                                              context: context),
                                        ],
                                        if (_selectedFilter == 'All' ||
                                            _selectedFilter == 'Food') ...[
                                          _buildSampleReceiptCard(
                                              logoText: 'SB',
                                              title: 'Starbucks Coffee',
                                              date: '24 July',
                                              category: 'FOOD',
                                              amount: '-₹450',
                                              dotColor: AppColors.dotYellow,
                                              isDark: isDark,
                                              context: context),
                                          _buildSampleReceiptCard(
                                              logoText: 'BT',
                                              title: 'Blue Tokai Coffee',
                                              date: '21 July',
                                              category: 'FOOD',
                                              amount: '-₹320',
                                              dotColor: AppColors.dotYellow,
                                              isDark: isDark,
                                              context: context),
                                        ],
                                        if (_selectedFilter == 'All' ||
                                            _selectedFilter == 'Fashion') ...[
                                          _buildSampleReceiptCard(
                                              logoText: 'ZR',
                                              title: 'Zara Clothing',
                                              date: '18 July',
                                              category: 'FASHION',
                                              amount: '-₹3,499',
                                              dotColor: AppColors.dotBlue,
                                              badgeText: '12D LEFT',
                                              isDark: isDark,
                                              context: context),
                                          _buildSampleReceiptCard(
                                              logoText: 'NK',
                                              title: 'Nike Store',
                                              date: '12 July',
                                              category: 'FASHION',
                                              amount: '-₹8,999',
                                              dotColor: AppColors.dotBlue,
                                              badgeText: '90D LEFT',
                                              isDark: isDark,
                                              context: context),
                                        ],
                                        if (_selectedFilter == 'All' ||
                                            _selectedFilter == 'Grocery') ...[
                                          _buildSampleReceiptCard(
                                              logoText: 'WF',
                                              title: 'Whole Foods',
                                              date: '25 July',
                                              category: 'GROCERY',
                                              amount: '-₹2,100',
                                              dotColor: AppColors.dotCyan,
                                              isDark: isDark,
                                              context: context),
                                        ],
                                        if (_selectedFilter == 'All') ...[
                                          _buildSampleReceiptCard(
                                              logoText: 'UB',
                                              title: 'Uber Ride',
                                              date: '23 July',
                                              category: 'TRAVEL',
                                              amount: '-₹680',
                                              dotColor: AppColors.dotBlue,
                                              isDark: isDark,
                                              context: context),
                                          _buildSampleReceiptCard(
                                              logoText: 'AP',
                                              title: 'Apollo Pharmacy',
                                              date: '15 July',
                                              category: 'HEALTH',
                                              amount: '-₹1,250',
                                              dotColor: AppColors.dotCyan,
                                              isDark: isDark,
                                              context: context),
                                        ],
                                      ])),
                      ]))),
        ]));
  }

  Widget _buildFintechReceiptCard(
      ReceiptModel r, bool isDark, BuildContext context) {
    final dateStr =
        '${r.purchaseDate.day} ${_monthShortName(r.purchaseDate.month)}';
    final isElectronics = r.category.toLowerCase().contains('elec');
    final isFood = r.category.toLowerCase().contains('food');
    final dotColor = isElectronics
        ? AppColors.dotCyan
        : (isFood ? AppColors.dotYellow : AppColors.dotBlue);

    String? badgeText;
    if (r.warrantyMonths != null && r.warrantyMonths! > 0) {
      final expiryDate =
          r.purchaseDate.add(Duration(days: r.warrantyMonths! * 30));
      final diffDays = expiryDate.difference(DateTime.now()).inDays;
      if (diffDays > 0) {
        badgeText = '${diffDays}D LEFT';
      }
    }

    return _buildSampleReceiptCard(
        logoText: r.merchant.length >= 2
            ? r.merchant.substring(0, 2).toUpperCase()
            : r.merchant,
        title: r.merchant,
        date: dateStr,
        category: r.category.toUpperCase(),
        amount: '-₹${r.totalAmount.toStringAsFixed(0)}',
        dotColor: dotColor,
        badgeText: badgeText,
        isDark: isDark,
        context: context,
        onTap: () => context.push('/receipt/${r.id}'));
  }

  String _monthShortName(int month) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec'
    ];
    if (month >= 1 && month <= 12) return months[month - 1];
    return '';
  }

  Widget _buildSampleReceiptCard({
    required String logoText,
    required String title,
    required String date,
    required String category,
    required String amount,
    required Color dotColor,
    String? badgeText,
    required bool isDark,
    required BuildContext context,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
        onTap: onTap ?? () => context.go('/search'),
        child: Container(
            padding: const EdgeInsets.symmetric(vertical: spaceSm),
            margin: const EdgeInsets.only(bottom: spaceMd),
            child: Row(children: [
              Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                      color: isDark
                          ? AppColors.surfaceVariantDark
                          : AppColors.primaryLight,
                      shape: BoxShape.circle),
                  alignment: Alignment.center,
                  child: Text(logoText,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: isDark
                              ? AppColors.textPrimaryDark
                              : Colors.black87))),
              const SizedBox(width: spaceMd),

              // Merchant Title & Date/Category Subtitle
              Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    Text(
                        title.length > 14 ? '${title.substring(0, 14)}...' : title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            fontWeight: FontWeight.w500,
                            color: isDark
                                ? AppColors.textPrimaryDark
                                : AppColors.textPrimaryLight)),
                    const SizedBox(height: spaceXs),
                    Row(children: [
                      Text(date,
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall
                              ?.copyWith(
                                  color: isDark
                                      ? AppColors.textSecondaryDark
                                      : AppColors.textSecondaryLight)),
                      const SizedBox(width: spaceSm),
                      Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                              color: isDark
                                  ? AppColors.surfaceVariantDark
                                  : AppColors.primaryLight,
                              borderRadius: BorderRadius.circular(6)),
                          child: Text(category,
                              style: Theme.of(context)
                                  .textTheme
                                  .labelSmall
                                  ?.copyWith(
                                      color: isDark
                                          ? AppColors.textSecondaryDark
                                          : AppColors.textSecondaryLight,
                                      fontWeight: FontWeight.bold))),
                    ]),
                  ])),

              // Trailing Amount & Warranty Pill
              Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Text(amount,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: amount.startsWith('+')
                            ? (isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight)
                            : AppColors.error)),
                if (badgeText != null) ...[
                  const SizedBox(height: spaceXs),
                  Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                          color: AppColors.warrantyGreenBg,
                          borderRadius: BorderRadius.circular(6)),
                      child: Text(badgeText,
                          style: Theme.of(context)
                              .textTheme
                              .labelSmall
                              ?.copyWith(
                                  color: AppColors.warrantyGreenFg,
                                  fontWeight: FontWeight.bold))),
                ],
              ]),
            ])));
  }
}
