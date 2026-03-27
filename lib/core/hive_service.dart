
import 'package:hive_flutter/hive_flutter.dart';

class HiveService {
  static Future init() async {
    await Hive.initFlutter();
    await Hive.openBox('characters');
    await Hive.openBox('overrides');
    await Hive.openBox('favorites');
  }
}
