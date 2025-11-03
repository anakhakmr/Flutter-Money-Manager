import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_money_manager/db/category/category_db.dart';
import 'package:flutter_money_manager/db/transcations/transactions_db.dart';
import 'package:flutter_money_manager/models/category/category_model.dart';
import 'package:flutter_money_manager/models/transcations/transactions_model.dart';
import 'package:intl/intl.dart';

class ScreenAddTransaction extends StatefulWidget {
  const ScreenAddTransaction({super.key, this.transaction});

  static String get routeName => 'add-transaction';

  final TransactionModel? transaction;

  @override
  State<ScreenAddTransaction> createState() => _ScreenAddTransactionState();
}

class _ScreenAddTransactionState extends State<ScreenAddTransaction> {
  final _formKey = GlobalKey<FormState>();
  CategoryType? _selectedCategoryType = CategoryType.expense;
  DateTime? _selectedDate;
  final _purposeEditingController = TextEditingController();
  final _amountEditingController = TextEditingController();
  final _dateEditingController = TextEditingController();
  CategoryModel? _selectedCategoryModal;

  String? _categoryID;

  bool get _isEditing => widget.transaction != null;

  @override
  void initState() {
    super.initState();
    CategoryDb.instance.refershUI().then((_) {
      if (mounted) {
        setState(() {});
      }
    });
    _prefillForEditing();
  }

  void _prefillForEditing() {
    final existing = widget.transaction;
    if (existing == null) {
      return;
    }
    _selectedCategoryType = existing.type;
    _selectedDate = existing.date;
    _purposeEditingController.text = existing.purpose;
    _amountEditingController.text = existing.amount.toString();
    _selectedCategoryModal = existing.category;
    _categoryID = existing.category.id;
    _dateEditingController.text = _formatDate(existing.date);
  }

  @override
  void dispose() {
    _purposeEditingController.dispose();
    _amountEditingController.dispose();
    _dateEditingController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentCategories =
        (_selectedCategoryType == CategoryType.expense
                ? CategoryDb.instance.expenseCategoryListListner
                : CategoryDb.instance.incomeCategoryListListner)
            .value;
    final dropdownValue = currentCategories
            .any((element) => element.id == _categoryID)
        ? _categoryID
        : null;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F5FA),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.indigo,
        centerTitle: true,
        title: Text(
          _isEditing ? 'Edit Transaction' : 'Add Transaction',
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _isEditing
                    ? 'Update the details of your transaction'
                    : 'Fill the details below to record a new transaction',
                style: const TextStyle(
                  fontSize: 13,
                  color: Colors.black54,
                ),
              ),
              const SizedBox(height: 18),
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(28),
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFF4C4CFF),
                      Color(0xFF6E8BFF),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.indigo.withOpacity(0.18),
                      blurRadius: 22,
                      offset: const Offset(0, 12),
                    ),
                  ],
                ),
                child: Container(
                  margin: const EdgeInsets.all(1.2),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(27),
                    color: Colors.white,
                  ),
                  padding: const EdgeInsets.fromLTRB(22, 24, 22, 26),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Transaction details',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: Colors.indigo,
                          ),
                        ),
                        const SizedBox(height: 18),
                        TextFormField(
                          controller: _purposeEditingController,
                          textCapitalization: TextCapitalization.sentences,
                          decoration: InputDecoration(
                            labelText: 'Purpose',
                            hintText: 'e.g. Grocery shopping or Salary',
                            prefixIcon: const Icon(Icons.edit_outlined),
                            filled: true,
                            fillColor: const Color(0xFFF6F7FF),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(18),
                              borderSide: BorderSide.none,
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              vertical: 18,
                              horizontal: 18,
                            ),
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Please enter a purpose';
                            }
                            if (value.trim().length < 3) {
                              return 'Purpose must be at least 3 characters';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _amountEditingController,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(
                              RegExp(r'^\d*\.?\d{0,2}'),
                            ),
                          ],
                          decoration: InputDecoration(
                            labelText: 'Amount',
                            prefixIcon: const Icon(Icons.currency_rupee),
                            hintText: 'Enter the amount',
                            filled: true,
                            fillColor: const Color(0xFFF6F7FF),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(18),
                              borderSide: BorderSide.none,
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              vertical: 18,
                              horizontal: 18,
                            ),
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Please enter an amount';
                            }
                            final parsed = double.tryParse(value);
                            if (parsed == null || parsed <= 0) {
                              return 'Enter a valid amount';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 22),
                        const Text(
                          'Transaction type',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: Colors.black54,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: _TransactionTypeChip(
                                label: 'Income',
                                icon: Icons.arrow_upward_rounded,
                                color: Colors.green,
                                isSelected:
                                    _selectedCategoryType ==
                                    CategoryType.income,
                                onTap: () {
                                  setState(() {
                                    _selectedCategoryType =
                                        CategoryType.income;
                                    _categoryID = null;
                                    _selectedCategoryModal = null;
                                  });
                                },
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _TransactionTypeChip(
                                label: 'Expense',
                                icon: Icons.arrow_downward_rounded,
                                color: const Color(0xFFFE4A49),
                                isSelected:
                                    _selectedCategoryType ==
                                    CategoryType.expense,
                                onTap: () {
                                  setState(() {
                                    _selectedCategoryType =
                                        CategoryType.expense;
                                    _categoryID = null;
                                    _selectedCategoryModal = null;
                                  });
                                },
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 22),
                        DropdownButtonFormField<String>(
                          value: dropdownValue,
                          decoration: InputDecoration(
                            labelText: 'Category',
                            hintText: 'Select category',
                            prefixIcon: const Icon(Icons.category_outlined),
                            filled: true,
                            fillColor: const Color(0xFFF6F7FF),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(18),
                              borderSide: BorderSide.none,
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              vertical: 4,
                              horizontal: 18,
                            ),
                          ),
                          style: const TextStyle(
                            color: Colors.black87,
                            fontWeight: FontWeight.w500,
                          ),
                          items: currentCategories
                              .map(
                                (e) => DropdownMenuItem<String>(
                                  value: e.id,
                                  child: Text(e.name),
                                  onTap: () {
                                    _selectedCategoryModal = e;
                                  },
                                ),
                              )
                              .toList(),
                          onChanged: (value) {
                            if (value == null) {
                              setState(() {
                                _categoryID = null;
                                _selectedCategoryModal = null;
                              });
                              return;
                            }
                            CategoryModel? selectedCategory;
                            for (final category in currentCategories) {
                              if (category.id == value) {
                                selectedCategory = category;
                                break;
                              }
                            }
                            setState(() {
                              _categoryID = value;
                              _selectedCategoryModal = selectedCategory;
                            });
                          },
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please select a category';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        GestureDetector(
                          onTap: () => _pickDate(context),
                          child: AbsorbPointer(
                            child: TextFormField(
                              controller: _dateEditingController,
                              decoration: InputDecoration(
                                labelText: 'Date',
                                hintText: 'Tap to choose a date',
                                prefixIcon:
                                    const Icon(Icons.calendar_today_outlined),
                                filled: true,
                                fillColor: const Color(0xFFF6F7FF),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(18),
                                  borderSide: BorderSide.none,
                                ),
                                contentPadding:
                                    const EdgeInsets.symmetric(
                                  vertical: 18,
                                  horizontal: 18,
                                ),
                              ),
                              validator: (value) {
                                if (_selectedDate == null) {
                                  return 'Please select a date';
                                }
                                return null;
                              },
                            ),
                          ),
                        ),
                        const SizedBox(height: 28),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () => Navigator.of(context).pop(),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: Colors.indigo,
                                  side: const BorderSide(
                                    color: Color(0xFF4C4CFF),
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 16,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(18),
                                  ),
                                ),
                                child: const Text('Cancel'),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: FilledButton.icon(
                                onPressed: _submitTransaction,
                                style: FilledButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 16,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(18),
                                  ),
                                  backgroundColor: const Color(0xFF4C4CFF),
                                ),
                                icon: const Icon(Icons.check_circle_outline),
                                label: Text(_isEditing ? 'Update' : 'Save'),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _submitTransaction() {
    if (_formKey.currentState?.validate() != true) {
      return;
    }
    final String purposeText = _purposeEditingController.text.trim();
    final String amountText = _amountEditingController.text.trim();
    final parsedAmount = double.tryParse(amountText);
    if (parsedAmount == null ||
        parsedAmount <= 0 ||
        _selectedDate == null ||
        _selectedCategoryType == null ||
        _selectedCategoryModal == null) {
      return;
    }

    final TransactionModel transactionObj = TransactionModel(
      id: widget.transaction?.id,
      purpose: purposeText,
      amount: parsedAmount,
      date: _selectedDate!,
      type: _selectedCategoryType!,
      category: _selectedCategoryModal!,
    );

    if (_isEditing) {
      TransactionDb.instance.updateTransaction(transactionObj);
    } else {
      TransactionDb.instance.insertTransaction(transactionObj);
    }
    Navigator.of(context).pop();
    TransactionDb.instance.refershUI();
  }

  String _formatDate(DateTime date) {
    return DateFormat('dd/MM/yyyy').format(date);
  }

  Future<void> _pickDate(BuildContext context) async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );
    if (pickedDate == null) {
      return;
    }
    setState(() {
      _selectedDate = pickedDate;
      _dateEditingController.text = _formatDate(pickedDate);
    });
  }
}

class _TransactionTypeChip extends StatelessWidget {
  const _TransactionTypeChip({
    required this.label,
    required this.icon,
    required this.color,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final Color color;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        color: isSelected ? color.withOpacity(0.12) : Colors.white,
        border: Border.all(
          color: color.withOpacity(isSelected ? 0.6 : 0.2),
          width: 1.2,
        ),
        boxShadow: isSelected
            ? [
                BoxShadow(
                  color: color.withOpacity(0.22),
                  blurRadius: 18,
                  offset: const Offset(0, 10),
                ),
              ]
            : [],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  color: color,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: color,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
