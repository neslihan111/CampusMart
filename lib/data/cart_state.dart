import 'package:flutter/foundation.dart';
import '../models/cart_item.dart';
import '../models/product.dart';

final cart = ValueNotifier<List<CartItem>>([]);

void addToCart(Product product) {
  final items = List<CartItem>.from(cart.value);
  final index = items.indexWhere((e) => e.product.id == product.id);

  if (index >= 0) {
    items[index].quantity += 1;
  } else {
    items.add(CartItem(product: product));
  }
  cart.value = items;
}

void removeFromCart(Product product) {
  final items = List<CartItem>.from(cart.value);
  final index = items.indexWhere((e) => e.product.id == product.id);

  if (index >= 0) {
    items[index].quantity -= 1;
    if (items[index].quantity <= 0) items.removeAt(index);
  }
  cart.value = items;
}

int cartCount() => cart.value.fold(0, (s, i) => s + i.quantity);

double cartTotal() =>
    cart.value.fold(0, (s, i) => s + i.product.price * i.quantity);
void removeItem(Product product) {
  final items = List<CartItem>.from(cart.value);
  items.removeWhere((e) => e.product.id == product.id);
  cart.value = items;
}

void clearCart() {
  cart.value = [];
}
