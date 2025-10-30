import 'package:flutter/material.dart';
import 'package:flutter_money_manager/db/category/category_db.dart';
import 'package:flutter_money_manager/models/category/category_model.dart';
import 'package:flutter_money_manager/screens/category/widgets/category_list_view.dart';

class ExpenseList extends StatelessWidget {
  const ExpenseList({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
    valueListenable: CategoryDb.instance.expenseCategoryListListner,
     builder: (BuildContext context, List<CategoryModel> newCategoryList, _){
      return CategoryListView(
        categories: newCategoryList,
        type: CategoryType.expense,
      );
    });
  }
}
