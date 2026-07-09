import 'dart:io';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'package:get_slip_mobile_application/core/constants/app_colors.dart';
import 'package:get_slip_mobile_application/core/constants/app_strings.dart';
import 'package:get_slip_mobile_application/core/theme/app_theme.dart';
import 'package:get_slip_mobile_application/models/models.dart';
import 'package:get_slip_mobile_application/providers/app_provider.dart';
import 'package:get_slip_mobile_application/widgets/primary_button.dart';

class ReviewReceiptScreen extends StatefulWidget {
  const ReviewReceiptScreen({
    super.key,
    required this.imagePath,
    required this.parsed,
  });

  final String imagePath;
  final ParsedReceipt parsed;

  @override
  State<ReviewReceiptScreen> createState() => _ReviewReceiptScreenState();
}

class _ReviewReceiptScreenState extends State<ReviewReceiptScreen> {
  late TextEditingController _storeController;
  late TextEditingController _subtotalController;
  late TextEditingController _taxController;
  late TextEditingController _totalController;
  late DateTime _selectedDate;
  late List<ReceiptItem> _items;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _storeController = TextEditingController(text: widget.parsed.storeName);
    _subtotalController =
        TextEditingController(text: widget.parsed.subtotal.toStringAsFixed(2));
    _taxController =
        TextEditingController(text: widget.parsed.tax.toStringAsFixed(2));
    _totalController =
        TextEditingController(text: widget.parsed.total.toStringAsFixed(2));
    _selectedDate = widget.parsed.date ?? DateTime.now();
    _items = List.from(widget.parsed.items);
    if (_items.isEmpty) {
      _items.add(ReceiptItem(name: 'Item 1', quantity: 1, price: 0));
    }
  }

  @override
  void dispose() {
    _storeController.dispose();
    _subtotalController.dispose();
    _taxController.dispose();
    _totalController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _submit() async {
    final app = context.read<AppProvider>();
    setState(() => _submitting = true);

    try {
      final savedImagePath = await app.persistReceiptImage(widget.imagePath);
      final receipt = await app.submitReceipt(
        storeName: _storeController.text.trim().isEmpty
            ? 'Unknown Store'
            : _storeController.text.trim(),
        date: _selectedDate,
        subtotal: double.tryParse(_subtotalController.text) ?? 0,
        tax: double.tryParse(_taxController.text) ?? 0,
        total: double.tryParse(_totalController.text) ?? 0,
        items: _items.where((i) => i.name.isNotEmpty).toList(),
        imagePath: savedImagePath,
      );

      if (!mounted) return;
      context.go('/success', extra: receipt);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Review Receipt'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (File(widget.imagePath).existsSync())
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.file(
                  File(widget.imagePath),
                  height: 160,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: AppTheme.cardDecoration,
              child: Column(
                children: [
                  _Field(label: 'Store', controller: _storeController),
                  const SizedBox(height: 12),
                  InkWell(
                    onTap: _pickDate,
                    child: InputDecorator(
                      decoration: const InputDecoration(
                        labelText: 'Date',
                        border: OutlineInputBorder(),
                      ),
                      child: Text(
                        '${_selectedDate.month}/${_selectedDate.day}/${_selectedDate.year}',
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _Field(
                          label: 'Subtotal',
                          controller: _subtotalController,
                          keyboardType: TextInputType.number,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _Field(
                          label: 'Tax',
                          controller: _taxController,
                          keyboardType: TextInputType.number,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _Field(
                    label: 'Total',
                    controller: _totalController,
                    keyboardType: TextInputType.number,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Items',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            ..._items.asMap().entries.map((entry) {
              final index = entry.key;
              final item = entry.value;
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(12),
                decoration: AppTheme.cardDecoration,
                child: Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: TextFormField(
                        initialValue: item.name,
                        decoration: const InputDecoration(
                          labelText: 'Item',
                          isDense: true,
                        ),
                        onChanged: (value) {
                          _items[index] = item.copyWith(name: value);
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    SizedBox(
                      width: 50,
                      child: TextFormField(
                        initialValue: '${item.quantity}',
                        decoration: const InputDecoration(
                          labelText: 'Qty',
                          isDense: true,
                        ),
                        keyboardType: TextInputType.number,
                        onChanged: (value) {
                          _items[index] = item.copyWith(
                            quantity: int.tryParse(value) ?? 1,
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    SizedBox(
                      width: 70,
                      child: TextFormField(
                        initialValue: item.price.toStringAsFixed(2),
                        decoration: const InputDecoration(
                          labelText: 'Price',
                          isDense: true,
                        ),
                        keyboardType: TextInputType.number,
                        onChanged: (value) {
                          _items[index] = item.copyWith(
                            price: double.tryParse(value) ?? 0,
                          );
                        },
                      ),
                    ),
                  ],
                ),
              );
            }),
            TextButton.icon(
              onPressed: () {
                setState(() {
                  _items.add(
                    ReceiptItem(
                      name: 'New Item',
                      quantity: 1,
                      price: 0,
                    ),
                  );
                });
              },
              icon: const Icon(Icons.add),
              label: const Text('Add Item'),
            ),
            const SizedBox(height: 24),
            PrimaryButton(
              label: AppStrings.submitReceipt,
              isLoading: _submitting,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }
}

class _Field extends StatelessWidget {
  const _Field({
    required this.label,
    required this.controller,
    this.keyboardType,
  });

  final String label;
  final TextEditingController controller;
  final TextInputType? keyboardType;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
    );
  }
}
