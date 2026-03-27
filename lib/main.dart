import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:provider/provider.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:test_app/app_route/app_router.dart'; 
import 'controllers/character_controller.dart';
import 'controllers/favorites_controller.dart';
import 'core/api_service.dart';
import 'package:hive_flutter/hive_flutter.dart'; 

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: ".env");
  await Hive.initFlutter();
  await Hive.openBox('characters');
  await Hive.openBox('overrides');
  await Hive.openBox('favorites');

  final api = ApiService();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => CharacterController(api)),
        ChangeNotifierProvider(create: (_) => FavoritesController()),
      ],
      child: MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(390, 844), 
      minTextAdapt: true,
      builder: (context, child) {
        return MaterialApp.router(
          title: 'Rick & Morty',
          routerConfig: router,
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            primarySwatch: Colors.blue,
            textTheme: Typography.blackMountainView.apply(
              fontSizeFactor: 1.0,
            ),
          ),
        );
      },
    );
  }
}