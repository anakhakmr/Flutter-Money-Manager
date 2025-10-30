import 'package:flutter/material.dart';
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

    return SafeArea(
      child: Scaffold(
        appBar: AppBar(
          title: Text(_isEditing ? 'Edit Transaction' : 'Transaction'),
        ),
        body: Padding(
          padding: const EdgeInsets.all(10.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              //purpose
              TextFormField(
                controller: _purposeEditingController,
                keyboardType: TextInputType.text,
                decoration: const InputDecoration(hintText: 'Purpose'),
              ),

              //amount
              TextFormField(
                controller: _amountEditingController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(hintText: 'Amount'),
              ),

              //Radio button
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Row(
                  children: [
                    RadioMenuButton(
                      value: CategoryType.income,
                      groupValue: _selectedCategoryType,
                      onChanged: (newValue) {
                        setState(() {
                          _selectedCategoryType = CategoryType.income;
                          _categoryID = null;
                          _selectedCategoryModal = null;
                        });
                      },
                      child: Text('Income'),
                    ),
                    RadioMenuButton(
                      value: CategoryType.expense,
                      groupValue: _selectedCategoryType,
                      onChanged: (newValue) {
                        setState(() {
                          _selectedCategoryType = CategoryType.expense;
                          _categoryID = null;
                          _selectedCategoryModal = null;
                        });
                      },
                      child: Text('Expense'),
                    ),
                  ],
                ),
              ),
              //dropdown
              DropdownButtonFormField<String>(
                value: dropdownValue,
                decoration: const InputDecoration(labelText: 'Select an option'),
                items:
                    currentCategories
                        .map((e) {
                          return DropdownMenuItem(
                            value: e.id,
                            child: Text(e.name),
                            onTap: () {
                              _selectedCategoryModal = e;
                            },
                          );
                        })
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
              ),

              //Date
              TextField(
                controller: _dateEditingController,
                decoration: InputDecoration(
                  suffixIcon:
                      const Icon(Icons.calendar_today), //icon of text field
                  hintText: _selectedDate != null
                      ? _formatDate(_selectedDate!)
                      : 'Enter Date', //label text of field
                ),
                readOnly:
                    true, //set it true, so that user will not able to edit text
                onTap: () async {
                  DateTime? pickedDate = await showDatePicker(
                    context: context,
                    initialDate: DateTime.now(),
                    firstDate: DateTime(2000),
                    lastDate: DateTime(2101),
                  );
                  if (pickedDate == null) {
                    return;
                  } else {
                    setState(() {
                      _selectedDate = pickedDate;
                      _dateEditingController.text = _formatDate(pickedDate);
                    });
                  }
                },
              ),

              Padding(
                padding: const EdgeInsets.all(8.0),
                child: ElevatedButton(
                  onPressed: () {
                    _submitTransaction();
                  },
                  child: Text(_isEditing ? 'Update' : 'Submit'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _submitTransaction() {
    final String _purposeText = _purposeEditingController.text;
    final String _amountText = _amountEditingController.text;
    if (_purposeText.isEmpty || _amountText.isEmpty) {
      return;
    }
    final _parsedAmount = double.tryParse(_amountText);
    if (_parsedAmount == null ||
        _selectedDate == null ||
        _selectedCategoryType == null ||
        _selectedCategoryModal == null) {
      return;
    }

    final TransactionModel _transactionObj = TransactionModel(
      id: widget.transaction?.id,
      purpose: _purposeText,
      amount: _parsedAmount,
      date: _selectedDate!,
      type: _selectedCategoryType!,
      category: _selectedCategoryModal!,
    );

    if (_isEditing) {
      TransactionDb.instance.updateTransaction(_transactionObj);
    } else {
      TransactionDb.instance.insertTransaction(_transactionObj);
    }
    Navigator.of(context).pop();
    TransactionDb.instance.refershUI();
  }

  String _formatDate(DateTime date) {
    return DateFormat('dd/MM/yyyy').format(date);
  }
}
