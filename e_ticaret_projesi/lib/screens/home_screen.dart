import 'package:flutter/material.dart';
import '../models/product.dart';
import '../services/api_service.dart';
import 'product_detail_screen.dart';
import 'favorites_screen.dart';
import 'cart_screen.dart';

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ApiService apiService = ApiService();

  // Favori ve Sepet listelerimiz
  final List<int> favoriteIds = [];
  final List<Product> cartItems = [];

  // Favori işlemleri
  void toggleFavorite(int productId) {
    setState(() {
      if (favoriteIds.contains(productId)) {
        favoriteIds.remove(productId);
      } else {
        favoriteIds.add(productId);
      }
    });
  }

  // Sepete ekleme işlemi
  void addToCart(Product product) {
    setState(() {
      cartItems.add(product);
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("${product.name} sepete eklendi!"),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 1),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("TeknoX"),
        centerTitle: true,
        backgroundColor: Colors.orange,
        actions: [
          GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => FavoritesScreen(
                    favoriteIds: favoriteIds,
                    onRemove: (id) => setState(() => favoriteIds.remove(id)),
                    onClearAll: () => setState(() => favoriteIds.clear()),
                  ),
                ),
              );
            },
            child: Badge(
              label: Text(favoriteIds.length.toString()),
              isLabelVisible: favoriteIds.isNotEmpty,
              child: const Icon(Icons.favorite, color: Colors.white, size: 28),
            ),
          ),
          const SizedBox(width: 15),

          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => CartScreen(
                      cartItems: cartItems,
                      // SADECE SEÇİLEN SIRADAKİ ÜRÜNÜ SİLER
                      onRemoveAt: (index) {
                        setState(() {
                          cartItems.removeAt(index);
                        });
                      },
                      onClearAll: () {
                        setState(() {
                          cartItems.clear();
                        });
                      },
                    ),
                  ),
                );
              },
              child: Badge(
                label: Text(cartItems.length.toString()),
                isLabelVisible: cartItems.isNotEmpty,
                child: const Icon(Icons.shopping_cart, color: Colors.white, size: 28),
              ),
            ),
          ),
        ],
      ),
      body: FutureBuilder<List<Product>>(
        future: apiService.fetchProducts(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return const Center(
              child: Text("Hata: Sunucu kapalı olabilir!\nTerminalde json-server'ı başlatın."),
            );
          } else {
            return GridView.builder(
              padding: const EdgeInsets.all(10),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.55,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
              ),
              itemCount: snapshot.data!.length,
              itemBuilder: (context, index) {
                final product = snapshot.data![index];
                final isFavorite = favoriteIds.contains(product.id);

                return Card(
                  elevation: 5,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  child: Column(
                    children: [
                      // Ürün detayına gitmek için görsele tıklanabilir
                      Expanded(
                        child: InkWell(
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => ProductDetailScreen(product: product)),
                          ),
                          child: ClipRRect(
                            borderRadius: const BorderRadius.vertical(top: Radius.circular(10)),
                            child: Image.network(product.image, fit: BoxFit.cover, width: double.infinity),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Column(
                          children: [
                            Text(product.name, style: const TextStyle(fontWeight: FontWeight.bold), maxLines: 1),
                            const SizedBox(height: 4),
                            Text("${product.price}₺", style: const TextStyle(color: Colors.orange, fontSize: 16, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 10),

                            // Favoriye Ekle Butonu
                            SizedBox(
                              width: double.infinity,
                              child: OutlinedButton.icon(
                                onPressed: () => toggleFavorite(product.id),
                                icon: Icon(
                                  isFavorite ? Icons.favorite : Icons.favorite_border,
                                  color: isFavorite ? Colors.red : Colors.grey,
                                  size: 18,
                                ),
                                label: Text(isFavorite ? "Favorilerde" : "Favoriye Ekle", style: const TextStyle(fontSize: 11)),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: isFavorite ? Colors.red : Colors.grey,
                                  side: BorderSide(color: isFavorite ? Colors.red : Colors.grey),
                                ),
                              ),
                            ),
                            const SizedBox(height: 4),

                            // Sepete Ekle Butonu (Gerçekten ekleme yapar)
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: () => addToCart(product),
                                style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
                                child: const Text("Sepete Ekle", style: TextStyle(color: Colors.white, fontSize: 11)),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          }
        },
      ),
    );
  }
}