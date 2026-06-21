import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/product.dart';

class ApiService {
  static const String baseUrl = "http://10.0.2.2:3000";

  Future<List<Product>> fetchProducts() async {
    try {
      print("🚀 ADRES DENENİYOR: $baseUrl/products");
      final response = await http.get(Uri.parse("$baseUrl/products"))
          .timeout(const Duration(seconds: 10));

      print("📡 CEVAP GELDİ! DURUM: ${response.statusCode}");

      if (response.statusCode == 200) {
        List jsonResponse = json.decode(response.body);
        print("📦 ÜRÜNLER ALINDI: ${jsonResponse.length} adet");
        return jsonResponse.map((data) => Product.fromJson(data)).toList();
      } else {
        print("❌ SUNUCU HATASI: ${response.statusCode}");
        throw Exception('Hata');
      }
    } catch (e) {
      print("🛑 GERÇEK HATA BURADA: $e");
      throw Exception('Hata');
    }
  }
  Future<bool> postOrder(Map<String, dynamic> orderData) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/orders"),
        headers: {"Content-Type": "application/json"},
        body: json.encode(orderData),
      );
      return response.statusCode == 201; // 201 başarılı kayıt demektir
    } catch (e) {
      print("Sipariş hatası: $e");
      return false;
    }
  }
}