import 'package:flutter/foundation.dart';
import 'package:campusmart/models/product.dart';

final favorites = ValueNotifier<Set<String>>({});

bool isFavorite(Product p) => favorites.value.contains(p.id.toString());

void toggleFavorite(Product p) {
  final id = p.id.toString();
  final set = Set<String>.from(favorites.value);

  if (set.contains(id)) {
    set.remove(id);
  } else {
    set.add(id);
  }
  favorites.value = set;
}
