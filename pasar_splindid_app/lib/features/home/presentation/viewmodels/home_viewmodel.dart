import 'package:flutter/foundation.dart';

class HomeViewModel extends ChangeNotifier {
  int selectedPage = 0;

  void selectPage(int index) {
    selectedPage = index;
    notifyListeners();
  }
}
