import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:test_app/core/shared/custom_widget/reusable_bottom_nav.dart';
import '../controllers/character_controller.dart';
import 'character_detail_screen.dart';

class CharacterListScreen extends StatefulWidget {
  @override
  State<CharacterListScreen> createState() => _CharacterListScreenState();
}

class _CharacterListScreenState extends State<CharacterListScreen> {
  final scrollController = ScrollController();
  bool hasError = false;

  @override
  void initState() {
    super.initState();
    final controller = Provider.of<CharacterController>(context, listen: false);
    _fetchCharacters(controller);

    scrollController.addListener(() {
      if (scrollController.position.pixels >=
              scrollController.position.maxScrollExtent - 50 &&
          !controller.isLoading &&
          !hasError) {
        _fetchCharacters(controller);
      }
    });
  }

  Future<void> _fetchCharacters(CharacterController controller) async {
    setState(() => hasError = false);
    try {
      await controller.fetchCharacters();
    } catch (_) {
      setState(() => hasError = true);
    }
  }

  @override
 @override
Widget build(BuildContext context) {
  final controller = Provider.of<CharacterController>(context);

  return Scaffold(
    // Added a Gradient AppBar
    appBar: AppBar(
      title: Text("Characters", style: TextStyle(fontSize: 22.sp, fontWeight: FontWeight.bold, color: Colors.white)),
      centerTitle: true,
      flexibleSpace: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.blueAccent, Colors.lightBlue],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
      ),
      elevation: 0,
    ),
    body: _buildBody(controller),
    // Added a modern Bottom Navigation Bar
    bottomNavigationBar: const CustomBottomNav(currentIndex: 0),
    );
  }

// Extracted your original logic into a helper to keep code clean
Widget _buildBody(CharacterController controller) {
  if (controller.isLoading && controller.characters.isEmpty) {
    return const Center(child: CircularProgressIndicator());
  }

  if (hasError && controller.characters.isEmpty) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text("Failed to load characters", style: TextStyle(fontSize: 18.sp)),
          SizedBox(height: 16.h),
          ElevatedButton(
            onPressed: () => _fetchCharacters(controller),
            child: Text("Retry", style: TextStyle(fontSize: 16.sp)),
          ),
        ],
      ),
    );
  }

  return Column(
    children: [
      Expanded(
        child: RefreshIndicator(
          onRefresh: () => controller.fetchCharacters(refresh: true),
          child: ListView.builder(
            controller: scrollController,
            padding: EdgeInsets.only(top: 10.h),
            itemCount: controller.characters.length + 1,
            itemBuilder: (_, i) {
              if (i == controller.characters.length) {
                return controller.isLoading
                    ? Padding(
                        padding: EdgeInsets.symmetric(vertical: 16.h),
                        child: const Center(child: CircularProgressIndicator()),
                      )
                    : SizedBox(height: 80.h); // Space for pagination row
              }

              final c = controller.characters[i];
              return _buildCharacterCard(c);
            },
          ),
        ),
      ),
      _buildPaginationRow(controller),
    ],
  );
}

Widget _buildCharacterCard(dynamic c) {
  return GestureDetector(
    onTap: () {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => CharacterDetailScreen(character: c)),
      );
    },
    child: Card(
      margin: EdgeInsets.symmetric(vertical: 8.h, horizontal: 16.w),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
      child: ListTile(
        contentPadding: EdgeInsets.all(12.w),
        leading: Hero(
          tag: c.id,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12.r),
            child: c.image.isNotEmpty
                ? Image.network(c.image, width: 60.w, height: 60.h, fit: BoxFit.cover)
                : Icon(Icons.person, size: 60.sp),
          ),
        ),
        title: Text(c.name, style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold)),
        subtitle: Padding(
          padding: EdgeInsets.only(top: 4.h),
          child: Row(
            children: [
              Text(c.species, style: TextStyle(fontSize: 14.sp, color: Colors.grey[600])),
              SizedBox(width: 8.w),
              _buildSmallStatusBadge(c.status),
            ],
          ),
        ),
        trailing: const Icon(Icons.chevron_right, color: Colors.grey),
      ),
    ),
  );
}

Widget _buildSmallStatusBadge(String status) {
  Color color = status == "Alive" ? Colors.green : (status == "Dead" ? Colors.red : Colors.grey);
  return Container(
    padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
    decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(6.r)),
    child: Text(status, style: TextStyle(color: color, fontSize: 10.sp, fontWeight: FontWeight.bold)),
  );
}

Widget _buildPaginationRow(CharacterController controller) {
  return Container(
    padding: EdgeInsets.symmetric(vertical: 12.h),
    decoration: BoxDecoration(
      color: Colors.white,
      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, -5))],
    ),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _buildNavButton(
          label: "Previous",
          icon: Icons.arrow_back_ios_new,
          onPressed: controller.page > 2 ? () {
            controller.page -= 2;
            controller.fetchCharacters(refresh: true);
          } : null,
        ),
        _buildNavButton(
          label: "Next",
          icon: Icons.arrow_forward_ios,
          isNext: true,
          onPressed: () => controller.fetchCharacters(),
        ),
      ],
    ),
  );
}

Widget _buildNavButton({required String label, required IconData icon, VoidCallback? onPressed, bool isNext = false}) {
  return ElevatedButton.icon(
    style: ElevatedButton.styleFrom(
      backgroundColor: onPressed == null ? Colors.grey[300] : (isNext ? Colors.blueAccent : Colors.white),
      foregroundColor: isNext ? Colors.white : Colors.blueAccent,
      elevation: 0,
      side: !isNext && onPressed != null ? const BorderSide(color: Colors.blueAccent) : BorderSide.none,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
    ),
    onPressed: onPressed,
    icon: Icon(icon, size: 16.sp),
    label: Text(label, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14.sp)),
  );
}
}