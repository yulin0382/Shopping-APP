import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'product.dart';

class ApiService {
  static String get baseUrl {
    if (Platform.isAndroid) {
      return 'http://10.0.2.2:3000/api';
    } else {
      return 'http://localhost:3000/api';
    }
  }

  // 取得商品清單
  static Future<List<Product>> fetchProducts({String query = ''}) async {
    final uri = Uri.parse('$baseUrl/products?search=$query');

    try {
//模擬商品資料
      List<Product> mockProducts = [
        Product(
          id: 'p1',
          title: 'BT21 攜帶式手風扇',
          description: '風速功能三段，USB充電。',
          price: 650,
          imageUrl: 'assets/images/handy fan1.jpg',
          images: [
            'assets/images/handy fan1.jpg',
            'assets/images/handy fan3.jpg',
            'assets/images/handy fan2.jpg',
          ],
          options: ['KOYA', 'RJ', 'SHOOKY', 'MANG', 'CHIMMY', 'TATA', 'COOKY'],
        ),
        Product(
          id: 'p2',
          title: 'BT21 BABY FLUFFY系列吊飾',
          description: '全系列現貨。',
          price: 590,
          imageUrl: 'assets/images/hang tag1.jpg',
          images: [
            'assets/images/hang tag1.jpg',
            'assets/images/hang tag2.jpg',
          ],
          options: ['KOYA', 'RJ', 'SHOOKY', 'MANG', 'CHIMMY', 'TATA', 'COOKY'],
        ),
        Product(
          id: 'p3',
          title: 'BT21 燒酒杯',
          description: '全款圖案皆有現貨，輕巧實用。',
          price: 450,
          imageUrl: 'assets/images/bt21_cup1.jpg',
          images: [
            'assets/images/bt21_cup1.jpg',
            'assets/images/bt21_cup2.jpg',
            'assets/images/bt21_cup3.jpg',
            'assets/images/bt21_cup4.jpg',
            'assets/images/bt21_cup5.jpg',
            'assets/images/bt21_cup6.jpg',
            'assets/images/bt21_cup7.jpg',
            'assets/images/bt21_cup8.jpg',
          ],
          options: [
            'TATA',
            'RJ',
            'CHIMMY',
            'MANG',
            'COOKY',
            'SHOOKY',
            'KOYA'
          ],
        ),
        Product(
          id: 'p4',
          title: 'BT21 鍵盤',
          description: '可愛BT21造型鍵盤，手感極佳，多款式可選。',
          price: 950,
          imageUrl: 'assets/images/bt21_keyboard.jpg',
          images: [
            'assets/images/bt21_keyboard.jpg',
            'assets/images/bt21_keyboard3.jpg',
          ],
          options: ['CHIMMY黃色', 'COOKY粉色', 'KOYA藍色','TATA紅色','MANG紫色',
          'RJ白色','SHOOKY棕色'],
        ),
        Product(
          id: 'p5',
          title: 'BT21 月曆',
          description: '附贈裝飾貼紙可貼至月曆。',
          price: 390,
          imageUrl: 'assets/images/bt21_1.jpg',
          images: [
            'assets/images/bt21_1.jpg',
            'assets/images/bt21_2.jpg',
            'assets/images/bt21_3.jpg',
            'assets/images/bt21_4.jpg',
            'assets/images/bt21_5.jpg',
          ],
          options: ['2026款'],
        ),
      ];

      // 如果有搜尋條件 query 就做簡單過濾
      if (query.isNotEmpty) {
        return mockProducts.where((p) => p.title.contains(query)).toList();
      }
      return mockProducts;
    } catch (e) {
      throw Exception('網路連線失敗: $e');
    }
  }

  // 發送訂單至後端
static Future<bool> createOrder(Map<String, dynamic> orderData) async {
try {
final response = await http.post(
Uri.parse('$baseUrl/orders'), // 請確認你的 API 端點路徑
headers: {'Content-Type': 'application/json'},
body: jsonEncode(orderData), // 將整份 orderData 轉成 JSON 送給後端
);

return response.statusCode == 200 || response.statusCode == 201;
} catch (e) {
print('下單失敗: $e');
return false;
}
}
}