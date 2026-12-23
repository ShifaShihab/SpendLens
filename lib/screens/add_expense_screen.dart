import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:share_plus/share_plus.dart';
import '../models/expense.dart';
import '../models/split_model.dart';
import '../providers/expense_provider.dart';
import '../services/contact_service.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';

class AddExpenseScreen extends ConsumerStatefulWidget {
  const AddExpenseScreen({super.key});

  @override
  ConsumerState<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends ConsumerState<AddExpenseScreen> {
  final _formKey = GlobalKey<FormState>();
  final _merchantController = TextEditingController();
  final _amountController = TextEditingController();
  String _selectedCategory = 'Food';
  bool _isScanning = false;

  // Splitting state
  bool isSplitting = false;
  List<FriendContact> _selectedFriends = [];
  List<LineItem> _lineItems = [];
  double _scannedTax = 0.0;
  Map<String, double> calculatedShares = {};

  final List<String> _categories = [
    'Food',
    'Travel',
    'Transport',
    'Bills',
    'Shopping',
    'Entertainment',
    'Other'
  ];
  final String _baseUrl = 'https://spendlens-api-07p5.onrender.com';

  void _recalculateShares() {
    final total = double.tryParse(_amountController.text.trim()) ?? 0.0;
    if (!isSplitting || _selectedFriends.isEmpty || total <= 0) {
      calculatedShares = {};
      return;
    }

    final equalShare =
    SplitCalculator.calculateEqualShare(total, _selectedFriends.length + 1);
    final Map<String, double> shares = {'Me': equalShare};
    for (final friend in _selectedFriends) {
      shares[friend.name] = equalShare;
    }
    calculatedShares = shares;
  }

  Future<void> _addFriendFromContacts() async {
    final friend = await pickFriendFromContacts();
    if (friend == null) return;

    final alreadyAdded = _selectedFriends.any((f) => f.name == friend.name);
    if (!alreadyAdded) {
      setState(() {
        _selectedFriends.add(friend);
        _recalculateShares();
      });
    }
  }

  Future<void> _scanReceipt() async {
    try {
      final picker = ImagePicker();
      ImageSource source = ImageSource.gallery;

      if (!kIsWeb) {
        final chosen = await showModalBottomSheet<ImageSource>(
          context: context,
          builder: (ctx) => SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading: const Icon(Icons.camera_alt),
                  title: const Text('Take Photo with Camera'),
                  onTap: () => Navigator.pop(ctx, ImageSource.camera),
                ),
                ListTile(
                  leading: const Icon(Icons.photo_library),
                  title: const Text('Choose from Gallery'),
                  onTap: () => Navigator.pop(ctx, ImageSource.gallery),
                ),
              ],
            ),
          ),
        );
        if (chosen == null) return;
        source = chosen;
      }

      final XFile? image = await picker.pickImage(
        source: source,
        imageQuality: 85,
      );
      if (image == null) return;

      setState(() => _isScanning = true);

      final bytes = await image.readAsBytes();
      final mimeSubType =
      image.name.toLowerCase().endsWith('.png') ? 'png' : 'jpeg';

      final formData = FormData.fromMap({
        'file': MultipartFile.fromBytes(
          bytes,
          filename: image.name,
          contentType: DioMediaType('image', mimeSubType),
        ),
      });

      final dio = Dio(BaseOptions(
        connectTimeout: const Duration(seconds: 45),
        receiveTimeout: const Duration(seconds: 45),
      ));
      final response = await dio.post('$_baseUrl/scan-receipt', data: formData);
      final data = response.data;

      setState(() {
        _merchantController.text = data['merchant'] ?? '';
        // Supports both new ('total') and old ('total_amount') backend schemas
        final totalVal = data['total'] ?? data['total_amount'] ?? '';
        _amountController.text = totalVal.toString();
        _scannedTax = (data['tax'] as num?)?.toDouble() ?? 0.0;

        if (data['line_items'] is List) {
          _lineItems = (data['line_items'] as List)
              .map((item) => LineItem(
            name: item['name']?.toString() ?? '',
            price: (item['price'] as num?)?.toDouble() ?? 0.0,
          ))
              .toList();
        }

        final scannedCat = data['category'] as String?;
        if (scannedCat != null && _categories.contains(scannedCat)) {
          _selectedCategory = scannedCat;
        }
        _recalculateShares();
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Receipt scanned! Review and save.')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Scan failed: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isScanning = false);
    }
  }

  void _saveExpense() {
    if (!_formKey.currentState!.validate()) return;

    final fullAmount = double.parse(_amountController.text.trim());
    // If splitting, log only "Me" share to personal expenses
    final personalAmount = (isSplitting && calculatedShares.containsKey('Me'))
        ? calculatedShares['Me']!
        : fullAmount;

    final newExpense = Expense(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      merchant: _merchantController.text.trim(),
      amount: personalAmount,
      category: _selectedCategory,
      date: DateTime.now(),
    );

    ref.read(expenseProvider.notifier).addExpense(newExpense);

    if (isSplitting && calculatedShares.isNotEmpty) {
      final splitsBox = Hive.box('splits_box');
      calculatedShares.forEach((person, amount) {
        if (person != 'Me') {
          splitsBox.add({
            'merchant': _merchantController.text.trim(),
            'friend': person,
            'amount': amount,
            'date': DateTime.now().toIso8601String(),
            'settled': false,
          });
        }
      });
    }

    Navigator.pop(context);
  }


  @override
  void dispose() {
    _merchantController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Expense')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              OutlinedButton.icon(
                onPressed: _isScanning ? null : _scanReceipt,
                icon: _isScanning
                    ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
                    : const Icon(Icons.document_scanner_outlined),
                label: Text(
                  _isScanning
                      ? 'Scanning Receipt with AI...'
                      : 'Scan Receipt Image',
                ),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _merchantController,
                decoration: const InputDecoration(
                  labelText: 'Merchant / Description',
                  border: OutlineInputBorder(),
                ),
                validator: (val) => val == null || val.trim().isEmpty
                    ? 'Enter a merchant name'
                    : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _amountController,
                keyboardType:
                const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Amount (₹)',
                  border: OutlineInputBorder(),
                ),
                onChanged: (_) => setState(_recalculateShares),
                validator: (val) {
                  if (val == null || double.tryParse(val) == null) {
                    return 'Enter a valid number';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _selectedCategory,
                decoration: const InputDecoration(
                  labelText: 'Category',
                  border: OutlineInputBorder(),
                ),
                items: _categories
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (val) => setState(() => _selectedCategory = val!),
              ),
              const SizedBox(height: 16),

              // Split Expense Toggle
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Split Expense'),
                subtitle: const Text('Divide equally & track friends\' shares'),
                value: isSplitting,
                onChanged: (val) {
                  setState(() {
                    isSplitting = val;
                    _recalculateShares();
                  });
                },
              ),

              if (isSplitting) ...[
                OutlinedButton.icon(
                  onPressed: _addFriendFromContacts,
                  icon: const Icon(Icons.person_add_alt_1),
                  label: const Text('Pick Friend from Contacts'),
                ),
                const SizedBox(height: 10),
                if (_selectedFriends.isNotEmpty)
                  Wrap(
                    spacing: 8,
                    children: _selectedFriends
                        .map((friend) => Chip(
                      label: Text(friend.name),
                      onDeleted: () {
                        setState(() {
                          _selectedFriends.remove(friend);
                          _recalculateShares();
                        });
                      },
                    ))
                        .toList(),
                  ),
                if (calculatedShares.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade700),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: calculatedShares.entries
                          .map((e) => Padding(
                        padding:
                        const EdgeInsets.symmetric(vertical: 2),
                        child: Row(
                          mainAxisAlignment:
                          MainAxisAlignment.spaceBetween,
                          children: [
                            Text(e.key == 'Me' ? 'My Share' : e.key),
                            Text('₹${e.value.toStringAsFixed(2)}'),
                          ],
                        ),
                      ))
                          .toList(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    icon: const Icon(Icons.share),
                    label: const Text('Share Split Summary'),
                    onPressed: () {
                      Share.share(
                        SplitCalculator.buildWhatsAppSummary(
                          merchant: _merchantController.text.trim().isEmpty
                              ? 'Expense'
                              : _merchantController.text.trim(),
                          shares: calculatedShares,
                        ),
                      );
                    },
                  ),
                ],
              ],

              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: _saveExpense,
                icon: const Icon(Icons.check),
                label: const Text('Save Expense'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
