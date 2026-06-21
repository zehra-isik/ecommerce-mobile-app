import 'package:flutter/material.dart';
import '../models/product.dart';
import 'payment_screen.dart';

class CartScreen extends StatefulWidget {
  final List<Product> cartItems;
  final Function(int) onRemoveAt;
  final VoidCallback onClearAll;

  const CartScreen({
    super.key,
    required this.cartItems,
    required this.onRemoveAt,
    required this.onClearAll
  });

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  double get totalPrice => widget.cartItems.fold(0, (sum, item) => sum + item.price);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Sepetim"),
        backgroundColor: Colors.orange,
        actions: [
          if (widget.cartItems.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_sweep),
              tooltip: "Sepeti Tamamen Boşalt",
              onPressed: () {
                // Tümünü silme onayı
                showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text("Sepeti Boşalt"),
                    content: const Text("Tüm ürünler sepetten çıkarılacak. Emin misiniz?"),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(context), child: const Text("Vazgeç")),
                      TextButton(
                          onPressed: () {
                            widget.onClearAll();
                            setState(() {});
                            Navigator.pop(context);
                          },
                          child: const Text("Evet, Boşalt", style: TextStyle(color: Colors.red))
                      ),
                    ],
                  ),
                );
              },
            ),
        ],
      ),
      body: widget.cartItems.isEmpty
          ? const Center(child: Text("Sepetiniz bomboş."))
          : Column(
        children: [
          Expanded(
            child: ListView.builder(
              itemCount: widget.cartItems.length,
              itemBuilder: (context, index) {
                final product = widget.cartItems[index];
                return ListTile(
                  leading: Image.network(product.image, width: 50, fit: BoxFit.cover),
                  title: Text(product.name),
                  subtitle: Text("${product.price}₺"),
                  trailing: IconButton(
                    icon: const Icon(Icons.remove_circle_outline, color: Colors.red),
                    tooltip: "Bu ürünü sepetten çıkar",
                    onPressed: () {
                      // TEKLİ SİLME ONAYI
                      showDialog(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: const Text("Ürünü silmek istediğinize emin misiniz?"),
                          content: Text("${product.name} Sepetten çıkarılsın mı?"),
                          actions: [
                            TextButton(onPressed: () => Navigator.pop(context), child: const Text("Hayır")),
                            TextButton(
                                onPressed: () {
                                  widget.onRemoveAt(index); // Sadece bu sıradaki ürünü sil
                                  setState(() {});
                                  Navigator.pop(context);
                                },
                                child: const Text("Evet, Sil", style: TextStyle(color: Colors.red))
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
          // Alt Toplam Bölümü
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(color: Colors.white, boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10)]),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text("Toplam:", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    Text("${totalPrice.toStringAsFixed(2)}₺", style: const TextStyle(fontSize: 20, color: Colors.orange, fontWeight: FontWeight.bold)),
                  ],
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => PaymentScreen(
                            totalAmount: totalPrice,
                            cartItems: widget.cartItems, // ÜRÜNLERİ BURADA GEÇİRİYORUZ
                          ),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                    child: const Text("ÖDEMEYE GEÇ", style: TextStyle(color: Colors.white, fontSize: 18)),
                  ),
                )
              ],
            ),
          ),
        ],
      ),
    );
  }
}