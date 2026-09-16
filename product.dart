class Product {
  final String id;
  final String title;
  final String description;
  final double price;
  final String imageUrl;
  final List<String> images;   // 👈 新增多圖列表
  final List<String> options;  // 👈 新增規格選項

  Product({
    required this.id,
    required this.title,
    required this.description,
    required this.price,
    required this.imageUrl,
    List<String>? images,
    List<String>? options,
  })  : images = images ?? [imageUrl], // 若沒傳入 images，預設放 imageUrl
        options = options ?? [];

  // 解析 API 傳回的 JSON 資料
  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      imageUrl: json['imageUrl'] ?? '',
      images: json['images'] != null
          ? List<String>.from(json['images'])
          : [json['imageUrl'] ?? ''],
      options: json['options'] != null
          ? List<String>.from(json['options'])
          : [],
    );
  }
}