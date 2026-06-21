import 'package:flutter/material.dart';
import '../models/product.dart';
import '../services/api_service.dart';
import 'package:flutter/services.dart';

class PaymentScreen extends StatelessWidget {
  final double totalAmount;
  final List<Product> cartItems; // Sipariş içeriği için eklendi

  const PaymentScreen({
    super.key,
    required this.totalAmount,
    required this.cartItems
  });

  // Siparişi Backend'e Kaydetme Fonksiyonu
  void _completeOrder(BuildContext context) async {
    final ApiService apiService = ApiService();

    // Sipariş verisi hazırlanıyor
    final Map<String, dynamic> orderData = {
      "orderDate": DateTime.now().toIso8601String(),
      "totalAmount": totalAmount,
      "items": cartItems.map((p) => {"id": p.id, "name": p.name, "price": p.price}).toList(),
      "status": "Hazırlanıyor"
    };

    // Yükleniyor göstergesi
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );

    bool success = await apiService.postOrder(orderData);

    // Yükleniyor göstergesini kapat
    Navigator.pop(context);

    if (success) {
      cartItems.clear();
      _showSuccessDialog(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Siparişiniz oluşturulurken bir hata oluştu. Lütfen tekrar deneyiniz.")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Ödeme Bilgileri"),
        backgroundColor: Colors.green,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Toplam Tutar Kartı
            Card(
              color: Colors.green[50],
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text("Ödenecek Tutar:", style: TextStyle(fontSize: 18)),
                    Text("${totalAmount.toStringAsFixed(2)}₺",
                        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.green)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 30),
            const Text("Kart Bilgileri", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 15),

            // Kart Üzerindeki İsim
            TextField(
              keyboardType: TextInputType.text,
              inputFormatters: [
                FilteringTextInputFormatter.allow(
                    RegExp(r"[a-zA-ZçÇğĞıİöÖşŞüÜ\s]")
                ),
              ],
              decoration: const InputDecoration(
                labelText: "Kart Üzerindeki İsim",
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.person),
              ),
            ),

            const SizedBox(height: 15),

            // Kart Numarası - Sınırlandırmalar eklendi
            const TextField(
              maxLength: 16,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: "Kart Numarası",
                hintText: "0000 0000 0000 0000",
                counterText: "", // Sayacı gizler
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.credit_card),
              ),
            ),
            const SizedBox(height: 15),

            const Row(
              children: [
                // Son Kullanma Tarihi - Sınırlandırma eklendi
                Expanded(
                  child: TextField(
                    maxLength: 5,
                    decoration: const InputDecoration(
                      labelText: "SKT (AA/YY)",
                      counterText: "",
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 15),
                // CVV - Sınırlandırmalar eklendi
                Expanded(
                  child: TextField(
                    maxLength: 3,
                    obscureText: true,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: "CVV",
                      counterText: "",
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 40),

            // Ödemeyi Tamamla Butonu
            SizedBox(
              width: double.infinity,
              height: 60,
              child: ElevatedButton(
                onPressed: () => _completeOrder(context), // Backend'e kaydı tetikler
                style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                child: const Text("ÖDEMEYİ TAMAMLA", style: TextStyle(color: Colors.white, fontSize: 18)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showSuccessDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.check_circle, color: Colors.green, size: 60),
        title: const Text("Ödeme Başarılı!"),
        content: const Text("Siparişiniz alınmıştır. Bizi tercih ettiğiniz için teşekkürler!"),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.of(context).popUntil((route) => route.isFirst),
            child: const Text("Ana Sayfaya Dön"),
          ),
        ],
      ),
    );
  }
}