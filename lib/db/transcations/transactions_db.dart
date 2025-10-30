import 'package:flutter/widgets.dart';
import 'package:flutter_money_manager/models/transcations/transactions_model.dart';
import 'package:hive_flutter/hive_flutter.dart';

const TRANSACTION_DB_NAME = 'transaction_database';

abstract class TransactionDbFunctions {
  Future<void> insertTransaction(TransactionModel value);
  Future<List<TransactionModel>> getTransactions();
  Future<void> deleteTransaction(String transactionID);
  Future<void> updateTransaction(TransactionModel value);
}

class TransactionDb with ChangeNotifier implements TransactionDbFunctions {
  // Private constructor
  TransactionDb._internal();

  // The single instance of the class
  static TransactionDb instance = TransactionDb._internal();
  factory TransactionDb() {
    return instance;
  }
  ValueNotifier<List<TransactionModel>> transactionListListner = ValueNotifier(
    [],
  );

  @override
  Future<void> insertTransaction(TransactionModel value) async {
    final _transactionDB = await Hive.openBox<TransactionModel>(
      TRANSACTION_DB_NAME,
    );
    await _transactionDB.put(value.id, value);
  }

  @override
  Future<List<TransactionModel>> getTransactions() async {
    final _transactionDB = await Hive.openBox<TransactionModel>(
      TRANSACTION_DB_NAME,
    );
    return await _transactionDB.values.toList();
  }

  @override
  Future<void> updateTransaction(TransactionModel value) async {
    if (value.id == null) {
      return;
    }
    final _transactionDB = await Hive.openBox<TransactionModel>(
      TRANSACTION_DB_NAME,
    );
    await _transactionDB.put(value.id, value);
  }

  Future<void> refershUI() async {
    final _list = await getTransactions();
    _list.sort((t1, t2) {
      return t1.date.compareTo(t2.date);
    });
    transactionListListner.value.clear();
    transactionListListner.value.addAll(_list);
    transactionListListner.notifyListeners();
  }

  @override
  Future<void> deleteTransaction(String transactionID) async {
    final _transactionDB = await Hive.openBox<TransactionModel>(
      TRANSACTION_DB_NAME,
    );
    await _transactionDB.delete(transactionID);
  }
}
