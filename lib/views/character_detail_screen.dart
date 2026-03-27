import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/character_controller.dart';
import '../controllers/favorites_controller.dart';
import '../models/character.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CharacterDetailScreen extends StatelessWidget {
  final Character character;
  const CharacterDetailScreen({super.key, required this.character});

  @override
@override
  Widget build(BuildContext context) {
    final controller = Provider.of<CharacterController>(context);
    final fav = Provider.of<FavoritesController>(context);

    final updatedCharacter = controller.characters.firstWhere(
      (c) => c.id == character.id,
      orElse: () => character,
    );

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: const BackButton(color: Colors.white),
        actions: [
          IconButton(
            icon: Icon(
              fav.isFav(updatedCharacter.id) ? Icons.favorite : Icons.favorite_border,
              color: Colors.white,
            ),
            onPressed: () => fav.toggle(updatedCharacter.id),
          ),
        ],
      ),
      body: Stack(
        children: [
          // Background Image from API
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 500.h,
            child: updatedCharacter.image.isNotEmpty
                ? Image.network(updatedCharacter.image, fit: BoxFit.cover)
                : Container(color: Colors.grey),
          ),
          // Scrollable Content Card
          SingleChildScrollView(
            child: Column(
              children: [
                SizedBox(height: 420.h), 
                Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(40.r),
                      topRight: Radius.circular(40.r),
                    ),
                  ),
                  padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 30.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // API Name & Icon
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              updatedCharacter.name,
                              style: TextStyle(fontSize: 28.sp, fontWeight: FontWeight.bold),
                            ),
                          ),
                          //Icon(Icons.shield_outlined, size: 40.sp, color: Colors.grey[300]),
                          Text(
                              updatedCharacter.status,
                              style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold),
                            ),
                        ],
                      ),
                      // API Type (Path)
                      Row(
                        children: [
                          Icon(Icons.auto_awesome, size: 18.sp, color: Colors.black87),
                          SizedBox(width: 8.w),
                          Text(
                            updatedCharacter.type,
                            style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                      SizedBox(height: 12.h),
                      // Rarity & API Species/Status
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: List.generate(5, (index) => Icon(
                              Icons.diamond, 
                              color: index < 4 ? Colors.orange : Colors.grey[200], 
                              size: 18.sp
                            )),
                          ),
                          Text(
                            updatedCharacter.species,
                            style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      SizedBox(height: 25.h),
                      // Introduction Header
                      Text(
                        "Character Introduction",
                        style: TextStyle(fontSize: 15.sp, color: const Color(0xFF9E7E6B), fontWeight: FontWeight.bold),
                      ),
                      SizedBox(height: 8.h),
                      // API Description (Using Origin/Location as a fallback)
                      Text(
                        "${updatedCharacter.name} is a ${updatedCharacter.gender} ${updatedCharacter.species} from ${updatedCharacter.origin}. Currently located in ${updatedCharacter.location}.",
                        style: TextStyle(fontSize: 14.sp, color: Colors.grey[600], height: 1.5),
                      ),
                      SizedBox(height: 30.h),
                      // Main Action Button (Triggers Edit)
                      GestureDetector(
                        onTap: () => _editCharacter(context, updatedCharacter),
                        child: _buildPillButton("Edit", const Color(0xFF33302E), Colors.white),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPillButton(String label, Color bgColor, Color textColor) {
    return Container(
      height: 50.h,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(25.r),
      ),
      child: Text(
        label,
        style: TextStyle(color: textColor, fontSize: 16.sp, fontWeight: FontWeight.bold),
      ),
    );
  }

  void _editCharacter(BuildContext context, Character character) {
  final controller = Provider.of<CharacterController>(context, listen: false);

  final nameC = TextEditingController(text: character.name);
  final speciesC = TextEditingController(text: character.species);
  final statusC = TextEditingController(text: character.status);
  final typeC = TextEditingController(text: character.type);
  final genderC = TextEditingController(text: character.gender);
  final originC = TextEditingController(text: character.origin);
  final locationC = TextEditingController(text: character.location);
  final imageC = TextEditingController(text: character.image);

  showDialog(
    context: context,
    builder: (_) => AlertDialog(
      title: Text("Edit Character"),
      content: SingleChildScrollView(
        child: Column(
          children: [
            buildField("Name", nameC),
            buildField("Species", speciesC),
            buildField("Status", statusC),
            buildField("Type", typeC),
            buildField("Gender", genderC),
            buildField("Origin", originC),
            buildField("Location", locationC),
            buildField("Image URL", imageC),
          ],
        ),
      ),
      actions: [
        ElevatedButton(
          onPressed: () {
            controller.saveOverride(character.id, {
              "name": nameC.text,
              "species": speciesC.text,
              "status": statusC.text,
              "type": typeC.text,
              "gender": genderC.text,
              "origin": originC.text,
              "location": locationC.text,
              "image": imageC.text,
            });
            Navigator.pop(context);
          },
          child: Text("Save"),
        )
      ],
    ),
  );
}

  Widget buildField(String label, TextEditingController controller) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 6),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        ),
      ),
    );
  }
}