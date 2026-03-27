import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:test_app/core/shared/custom_widget/reusable_bottom_nav.dart';
import '../controllers/character_controller.dart';
import '../controllers/favorites_controller.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final fav = Provider.of<FavoritesController>(context);
    final charCtrl = Provider.of<CharacterController>(context);
    final favChars = charCtrl.characters.where((c) => fav.ids.contains(c.id)).toList();

    return Scaffold(
      appBar: AppBar(title: Text("My Favorites")),
      body: favChars.isEmpty
          ? Center(child: Text("No Favorites", style: TextStyle(fontSize: 18.sp)))
          : ListView.builder(
              itemCount: favChars.length,
              itemBuilder: (_, i) {
                final c = favChars[i];
                return ListTile(
                  leading: ClipRRect(borderRadius: BorderRadius.circular(8.r), child: Image.network(c.image, width: 50.w, fit: BoxFit.cover)),
                  title: Text(c.name),
                  subtitle: Text(c.species),
                  trailing: IconButton(icon: Icon(Icons.delete_outline), onPressed: () => fav.toggle(c.id)),
                );
              },
            ),
          bottomNavigationBar: const CustomBottomNav(currentIndex: 1),
        );
      }
    }