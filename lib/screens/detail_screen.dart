import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:amiibo/models/amiibo_model.dart';

class DetailScreen extends StatefulWidget {
  final Amiibo amiibo;

  const DetailScreen({super.key, required this.amiibo});

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  bool isFavorite = false;
  bool _changed = false;

  @override
  void initState() {
    super.initState();
    _loadFavoriteState();
  }

  _loadFavoriteState() async {
    final prefs = await SharedPreferences.getInstance();
    final favoriteHeads = prefs.getStringList('favorites') ?? [];
    setState(() {
      isFavorite = favoriteHeads.contains(widget.amiibo.head);
    });
  }

  _toggleFavorite() async {
    final prefs = await SharedPreferences.getInstance();
    final favoriteHeads = prefs.getStringList('favorites') ?? [];

    setState(() {
      if (isFavorite) {
        favoriteHeads.remove(widget.amiibo.head);
        isFavorite = false;
        _changed = true;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text('${widget.amiibo.name} removed from favorites')),
        );
      } else {
        favoriteHeads.add(widget.amiibo.head);
        isFavorite = true;
        _changed = true;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${widget.amiibo.name} added to favorites')),
        );
      }
    });

    await prefs.setStringList('favorites', favoriteHeads);
  }

  @override
  Widget build(BuildContext context) {
    final amiibo = widget.amiibo;
    return WillPopScope(
      onWillPop: () async {
        Navigator.of(context).pop(_changed);
        return true;
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(amiibo.name),
          actions: [
            IconButton(
              icon: Icon(isFavorite ? Icons.favorite : Icons.favorite_border,
                  color: isFavorite ? Colors.red : null),
              onPressed: _toggleFavorite,
            ),
          ],
        ),
        body: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Image.network(amiibo.imageUrl),
              const SizedBox(height: 20),
              Text(
                amiibo.name,
                style:
                    const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              Text(
                'Game Series: ${amiibo.gameSeries}',
                style: TextStyle(fontSize: 18, color: Colors.grey[700]),
              ),
              const SizedBox(height: 10),
              Text(
                'Head: ${amiibo.head}',
                style: TextStyle(fontSize: 18, color: Colors.grey[700]),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
