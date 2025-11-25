import 'package:flutter/material.dart';
import 'package:amiibo/widget/amiibo_tile_widget.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:amiibo/screens/amiibo_favorite_screen.dart';
import 'package:amiibo/models/amiibo_model.dart';
import 'package:amiibo/network/amiibo_service.dart';
import 'package:amiibo/screens/detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<List<Amiibo>> amiiboFuture;
  Set<Amiibo> favorites = {};
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    amiiboFuture = AmiiboService().getAmiiboList();
    _loadFavorites();
  }

  _loadFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    final favoriteHeads = prefs.getStringList('favorites') ?? [];
    setState(() {
      favorites = favoriteHeads
          .map((head) =>
              Amiibo(head: head, name: '', gameSeries: '', imageUrl: ''))
          .toSet();
    });
  }

  _toggleFavorite(Amiibo amiibo) async {
    final prefs = await SharedPreferences.getInstance();
    final favoriteHeads = prefs.getStringList('favorites') ?? [];

    if (favorites.contains(amiibo)) {
      favoriteHeads.remove(amiibo.head);
      setState(() {
        favorites.remove(amiibo);
      });
    } else {
      favoriteHeads.add(amiibo.head);
      setState(() {
        favorites.add(amiibo);
      });
    }

    prefs.setStringList('favorites', favoriteHeads);
  }

  void _onItemTapped(int index) {
    if (index == 0) {
      _loadFavorites();
    }
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nintendo Amiibo')),
      body: _selectedIndex == 0
          ? FutureBuilder<List<Amiibo>>(
              future: amiiboFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                } else if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(child: Text('No data available'));
                } else {
                  final amiiboListData = snapshot.data!;
                  return ListView.builder(
                    itemCount: amiiboListData.length,
                    itemBuilder: (context, index) {
                      final amiiboItem = amiiboListData[index];
                      return AmiiboTile(
                        amiibo: amiiboItem,
                        isFavorite: favorites.contains(amiiboItem),
                        onFavoriteTapped: () => _toggleFavorite(amiiboItem),
                        onTap: () async {
                          final changed = await Navigator.push<bool?>(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  DetailScreen(amiibo: amiiboItem),
                            ),
                          );
                          if (changed == true) {
                            _loadFavorites();
                          }
                        },
                      );
                    },
                  );
                }
              },
            )
          : FavoriteScreen(),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.favorite),
            label: 'Favorites',
          ),
        ],
      ),
    );
  }
}
