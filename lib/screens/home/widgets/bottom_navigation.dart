import 'package:flutter/material.dart';
import 'package:flutter_money_manager/screens/home/screen_home.dart';

class BottomNavigator extends StatelessWidget {
  const BottomNavigator({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: ScreenHome.selectedIndexNotifier,
      builder: (BuildContext context, int value, _) {
        return BottomNavigationBar(
          currentIndex: ScreenHome.selectedIndexNotifier.value ,
          selectedItemColor: Colors.indigo,
          unselectedItemColor: Colors.grey,
          onTap: (newValue) => {
            ScreenHome.selectedIndexNotifier.value = newValue,
          },
          items: [
            BottomNavigationBarItem(
              icon: Icon(Icons.add),
              label: 'Transactions',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.category),
              label: 'Category',
            ),
          ],
        );
      },
    );
  }
}
