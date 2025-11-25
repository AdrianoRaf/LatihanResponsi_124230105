import 'package:flutter/material.dart';
import 'package:amiibo/network/amiibo_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:amiibo/models/amiibo_model.dart';
import 'package:amiibo/screens/detail_screen.dart';

class FavoriteScreen extends StatefulWidget {
  const FavoriteScreen({super.key});

  @override
  _FavoriteScreenState createState() => _FavoriteScreenState();
}

class _FavoriteScreenState extends State<FavoriteScreen> {
  Set<Amiibo> favorites = {};

  @override
  void initState() {
    super.initState();
    _loadFavorites();
  }

  _loadFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    final favoriteHeads = prefs.getStringList('favorites') ?? [];

    List<Amiibo> favoriteAmiibos = [];
    for (String head in favoriteHeads) {
      try {
        final amiibo = await AmiiboService().getAmiiboByHead(head);

        favoriteAmiibos.add(amiibo);
      } catch (e) {
        continue;
      }
    }

    setState(() {
      favorites = favoriteAmiibos.toSet();
    });
  }

  _removeFavorite(Amiibo amiibo) async {
    final prefs = await SharedPreferences.getInstance();
    final favoriteHeads = prefs.getStringList('favorites') ?? [];

    favoriteHeads.remove(amiibo.head);
    prefs.setStringList('favorites', favoriteHeads);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${amiibo.name} has been removed from favorites!'),
        duration: const Duration(seconds: 2),
      ),
    );

    setState(() {
      favorites.remove(amiibo);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Favorite Amiibos'),
      ),
      body: favorites.isEmpty
          ? const Center(child: Text('No favorites yet.'))
          : ListView.builder(
              itemCount: favorites.length,
              itemBuilder: (context, index) {
                final amiibo = favorites.toList()[index];

                return Dismissible(
                  key: Key(amiibo.head),
                  direction: DismissDirection.horizontal,
                  onDismissed: (direction) {
                    _removeFavorite(amiibo);
                  },
                  background: Container(
                    color: Colors.red,
                    alignment: Alignment.centerLeft,
                    child: const Padding(
                      padding: EdgeInsets.only(left: 16.0),
                      child: Icon(Icons.delete, color: Colors.white),
                    ),
                  ),
                  secondaryBackground: Container(
                    color: Colors.red,
                    alignment: Alignment.centerRight,
                    child: const Padding(
                      padding: EdgeInsets.only(right: 16.0),
                      child: Icon(Icons.delete, color: Colors.white),
                    ),
                  ),
                  child: ListTile(
                    leading: Image.network(amiibo.imageUrl),
                    title: Text(amiibo.name),
                    subtitle: Text(amiibo.gameSeries),
                    onTap: () async {
                      final changed = await Navigator.push<bool?>(
                        context,
                        MaterialPageRoute(
                          builder: (context) => DetailScreen(amiibo: amiibo),
                        ),
                      );
                      if (changed == true) {
                        _loadFavorites();
                      }
                    },
                  ),
                );
              },
            ),
    );
  }
}
