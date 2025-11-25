import 'package:flutter/material.dart';
import 'package:amiibo/models/amiibo_model.dart';
import 'package:amiibo/screens/detail_screen.dart';

class AmiiboTile extends StatelessWidget {
  final Amiibo amiibo;
  final Function()? onFavoriteTapped;
  final bool isFavorite;
  final VoidCallback? onTap;

  const AmiiboTile({
    super.key,
    required this.amiibo,
    this.onFavoriteTapped,
    this.isFavorite = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.all(8.0),
      elevation: 4.0,
      child: ListTile(
        leading: Image.network(amiibo.imageUrl),
        title: Text(amiibo.name),
        subtitle: Text(amiibo.gameSeries),
        trailing: IconButton(
          icon: Icon(
            isFavorite ? Icons.favorite : Icons.favorite_border,
            color: isFavorite ? Colors.red : null,
          ),
          onPressed: onFavoriteTapped,
        ),
        onTap: onTap ??
            () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => DetailScreen(amiibo: amiibo),
                ),
              );
            },
      ),
    );
  }
}
