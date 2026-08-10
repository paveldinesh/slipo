import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../home/presentation/dashboard_controller.dart';
import '../../receipt/domain/receipt_model.dart';

final searchQueryProvider = StateProvider<String>((ref) => '');
final searchFilterProvider = StateProvider<String>((ref) => 'All');

final searchResultsProvider = Provider<List<ReceiptModel>>((ref) {
  final receipts = ref.watch(dashboardReceiptsProvider).value ?? [];
  final query = ref.watch(searchQueryProvider).trim().toLowerCase();
  final filter = ref.watch(searchFilterProvider);

  if (query.isEmpty) {
    return receipts.where((r) {
      if (filter == 'Warranty') return r.warrantyMonths != null && r.warrantyMonths! > 0;
      return true;
    }).toList();
  }

  return receipts.where((r) {
    final matchesMerchant = r.merchant.toLowerCase().contains(query);
    final matchesCategory = r.category.toLowerCase().contains(query);
    final matchesInvoice = r.invoiceNumber.toLowerCase().contains(query);
    final matchesProducts = r.products.any((p) => p.name.toLowerCase().contains(query));

    bool matchesAmount = false;
    final parsedQueryVal = double.tryParse(query);
    if (parsedQueryVal != null) {
      matchesAmount = (r.totalAmount - parsedQueryVal).abs() < 10.0;
    }

    final isMatched = matchesMerchant || matchesCategory || matchesInvoice || matchesProducts || matchesAmount;

    if (filter == 'Warranty') {
      return isMatched && r.warrantyMonths != null && r.warrantyMonths! > 0;
    }
    if (filter == 'Amount') {
      return matchesAmount;
    }
    if (filter == 'Category') {
      return matchesCategory;
    }

    return isMatched;
  }).toList();
});
