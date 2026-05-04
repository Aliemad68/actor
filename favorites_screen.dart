import 'package:flutter/material.dart';
import 'package:garduation_h/details/details.dart';
import 'package:hive_flutter/hive_flutter.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    var favoritesBox = Hive.box('favorites');

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Favorites',
          style: TextStyle(
              fontWeight: FontWeight.w800, fontSize: 20, color: Colors.white),
        ),
        backgroundColor: Colors.blueAccent,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back,
            color: Colors.white,
          ),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      body: ValueListenableBuilder(
        valueListenable: favoritesBox.listenable(),
        builder: (context, Box box, _) {
          var favoriteKeys = box.keys.where((key) => key != 'user_session').toList();

          if (favoriteKeys.isEmpty) {
            return const Center(
              child: Text(
                'No favorites yet!',
                style: TextStyle(fontSize: 18, color: Colors.grey),
              ),
            );
          }

          var favorites = favoriteKeys.map((key) => box.get(key)).toList();

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: favorites.length,
            separatorBuilder: (context, index) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              var person = Map<String, dynamic>.from(favorites[index]);
              return FavoriteItem(person: person);
            },
          );
        },
      ),
    );
  }
}

class FavoriteItem extends StatelessWidget {
  final Map<String, dynamic> person;

  const FavoriteItem({super.key, required this.person});

  @override
  Widget build(BuildContext context) {
    // Safely extract and format strings from the dynamic map to avoid any runtime type errors.
    final String profilePath = person['profilePath']?.toString() ?? '';
    final String name = person['name']?.toString() ?? 'Unknown';
    // ID could be int or String, safe to just use toString() for Hive and DetailsScreen if applicable,
    // though DetailsScreen might expect an int. Assuming DetailsScreen handles it properly or it expects dynamic.
    // It's safer to not modify how id is passed to DetailsScreen unless necessary, but we must fix the Image.network.
    
    final bool hasValidImage = profilePath.trim().isNotEmpty && profilePath.trim().toLowerCase() != 'null';

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => DetailsScreen(
              id: person['id'],
            ),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          border: Border.all(color: const Color(0xffE0EBFF)),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: hasValidImage
                  ? Image.network(
                      profilePath,
                      width: 80,
                      height: 80,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Container(
                        width: 80,
                        height: 80,
                        color: Colors.grey[200],
                        child: const Icon(Icons.person),
                      ),
                    )
                  : Container(
                      width: 80,
                      height: 80,
                      color: Colors.grey[200],
                      child: const Icon(Icons.person),
                    ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                name,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 18,
                  color: Colors.black,
                ),
              ),
            ),
            IconButton(
              onPressed: () {
                Hive.box('favorites').delete(person['id'].toString());
              },
              icon: const Icon(Icons.favorite, color: Colors.red),
            ),
          ],
        ),
      ),
    );
  }
}
