import 'package:flutter/material.dart';
import 'package:flutter_money_manager/db/category/category_db.dart';
import 'package:flutter_money_manager/screens/category/add_category_popup.dart';
import 'package:flutter_money_manager/screens/category/screen_category.dart';
import 'package:flutter_money_manager/screens/home/widgets/bottom_navigation.dart';
import 'package:flutter_money_manager/screens/transactions/screen_add_transaction.dart';
import 'package:flutter_money_manager/screens/transactions/screen_transactions.dart';

/* Implementation logic
List the pages income and expense 
Selected based on the index being selected at the the bottom navidation part
if 0 ->transaction page
 else 1 ->Category page
 Add button 2 functions: transaction add and category add
*/

class ScreenHome extends StatelessWidget {
  const ScreenHome({super.key});
  static ValueNotifier<int> selectedIndexNotifier = ValueNotifier(0);
  final _pages = const [ScreenTransactions(), ScreenCategory()];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('MONEY MANAGER'),
        centerTitle: true,
        backgroundColor: Colors.deepPurple,
        titleTextStyle: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: 20,
        ),
      ),

      bottomNavigationBar: const BottomNavigator(),

      body: SafeArea(
        child: ValueListenableBuilder(
          valueListenable: selectedIndexNotifier,
          builder: (BuildContext context, int updatedValue, _) {
            return _pages[updatedValue];
          },
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          if (selectedIndexNotifier.value == 0) {
            print('Click transaction');
            Navigator.of(context).pushNamed(ScreenAddTransaction.routeName);
             //CategoryDb.instance.resetCategoryDB();
          } else {
            print('Click category');
            showCategoryAddPopup(context);
          }
        },
        child: Icon(Icons.add),
      ),
    );
  }
}
