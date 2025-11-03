import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_money_manager/db/category/category_db.dart';
import 'package:flutter_money_manager/db/transcations/transactions_db.dart';
import 'package:flutter_money_manager/models/category/category_model.dart';
import 'package:flutter_money_manager/models/transcations/transactions_model.dart';
import 'package:flutter_money_manager/screens/transactions/screen_add_transaction.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:intl/intl.dart';

class ScreenTransactions extends StatelessWidget {
  static const routeName = 'add-transaction';
  const ScreenTransactions({super.key});

  @override
  Widget build(BuildContext context) {
    TransactionDb.instance.refershUI();
    CategoryDb.instance.refershUI();
    return ValueListenableBuilder(
      valueListenable: TransactionDb.instance.transactionListListner,
      builder: (context, newList, _) {
        final totalIncome = newList
            .where((transaction) => transaction.type == CategoryType.income)
            .fold<double>(0, (sum, transaction) => sum + transaction.amount);
        final totalExpense = newList
            .where((transaction) => transaction.type == CategoryType.expense)
            .fold<double>(0, (sum, transaction) => sum + transaction.amount);

        return Padding(
          padding: const EdgeInsets.all(10.0),
          child: Column(
            children: [
              _buildSummarySection(
                income: totalIncome,
                expense: totalExpense,
              ),
              const SizedBox(height: 20),
              Expanded(
                child: newList.isEmpty
                    ? _buildEmptyState(context)
                    : ListView.separated(
                        itemBuilder: (BuildContext context, int index) {
                          final _transaction = newList[index];
                          return Slidable(
                            key: ValueKey(_transaction.id),
                            startActionPane: ActionPane(
                              motion: const ScrollMotion(),
                              dismissible: DismissiblePane(onDismissed: () {}),
                              children: [
                                SlidableAction(
                                  onPressed: (context) {
                                    HapticFeedback.mediumImpact();
                                    TransactionDb.instance
                                        .deleteTransaction(_transaction.id!);
                                    TransactionDb.instance.refershUI();
                                  },
                                  backgroundColor: const Color(0xFFFE4A49),
                                  foregroundColor: Colors.white,
                                  icon: Icons.delete,
                                  label: 'Delete',
                                ),
                              ],
                            ),
                            child: _TransactionTile(
                              transaction: _transaction,
                              onTap: () =>
                                  _openEditTransaction(context, _transaction),
                            ),
                          );
                        },
                        separatorBuilder: (BuildContext context, int index) =>
                            const SizedBox(height: 10),
                        itemCount: newList.length,
                      ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _openEditTransaction(
    BuildContext context,
    TransactionModel transaction,
  ) {
    HapticFeedback.selectionClick();
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (ctx) => ScreenAddTransaction(transaction: transaction),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            decoration: BoxDecoration(
              color: Colors.indigo.withOpacity(0.08),
              shape: BoxShape.circle,
            ),
            padding: const EdgeInsets.all(24),
            child: const Icon(
              Icons.account_balance_wallet_outlined,
              size: 48,
              color: Colors.indigo,
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'No transactions yet',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Track your income and expenses to see insights here.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.black54),
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: () {
              HapticFeedback.lightImpact();
              Navigator.of(context).pushNamed(ScreenAddTransaction.routeName);
            },
            icon: const Icon(Icons.add),
            label: const Text('Add your first transaction'),
          ),
        ],
      ),
    );
  }

  String parseDate(DateTime date) {
    final day = DateFormat.d().format(date);
    final month = DateFormat.MMM().format(date);
    return '${day}\n${month}';
  }

  Widget _buildSummarySection({
    required double income,
    required double expense,
  }) {
    final balance = income - expense;
    final balanceColor =
        balance >= 0 ? Colors.lightGreenAccent : const Color(0xFFFFC9C6);
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF4C4CFF),
            Color(0xFF6E8BFF),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.indigo.withOpacity(0.18),
            blurRadius: 20,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: const [
              Icon(Icons.account_balance_wallet_outlined,
                  color: Colors.white, size: 20),
              SizedBox(width: 8),
              Text(
                'Account Summary',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: _AnimatedSummaryValue(
                  label: 'Credits',
                  value: income,
                  color: Colors.white,
                  icon: Icons.trending_up,
                  prefixSymbol: '+',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _AnimatedSummaryValue(
                  label: 'Expense',
                  value: expense,
                  color: Colors.white.withOpacity(0.9),
                  icon: Icons.trending_down,
                  prefixSymbol: '-',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _AnimatedSummaryValue(
                  label: 'Balance',
                  value: balance,
                  color: balanceColor,
                  icon: Icons.account_balance_wallet_outlined,
                  prefixSymbol: balance >= 0 ? '+' : '-',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

}

class _TransactionTile extends StatelessWidget {
  const _TransactionTile({
    required this.transaction,
    required this.onTap,
  });

  final TransactionModel transaction;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isExpense = transaction.type == CategoryType.expense;
    final amountColor = isExpense ? const Color(0xFFFE4A49) : Colors.green;
    final formatter = NumberFormat.currency(symbol: '₹', decimalDigits: 2);

    return InkWell(
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      borderRadius: BorderRadius.circular(20),
      child: Ink(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 18),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: isExpense
                        ? [
                            const Color(0xFFFFD5D2),
                            const Color(0xFFFE4A49).withOpacity(0.8),
                          ]
                        : [
                            const Color(0xFFC9F7CD),
                            Colors.green.withOpacity(0.7),
                          ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                alignment: Alignment.center,
                child: Text(
                  DateFormat('dd\nMMM').format(transaction.date).toUpperCase(),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            transaction.purpose,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          formatter.format(transaction.amount),
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: amountColor,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Chip(
                          backgroundColor: (isExpense
                                  ? const Color(0xFFFFEAEA)
                                  : const Color(0xFFE4F8E6))
                              .withOpacity(0.9),
                          labelPadding:
                              const EdgeInsets.symmetric(horizontal: 6),
                          visualDensity: VisualDensity.compact,
                          label: Text(
                            isExpense ? 'Expense' : 'Income',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: amountColor,
                            ),
                          ),
                          avatar: Icon(
                            isExpense ? Icons.arrow_downward : Icons.arrow_upward,
                            size: 16,
                            color: amountColor,
                          ),
                        ),
                        Text(
                          transaction.category.name,
                          style: const TextStyle(
                            fontSize: 13,
                            color: Colors.black54,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      DateFormat('EEEE, dd MMMM yyyy')
                          .format(transaction.date),
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.black38,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              const Icon(
                Icons.edit_outlined,
                color: Colors.black38,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AnimatedSummaryValue extends StatelessWidget {
  const _AnimatedSummaryValue({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
    this.prefixSymbol,
  });

  final String label;
  final double value;
  final Color color;
  final IconData icon;
  final String? prefixSymbol;

  @override
  Widget build(BuildContext context) {
    final formatter = NumberFormat.currency(symbol: '₹', decimalDigits: 2);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 18, color: color),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: color.withOpacity(0.9),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 0, end: value),
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeOutCubic,
          builder: (_, animatedValue, __) {
            final displayValue = formatter.format(animatedValue.abs());
            return Text(
              '${prefixSymbol ?? ''}$displayValue',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            );
          },
        ),
      ],
    );
  }
}
