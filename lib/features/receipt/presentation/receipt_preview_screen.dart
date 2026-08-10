import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'receipt_controller.dart';
import '../../auth/data/auth_repository.dart';
import '../../../theme/app_colors.dart';

class ReceiptPreviewScreen extends ConsumerStatefulWidget {
  final String? imagePath;
  final String? ocrText;
  final List<String>? imagePaths;
  final String? initialPaymentMethod;
  final Map<String, dynamic>? parsedData; // NEW

  const ReceiptPreviewScreen({
    super.key,
    this.imagePath,
    this.ocrText,
    this.imagePaths,
    this.initialPaymentMethod,
    this.parsedData,
  });

  @override
  ConsumerState<ReceiptPreviewScreen> createState() => _ReceiptPreviewScreenState();
}

class _ReceiptPreviewScreenState extends ConsumerState<ReceiptPreviewScreen> {
  final _formKey = GlobalKey<FormState>();
  
  late final TextEditingController _merchantController;
  late final TextEditingController _amountController;
  late final TextEditingController _dateController;
  late final TextEditingController _taxController;
  late final TextEditingController _invoiceController;
  
  DateTime _purchaseDate = DateTime.now();
  String _selectedCategory = 'Other';
  String _paymentMethod = 'UPI';
  bool _hasWarranty = false;
  int _warrantyMonths = 12;
  bool _hasAppliedParsedData = false;

  final List<Map<String, dynamic>> _products = [];

  final List<String> _categories = ['Food', 'Electronics', 'Fashion', 'Grocery', 'Travel', 'Health', 'Other'];
  final List<String> _paymentMethods = ['UPI', 'Credit Card', 'Cash', 'Debit Card'];

  String? get _effectiveImagePath => widget.imagePath ?? (widget.imagePaths != null && widget.imagePaths!.isNotEmpty ? widget.imagePaths!.first : null);
  List<String> get _allImagePaths => widget.imagePaths != null && widget.imagePaths!.isNotEmpty ? widget.imagePaths! : (widget.imagePath != null ? [widget.imagePath!] : []);

  @override
  void initState() {
    super.initState();

    if (widget.initialPaymentMethod != null && _paymentMethods.contains(widget.initialPaymentMethod!)) {
      _paymentMethod = widget.initialPaymentMethod!;
    }

    _merchantController = TextEditingController();
    _amountController = TextEditingController();
    _dateController = TextEditingController(text: DateFormat('d MMMM yyyy').format(_purchaseDate));
    _taxController = TextEditingController(text: '0.00');
    _invoiceController = TextEditingController();

    if (widget.parsedData != null) {
      // Already parsed upstream in scan_receipt_screen.dart — apply
      // directly. This is the normal path now; no second OCR/Gemini call.
      _applyParsedData(widget.parsedData!);
    } else if (widget.ocrText != null && _effectiveImagePath != null) {
      // Defensive fallback only — shouldn't normally trigger once every
      // capture path forwards parsedData.
      _runParserSimulation();
    }
  }

  void _applyParsedData(Map<String, dynamic> data) {
    setState(() {
      _hasAppliedParsedData = true;
      _merchantController.text = data['merchant'] ?? '';

      final double total = (data['totalAmount'] as num?)?.toDouble() ?? 0.0;
      _amountController.text = total > 0 ? total.toStringAsFixed(2) : '';

      final double taxVal = (data['tax'] as num?)?.toDouble() ?? 0.0;
      _taxController.text = taxVal.toStringAsFixed(2);

      _invoiceController.text = data['invoiceNumber'] ?? '';
      _selectedCategory = data['category'] ?? 'Other';
      _paymentMethod = data['paymentMethod'] ?? _paymentMethod;

      final dateStr = data['purchaseDate'] as String?;
      if (dateStr != null) {
        _purchaseDate = DateTime.tryParse(dateStr) ?? DateTime.now();
        _dateController.text = DateFormat('d MMMM yyyy').format(_purchaseDate);
      }

      final wMonths = data['warrantyMonths'] as int?;
      if (wMonths != null && wMonths > 0) {
        _hasWarranty = true;
        _warrantyMonths = wMonths;
      }

      final itemsList = data['products'] as List<dynamic>?;
      if (itemsList != null) {
        _products.clear();
        for (final item in itemsList) {
          _products.add({
            'name': item['name'] ?? '',
            'quantity': item['quantity'] ?? 1,
            'price': (item['price'] as num?)?.toDouble() ?? 0.0,
          });
        }
      }
    });
  }

  void _runParserSimulation() {
    if (_effectiveImagePath == null) return;
    final parsed = ref.read(receiptControllerProvider.notifier).processReceiptImage(
      File(_effectiveImagePath!),
      ref.read(firebaseAvailableProvider));

    parsed.then((data) {
      if (!mounted) return;
      _applyParsedData(data);
    }).catchError((err) {
      debugPrint('Parsing error in preview initialization: $err');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not auto-fill details. Please enter them manually.'),
          backgroundColor: AppColors.warning,
          duration: Duration(seconds: 4)));
    });
  }

  @override
  void dispose() {
    _merchantController.dispose();
    _amountController.dispose();
    _dateController.dispose();
    _taxController.dispose();
    _invoiceController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _purchaseDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now());
    if (picked != null && picked != _purchaseDate) {
      setState(() {
        _purchaseDate = picked;
        _dateController.text = DateFormat('d MMMM yyyy').format(_purchaseDate);
      });
    }
  }

  void _addProduct() {
    setState(() {
      _products.add({
        'name': '',
        'quantity': 1,
        'price': 0.0,
      });
    });
  }

  void _removeProduct(int index) {
    setState(() {
      _products.removeAt(index);
    });
  }

  Future<void> _save() async {
    if (_formKey.currentState?.validate() ?? false) {
      final total = double.parse(_amountController.text.trim());
      final tax = double.parse(_taxController.text.trim());
      final subtotal = total - tax;
      final isFirebase = ref.read(firebaseAvailableProvider);

      try {
        await ref.read(receiptControllerProvider.notifier).saveReceipt(
          merchant: _merchantController.text.trim(),
          category: _selectedCategory,
          purchaseDate: _purchaseDate,
          currency: '₹',
          subtotal: subtotal,
          tax: tax,
          totalAmount: total,
          paymentMethod: _paymentMethod,
          invoiceNumber: _invoiceController.text.trim().isNotEmpty
              ? _invoiceController.text.trim()
              : 'INV-${DateTime.now().millisecondsSinceEpoch.toString().substring(5)}',
          products: _products.isNotEmpty
              ? _products
              : [
                  {'name': 'General Purchase', 'quantity': 1, 'price': subtotal}
                ],
          ocrText: widget.ocrText ?? 'Manual entry',
          warrantyMonths: _hasWarranty ? _warrantyMonths : null,
          imageFile: _effectiveImagePath != null ? File(_effectiveImagePath!) : null,
          isFirebaseAvailable: isFirebase);

        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Receipt saved successfully!'), backgroundColor: AppColors.success));
        context.go('/home');
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Failed to save receipt: $e'), backgroundColor: AppColors.error));
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(receiptControllerProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? AppColors.surfaceDark : Colors.white;
    final textColor = isDark ? Colors.white : AppColors.textPrimaryLight;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Confirm Details', style: TextStyle(fontWeight: FontWeight.bold)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => context.pop())),
      body: Stack(
        children: [
          Form(
            key: _formKey,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (_allImagePaths.isNotEmpty) ...[
                    if (_allImagePaths.length == 1)
                      Container(
                        width: double.infinity,
                        height: 180,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          image: DecorationImage(
                            image: FileImage(File(_allImagePaths.first)),
                            fit: BoxFit.cover)))
                    else
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                '${_allImagePaths.length} Pages Captured (Long Bill)',
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w700, color: AppColors.primary)),
                              const Icon(Icons.collections_bookmark_rounded, color: AppColors.primary, size: 16),
                            ]),
                          const SizedBox(height: 8),
                          SizedBox(
                            height: 180,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              itemCount: _allImagePaths.length,
                              separatorBuilder: (_, __) => const SizedBox(width: 12),
                              itemBuilder: (context, idx) {
                                return Stack(
                                  children: [
                                    Container(
                                      width: 130,
                                      height: 180,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(14),
                                        border: Border.all(color: AppColors.outlineLight),
                                        image: DecorationImage(
                                          image: FileImage(File(_allImagePaths[idx])),
                                          fit: BoxFit.cover))),
                                    Positioned(
                                      top: 8,
                                      left: 8,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                        decoration: BoxDecoration(color: Colors.black87, borderRadius: BorderRadius.circular(6)),
                                        child: Text('P${idx + 1}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)))),
                                  ]);
                              })),
                        ]),
                    const SizedBox(height: 16),
                  ],

                  if (_hasAppliedParsedData) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.primary.withValues(alpha: 0.2))),
                      child: const Row(
                        children: [
                          Icon(Icons.auto_awesome, color: AppColors.primary, size: 18),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Parsed with Gemini AI — please verify values.',
                              style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold))),
                        ])),
                    const SizedBox(height: 20),
                  ],

                  Text('Merchant Name', style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _merchantController,
                    decoration: const InputDecoration(hintText: 'e.g. Apple Store'),
                    validator: (val) => val == null || val.isEmpty ? 'Merchant name is required' : null),
                  const SizedBox(height: 20),

                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Total Amount (₹)', style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold)),
                            const SizedBox(height: 8),
                            TextFormField(
                              controller: _amountController,
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                              decoration: const InputDecoration(hintText: '0.00'),
                              validator: (val) {
                                if (val == null || val.isEmpty || double.tryParse(val) == null) {
                                  return 'Invalid amount';
                                }
                                return null;
                              }),
                          ])),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Tax Included (₹)', style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold)),
                            const SizedBox(height: 8),
                            TextFormField(
                              controller: _taxController,
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                              decoration: const InputDecoration(hintText: '0.00')),
                          ])),
                    ]),
                  const SizedBox(height: 20),

                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Purchase Date', style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold)),
                            const SizedBox(height: 8),
                            TextFormField(
                              controller: _dateController,
                              readOnly: true,
                              onTap: _selectDate,
                              decoration: const InputDecoration(
                                suffixIcon: Icon(Icons.calendar_today_outlined, size: 18))),
                          ])),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Invoice Number', style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold)),
                            const SizedBox(height: 8),
                            TextFormField(
                              controller: _invoiceController,
                              decoration: const InputDecoration(hintText: 'INV-XXXX')),
                          ])),
                    ]),
                  const SizedBox(height: 24),

                  Text('Category', style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _categories.map((cat) {
                      final isSelected = _selectedCategory == cat;
                      return GestureDetector(
                        onTap: () => setState(() => _selectedCategory = cat),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                          decoration: BoxDecoration(
                            color: isSelected ? AppColors.primary : (isDark ? AppColors.surfaceVariantDark : AppColors.surfaceVariantLight),
                            borderRadius: BorderRadius.circular(10)),
                          child: Text(
                            cat,
                            style: TextStyle(
                              color: isSelected ? Colors.white : textColor,
                              fontWeight: FontWeight.bold))));
                    }).toList()),
                  const SizedBox(height: 24),

                  Text('Payment Method', style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _paymentMethods.map((pm) {
                      final isSelected = _paymentMethod == pm;
                      return ChoiceChip(
                        label: Text(pm),
                        selected: isSelected,
                        selectedColor: AppColors.primary.withValues(alpha: 0.2),
                        onSelected: (_) => setState(() => _paymentMethod = pm));
                    }).toList()),
                  const SizedBox(height: 24),

                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: cardBg,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: isDark ? AppColors.outlineDark : AppColors.outlineLight,
                        width: 1)),
                    child: Column(
                      children: [
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Includes Warranty', style: TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: const Text('Track warranty remaining duration'),
                          value: _hasWarranty,
                          activeThumbColor: AppColors.primary,
                          onChanged: (val) => setState(() => _hasWarranty = val)),
                        if (_hasWarranty) ...[
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('Warranty Duration:', style: TextStyle(fontWeight: FontWeight.bold)),
                              DropdownButton<int>(
                                value: _warrantyMonths,
                                underline: const SizedBox(),
                                items: const [
                                  DropdownMenuItem(value: 6, child: Text('6 Months')),
                                  DropdownMenuItem(value: 12, child: Text('1 Year (12m)')),
                                  DropdownMenuItem(value: 24, child: Text('2 Years (24m)')),
                                  DropdownMenuItem(value: 36, child: Text('3 Years (36m)')),
                                ],
                                onChanged: (val) {
                                  if (val != null) setState(() => _warrantyMonths = val);
                                }),
                            ]),
                        ]
                      ])),
                  const SizedBox(height: 28),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Line Items List', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                      TextButton.icon(
                        onPressed: _addProduct,
                        icon: const Icon(Icons.add, size: 16),
                        label: const Text('Add Item')),
                    ]),
                  const SizedBox(height: 12),

                  if (_products.isEmpty)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: isDark ? AppColors.surfaceVariantDark : AppColors.surfaceVariantLight,
                        borderRadius: BorderRadius.circular(12)),
                      child: const Text('No line items. General purchase model will be created.'))
                  else
                    ..._products.asMap().entries.map((entry) {
                      final idx = entry.key;
                      final prod = entry.value;

                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        color: isDark ? AppColors.surfaceVariantDark : AppColors.surfaceVariantLight,
                        elevation: 0,
                        child: Padding(
                          padding: const EdgeInsets.all(12.0),
                          child: Row(
                            children: [
                              Expanded(
                                flex: 3,
                                child: TextFormField(
                                  initialValue: prod['name'],
                                  onChanged: (val) => prod['name'] = val,
                                  decoration: const InputDecoration(hintText: 'Item Name', contentPadding: EdgeInsets.all(8)))),
                              const SizedBox(width: 8),
                              Expanded(
                                flex: 1,
                                child: TextFormField(
                                  initialValue: prod['quantity'].toString(),
                                  keyboardType: TextInputType.number,
                                  onChanged: (val) => prod['quantity'] = int.tryParse(val) ?? 1,
                                  decoration: const InputDecoration(hintText: 'Qty', contentPadding: EdgeInsets.all(8)))),
                              const SizedBox(width: 8),
                              Expanded(
                                flex: 2,
                                child: TextFormField(
                                  initialValue: prod['price'] > 0 ? prod['price'].toString() : '',
                                  keyboardType: TextInputType.number,
                                  onChanged: (val) => prod['price'] = double.tryParse(val) ?? 0.0,
                                  decoration: const InputDecoration(hintText: 'Price (₹)', contentPadding: EdgeInsets.all(8)))),
                              IconButton(
                                icon: const Icon(Icons.delete_outline, color: AppColors.error),
                                onPressed: () => _removeProduct(idx))
                            ])));
                    }),
                  const SizedBox(height: 48),

                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14))),
                      onPressed: authState.isLoading ? null : _save,
                      child: const Text('Save Receipt', style: TextStyle(fontWeight: FontWeight.bold)))),
                  const SizedBox(height: 24),
                ]))),

          if (authState.isLoading)
            Container(
              color: Colors.black54,
              width: double.infinity,
              height: double.infinity,
              child: const Center(
                child: CircularProgressIndicator(color: AppColors.primary))),
        ]));
  }
}
