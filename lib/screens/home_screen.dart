import 'package:flutter/material.dart';

import '../data/products_repository.dart';
import '../data/cart_state.dart';

import '../models/product.dart';

import '../widgets/product_card.dart';
import 'cart_screen.dart';
import 'detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String query = '';

  String selectedCategory = 'Hepsi';
  final List<String> categories = const [
    'Hepsi',
    'İçecek',
    'Yemek',
    'Kırtasiye',
    'Teknoloji',
  ];

  final ProductsRepository _repo = const ProductsRepository();
  late final Future<List<Product>> _productsFuture;

  @override
  void initState() {
    super.initState();
    _productsFuture = _repo.loadProducts();
  }

  @override
  Widget build(BuildContext context) {
    final q = query.trim().toLowerCase();

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              // ✅ Discover header + cart icon (tek yerde)
              Row(
                children: [
                  Text(
                    'CampusMart',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const Spacer(),
                  ValueListenableBuilder(
                    valueListenable: cart,
                    builder: (context, _, __) {
                      final count = cartCount();
                      return Stack(
                        alignment: Alignment.center,
                        children: [
                          IconButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const CartScreen(),
                                ),
                              );
                            },
                            icon: const Icon(Icons.shopping_cart_outlined),
                          ),
                          if (count > 0)
                            Positioned(
                              right: 6,
                              top: 6,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.redAccent,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  '$count',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                ],
              ),
              const SizedBox(height: 14),

              //Banner
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.asset(
                  'assets/images/banner.png',
                  height: 110,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(height: 14),

              // ✅ Search
              TextField(
                onChanged: (v) => setState(() => query = v),
                decoration: InputDecoration(
                  hintText: 'Ürün ara (kahve, defter...)',
                  prefixIcon: const Icon(Icons.search),
                  filled: true,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // ✅ Category chips
              SizedBox(
                height: 44,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: categories.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 10),
                  itemBuilder: (context, i) {
                    final c = categories[i];
                    final isSelected = c == selectedCategory;

                    return ChoiceChip(
                      label: Text(c),
                      selected: isSelected,
                      onSelected: (_) => setState(() => selectedCategory = c),
                    );
                  },
                ),
              ),

              const SizedBox(height: 12),

              // ✅ Products
              Expanded(
                child: FutureBuilder<List<Product>>(
                  future: _productsFuture,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (snapshot.hasError) {
                      return Center(
                        child: Text('Yükleme hatası: ${snapshot.error}'),
                      );
                    }

                    final products = snapshot.data ?? [];
                    final filtered = products.where((p) {
                      final matchesQuery =
                          q.isEmpty ||
                          p.title.toLowerCase().contains(q) ||
                          p.category.toLowerCase().contains(q);

                      final matchesCategory =
                          selectedCategory == 'Hepsi' ||
                          p.category == selectedCategory;

                      return matchesQuery && matchesCategory;
                    }).toList();

                    if (filtered.isEmpty) {
                      return Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.search_off_outlined, size: 52),
                              const SizedBox(height: 10),
                              const Text(
                                'Sonuç bulunamadı',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Aramayı değiştir veya farklı bir kategori seç.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.onSurfaceVariant,
                                ),
                              ),
                              const SizedBox(height: 12),
                              OutlinedButton(
                                onPressed: () => setState(() {
                                  query = '';
                                  selectedCategory = 'Hepsi';
                                }),
                                child: const Text('Filtreleri sıfırla'),
                              ),
                            ],
                          ),
                        ),
                      );
                    }

                    return GridView.builder(
                      itemCount: filtered.length,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            mainAxisSpacing: 12,
                            crossAxisSpacing: 12,
                            childAspectRatio: 0.78, // daha premium
                          ),
                      itemBuilder: (_, i) {
                        final product = filtered[i];
                        return ProductCard(
                          product: product,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => DetailScreen(product: product),
                              ),
                            );
                          },
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
