import 'package:flutter/material.dart';
import '../models/product.dart';
import '../services/api_service.dart';
import 'product_detail_screen.dart';

class FavoritesScreen extends StatefulWidget {
  final List<int> favoriteIds;
  final Function(int) onRemove;
  final VoidCallback onClearAll;

  const FavoritesScreen({
    super.key,
    required this.favoriteIds,
    required this.onRemove,
    required this.onClearAll
  });

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  final ApiService apiService = ApiService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Favorilerim"),
        backgroundColor: Colors.orange,
        actions: [
          if (widget.favoriteIds.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_sweep, size: 30),
              tooltip: "Tüm favori listesini temizle",
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text("Favori listenizi temizlemek istediğinize emin misiniz?"),
                    content: const Text("Tüm favori listeniz boşaltılacak."),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(context), child: const Text("Hayır")),
                      TextButton(
                          onPressed: () {
                            widget.onClearAll();
                            setState(() {});
                            Navigator.pop(context);
                          },
                          child: const Text("Evet", style: TextStyle(color: Colors.red))
                      ),
                    ],
                  ),
                );
              },
            ),
        ],
      ),
      body: FutureBuilder<List<Product>>(
        future: apiService.fetchProducts(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return const Center(child: Text("Hata oluştu!"));
          } else {
            final favorites = snapshot.data!
                .where((product) => widget.favoriteIds.contains(product.id))
                .toList();

            if (favorites.isEmpty) {
              return const Center(
                child: Text("Favori listeniz boş.",
                    style: TextStyle(fontSize: 18, color: Colors.grey)),
              );
            }

            return ListView.builder(
              itemCount: favorites.length,
              itemBuilder: (context, index) {
                final product = favorites[index];
                return ListTile(
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(5),
                    child: Image.network(product.image, width: 50, height: 50, fit: BoxFit.cover),
                  ),
                  title: Text(product.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text("${product.price}₺", style: const TextStyle(color: Colors.orange)),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline, color: Colors.red),
                    tooltip: "Bu ürünü favorilerden kaldır",
                    onPressed: () {
                      // TEKLİ SİLME İÇİN ONAY KUTUSU BURADA BAŞLIYOR
                      showDialog(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: const Text("Favorilerden Kaldır"),
                          content: Text("${product.name} favorilerden kaldırılsın mı?"),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context), // Hayır denirse kapat
                              child: const Text("Hayır"),
                            ),
                            TextButton(
                              onPressed: () {
                                widget.onRemove(product.id); // Evet denirse sil
                                setState(() {});
                                Navigator.pop(context); // Diyaloğu kapat
                              },
                              child: const Text("Evet", style: TextStyle(color: Colors.red)),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => ProductDetailScreen(product: product)),
                    );
                  },
                );
              },
            );
          }
        },
      ),
    );
  }
}