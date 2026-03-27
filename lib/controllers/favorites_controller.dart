
import 'package:flutter/material.dart';
import 'package:hive/hive.dart';

class FavoritesController extends ChangeNotifier {
  final box = Hive.box('favorites');

  List<int> get ids => box.values.cast<int>().toList();

  void toggle(int id) {
    if (ids.contains(id)) {
      box.delete(id);
    } else {
      box.put(id, id);
    }
    notifyListeners();
  }

  bool isFav(int id) => ids.contains(id);
}