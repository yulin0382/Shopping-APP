import 'user_manager.dart';
import 'login_page.dart';
import 'profile_page.dart';
import 'product_image.dart';
import 'api_service.dart';
import 'product.dart';
import 'package:flutter/material.dart';

final GlobalKey<ScaffoldMessengerState> messengerKey = GlobalKey<ScaffoldMessengerState>();

void main() {
  runApp(const MyApp());
}



// --- 2. 購物車項目模型 ---
class CartItem {
  final Product product;
  final String? selectedOption;
  int quantity;

  CartItem({
    required this.product,
    this.selectedOption,
    this.quantity = 1,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': product.id,              // 👈 後端要的是 'id'，不是 'productId'
      'title': product.title,
      'price': product.price,
      'quantity': quantity,
      'spec': selectedOption ?? '標準規格', // 👈 關鍵！後端要的是 'spec'，不是 'selectedOption'
    };
  }
}

// 模擬商品資料
final List<Product> mockProducts = [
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
    description: '多色可選，現貨齊全。',
    price: 950,
    imageUrl: 'assets/images/bt21_keyboard.jpg',
    images: [
      'assets/images/bt21_keyboard.jpg',
      'assets/images/bt21_keyboard3.jpg',// 若本地只有一張圖片，就重覆放主圖，或加上其他圖檔路徑
    ],
    options: [
      'CHIMMY黃色',
      'COOKY粉色',
      'KOYA藍色',
      'TATA紅色',
      'MANG紫色',
      'RJ白色',
      'SHOOKY棕色'
    ],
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

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  // 全域購物車清單
  final List<CartItem> _cartItems = [];
  // 全域收藏商品 ID 清單
  final Set<String> _favoriteProductIds = {};

  // 切換收藏狀態
  void _toggleFavorite(String productId) {
    setState(() {
      if (_favoriteProductIds.contains(productId)) {
        _favoriteProductIds.remove(productId);
      } else {
        _favoriteProductIds.add(productId);
      }
    });
  }
// 加入購物車方法（增加 selectedOption 規格參數）
  void _addToCart(Product product, String? selectedOption) {
    // 1. 確保拿到規格名稱，若傳入 null 則自動拿第一個規格或預設值
    final String optionName = (selectedOption != null && selectedOption.isNotEmpty)
        ? selectedOption
        : (product.options.isNotEmpty ? product.options.first : '標準規格');

    setState(() {
      // 2. 尋找購物車內是否已有「同商品 ID」且「同規格」的 CartItem 物件
      final index = _cartItems.indexWhere(
            (item) => item.product.id == product.id && item.selectedOption == optionName,
      );

      if (index >= 0) {
        // 3. 如果已有相同商品與規格，數量 + 1 (建立新的 CartItem 覆蓋)
        _cartItems[index] = CartItem(
          product: product,
          quantity: _cartItems[index].quantity + 1,
          selectedOption: optionName,
        );
      } else {
        // 4. 新增項目：建立新的 CartItem 物件並帶上選好的規格
        _cartItems.add(
          CartItem(
            product: product,
            quantity: 1,
            selectedOption: optionName, // 👈 這裡把規格帶進物件
          ),
        );
      }
    });

    // 5. 提示訊息
    messengerKey.currentState?.hideCurrentSnackBar();
    messengerKey.currentState?.showSnackBar(
      SnackBar(
        content: Text('已將 ${product.title} ($optionName) 加入購物車'),
        duration: const Duration(seconds: 1),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // 增加數量
  void _increaseQuantity(CartItem item) {
    setState(() {
      item.quantity += 1;
    });
  }

  // 減少數量
  void _decreaseQuantity(CartItem item) {
    setState(() {
      if (item.quantity > 1) {
        item.quantity -= 1;
      } else {
        _cartItems.remove(item);
      }
    });
  }

  // 清空購物車（結帳後）
  void _clearCart() {
    setState(() {
      _cartItems.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      scaffoldMessengerKey: messengerKey,
      debugShowCheckedModeBanner: false,
      title: '購物 App',
      theme: ThemeData(
        primarySwatch: Colors.deepOrange,
        useMaterial3: true,
      ),
      home: HomeScreen(
        cartItems: _cartItems,
        favoriteProductIds: _favoriteProductIds,
        onToggleFavorite: _toggleFavorite,
        onAddToCart: (product, option) => _addToCart(product, option),
        onIncrease: _increaseQuantity,
        onDecrease: _decreaseQuantity,
        onClearCart: _clearCart,
      ),
    );
  }
}

// --- 3. 首頁 (主頁面) ---
class HomeScreen extends StatefulWidget {
  final List<CartItem> cartItems;
  final Set<String> favoriteProductIds;
  final Function(String) onToggleFavorite;
  final Function(Product, String?) onAddToCart;
  final Function(CartItem) onIncrease;
  final Function(CartItem) onDecrease;
  final VoidCallback onClearCart;

  const HomeScreen({
    super.key,
    required this.cartItems,
    required this.favoriteProductIds,
    required this.onToggleFavorite,
    required this.onAddToCart,
    required this.onIncrease,
    required this.onDecrease,
    required this.onClearCart,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<List<Product>> _productsFuture;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // 頁面初始化時向後端 API 請求商品資料
    _productsFuture = ApiService.fetchProducts();
  }

  // 搜尋功能處理
  void _onSearch(String query) {
    setState(() {
      _productsFuture = ApiService.fetchProducts(query: query);
    });
  }

  @override
  Widget build(BuildContext context) {
    // 計算購物車總數量
    final cartCount = widget.cartItems.fold<int>(0, (sum, item) => sum + item.quantity);

    return Scaffold(
      appBar: AppBar(
        title: const Text('購物首頁'),
        actions: [
          // 1. 收藏夾按鈕
          IconButton(
            icon: const Icon(Icons.favorite, color: Colors.red),
            onPressed: () async {
              final products = await _productsFuture;
              final favoriteProducts = products
                  .where((product) => widget.favoriteProductIds.contains(product.id))
                  .toList();

              if (context.mounted) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => FavoritesScreen(
                      favoriteProducts: favoriteProducts,
                      favoriteProductIds: widget.favoriteProductIds,
                      onToggleFavorite: widget.onToggleFavorite,
                      onAddToCart: widget.onAddToCart, // 👈 補上缺少的這個參數
                    ),
                  ),
                );
              }
            },
          ),

          // 2. 個人資料頁面按鈕
// 2. 個人資料頁面按鈕
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ProfilePage()),
              );
              // 返回時觸發頁面刷新
              setState(() {});
            },
          ),
          // 🛒 原本的購物車圖示按鈕
          Stack(
            alignment: Alignment.center,
            children: [
              IconButton(
                icon: const Icon(Icons.shopping_cart),
                onPressed: () {
                  // 開啟購物車頁面
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => CartScreen(
                        cartItems: widget.cartItems,
                        totalPrice: widget.cartItems.fold(0.0, (sum, item) => sum + (item.product.price * item.quantity)),
                        onIncrease: widget.onIncrease,
                        onDecrease: widget.onDecrease,
                        onClearCart: widget.onClearCart,
                      ),
                    ),
                  );
                },
              ),
              if (cartCount > 0)
                Positioned(
                  right: 8,
                  top: 8,
                  child: CircleAvatar(
                    radius: 8,
                    backgroundColor: Colors.red,
                    child: Text(
                      '$cartCount',
                      style: const TextStyle(color: Colors.white, fontSize: 10),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          // 搜尋輸入框
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: '搜尋商品...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onSubmitted: _onSearch,
            ),
          ),

          // 後端 API 商品資料區塊
          Expanded(
            child: FutureBuilder<List<Product>>(
              future: _productsFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Text('連線失敗：${snapshot.error}'),
                  );
                }

                final products = snapshot.data ?? [];
                if (products.isEmpty) {
                  return const Center(child: Text('查無相關商品'));
                }

                return GridView.builder(
                  padding: const EdgeInsets.all(8.0),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.7,
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8,
                  ),
                  itemCount: products.length,
                  itemBuilder: (context, index) {
                    final product = products[index];
                    final isFavorite = widget.favoriteProductIds.contains(product.id);

                    return ProductCard(
                      product: product,
                      isFavorite: isFavorite,
                      onToggleFavorite: () => widget.onToggleFavorite(product.id),
                      onAddToCart: widget.onAddToCart,
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// --- 4. 商品卡片 ---
class ProductCard extends StatelessWidget {
  final Product product;
  final bool isFavorite;
  final VoidCallback onToggleFavorite;
  final Function(Product, String?) onAddToCart;
  const ProductCard({
    super.key,
    required this.product,
    required this.isFavorite,
    required this.onToggleFavorite,
    required this.onAddToCart,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => ProductDetailScreen(
              product: product,
              isFavorite: isFavorite,
              onToggleFavorite: onToggleFavorite,
              onAddToCart: onAddToCart,
            ),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                    child: ProductImage( // 👈 使用共用組件
                      imageUrl: product.imageUrl, // 👈 它能自動判斷 http 或 assets
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: GestureDetector(
                      onTap: onToggleFavorite,
                      child: CircleAvatar(
                        backgroundColor: Colors.white.withOpacity(0.8),
                        radius: 16,
                        child: Icon(
                          isFavorite ? Icons.favorite : Icons.favorite_border,
                          color: isFavorite ? Colors.red : Colors.grey,
                          size: 18,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '\$${product.price.toInt()}',
                        style: TextStyle(
                          color: Theme.of(context).primaryColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.add_shopping_cart, size: 20),
                        onPressed: () => onAddToCart(product, null),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// --- 5. 商品詳情頁 ---
// --- 5. 商品詳情頁面 (支援多圖切換與規格下拉選單) ---
// --- 5. 商品詳情頁面 (支援多圖切換與規格下拉選單) ---
class ProductDetailScreen extends StatefulWidget {
  final Product product;
  final bool isFavorite;
  final VoidCallback onToggleFavorite;
  final Function(Product, String?) onAddToCart;

  const ProductDetailScreen({
    super.key,
    required this.product,
    required this.isFavorite,
    required this.onToggleFavorite,
    required this.onAddToCart,
  });

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  late String selectedImage;
  String? selectedOption;
  late bool isFavorite; // 👈 1. 新增這一行

  @override
  void initState() {
    super.initState();
    // 預設顯示主圖
    selectedImage = widget.product.imageUrl;
    // 如果商品有規格選項，預設選取第一個
    if (widget.product.options.isNotEmpty) {
      selectedOption = widget.product.options.first;
    }
    isFavorite = widget.isFavorite; // 👈 2. 新增這一行 (讀取初始狀態)
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.product.title),
        actions: [
          IconButton(
            icon: Icon(
              isFavorite ? Icons.favorite : Icons.favorite_border, // 👈 改用 isFavorite
              color: isFavorite ? Colors.red : null,               // 👈 改用 isFavorite
            ),
            onPressed: () {
              setState(() {
                isFavorite = !isFavorite; // 👈 點擊瞬間切換狀態，愛心立刻變紅/變灰！
              });
              widget.onToggleFavorite(); // 👈 同時觸發底層資料更新
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start, // 👈 已修正為 CrossAxisAlignment
          children: [
            // 1. 主圖/大圖顯示
            ProductImage(
              imageUrl: selectedImage,
              width: double.infinity,
              height: 300,
              fit: BoxFit.cover,
            ),

            // 2. 多張縮圖切換區塊 (有多張圖時才會顯示)
            if (widget.product.images.length > 1)
              Container(
                height: 80,
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: widget.product.images.length,
                  itemBuilder: (context, index) {
                    final imgUrl = widget.product.images[index];
                    final isSelected = imgUrl == selectedImage;
                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          selectedImage = imgUrl; // 點擊縮圖切換大圖
                        });
                      },
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 6),
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: isSelected
                                ? Theme.of(context).primaryColor
                                : Colors.grey.shade300,
                            width: isSelected ? 2 : 1,
                          ),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: ProductImage(
                            imageUrl: imgUrl,
                            width: 60,
                            height: 60,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),

            // 3. 商品詳細資訊內文
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column( // 👈 已將 Padding 內部修正為 child: Column
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.product.title,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '\$${widget.product.price.toInt()}',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).primaryColor,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // 4. 下拉式選單區塊 (有規格時才會顯示)
                  if (widget.product.options.isNotEmpty) ...[
                    const Text(
                      '選擇規格：',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade400),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: selectedOption,
                          isExpanded: true,
                          items: widget.product.options.map((String option) {
                            return DropdownMenuItem<String>(
                              value: option,
                              child: Text(option),
                            );
                          }).toList(),
                          onChanged: (String? newValue) {
                            setState(() {
                              selectedOption = newValue;
                            });
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],

                  const Divider(),
                  const SizedBox(height: 16),
                  const Text(
                    '商品介紹',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    widget.product.description,
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey[700],
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Theme.of(context).primaryColor,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          onPressed: () {
            // 👈 加這行防呆：如果 selectedOption 是 null，自動抓商品的第一個規格！
            final optionToSend = selectedOption ??
                (widget.product.options.isNotEmpty ? widget.product.options.first : '標準規格');

            print('🚀【點擊按鈕】準備送出規格：$optionToSend');

            widget.onAddToCart(widget.product, optionToSend); // 👈 傳送確保有值的 optionToSend

            messengerKey.currentState?.hideCurrentSnackBar();
            messengerKey.currentState?.showSnackBar(
              SnackBar(
                content: Text('已將 ${widget.product.title} ($optionToSend) 加入購物車'),
                duration: const Duration(seconds: 1),
                behavior: SnackBarBehavior.floating,
              ),
            );
          },
          child: const Text(
            '加入購物車',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }
}

// --- 6. 收藏清單頁面 ---
class FavoritesScreen extends StatelessWidget {
  final List<Product> favoriteProducts;
  final Set<String> favoriteProductIds;
  final Function(String) onToggleFavorite;
  final Function(Product, String?) onAddToCart;

  const FavoritesScreen({
    super.key,
    required this.favoriteProducts,
    required this.favoriteProductIds,
    required this.onToggleFavorite,
    required this.onAddToCart,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('我的收藏'),
      ),
      body: favoriteProducts.isEmpty
          ? const Center(
        child: Text(
          '尚未收藏任何商品喔！',
          style: TextStyle(fontSize: 18, color: Colors.grey),
        ),
      )
          : ListView.builder(
        itemCount: favoriteProducts.length,
        itemBuilder: (context, index) {
          final product = favoriteProducts[index];
          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: ListTile(
              leading: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: ProductImage(
                  imageUrl: product.imageUrl,
                  width: 50,
                  height: 50,
                  fit: BoxFit.cover,
                ),
              ),
              title: Text(product.title),
              subtitle: Text('\$${product.price}'),
              trailing: IconButton(
                icon: const Icon(Icons.delete, color: Colors.red),
                onPressed: () {
                  favoriteProducts.removeAt(index);
                  onToggleFavorite(product.id);
                },
              ),
            ),
          );
        },
      ),
    );
  }
}

// --- 7. 購物車頁面 ---
class CartScreen extends StatelessWidget {
  final List<CartItem> cartItems;
  final double totalPrice;
  final Function(CartItem) onIncrease;
  final Function(CartItem) onDecrease;
  final VoidCallback onClearCart;

  const CartScreen({
    super.key,
    required this.cartItems,
    required this.totalPrice,
    required this.onIncrease,
    required this.onDecrease,
    required this.onClearCart,
  });

  // 封裝跳轉至結帳頁面邏輯
  void _goToCheckout(BuildContext context) {
    final orderItems = cartItems.map((item) => {
      'productId': item.product.id,
      'title': item.product.title,
      'price': item.product.price,
      'quantity': item.quantity,
      'selectedOption': item.selectedOption ?? '標準規格',
      'spec': item.selectedOption ?? '標準規格',
    }).toList();

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CheckoutScreen(
          cartItems: orderItems,
          totalPrice: totalPrice,
          onClearCart: onClearCart,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('購物車'),
        actions: [
          if (cartItems.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_sweep),
              onPressed: onClearCart,
            ),
        ],
      ),
      body: cartItems.isEmpty
          ? const Center(child: Text('購物車是空的'))
          : Column(
        children: [
          Expanded(
            child: ListView.builder(
              itemCount: cartItems.length,
              itemBuilder: (context, index) {
                final item = cartItems[index];
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Row(
                      children: [
                        // 🖼️ 補上商品圖片
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8.0),
                          child: Image.asset(
                            item.product.imageUrl, // 👈 若欄位叫 image 或 imagePath 請自行替換
                            width: 70,
                            height: 70,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                width: 70,
                                height: 70,
                                color: Colors.grey[300],
                                child: const Icon(Icons.image_not_supported),
                              );
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        // 商品資訊文字
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.product.title,
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                              ),
                              const SizedBox(height: 4),
                              Text('單價: \$${item.product.price}'),
                              if (item.selectedOption != null)
                                Text(
                                  '規格: ${item.selectedOption}',
                                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                                ),
                            ],
                          ),
                        ),
                        // 數量加減按鈕
                        Row(
                          children: [
                            IconButton(
                              icon: const Icon(Icons.remove_circle_outline),
                              onPressed: () => onDecrease(item),
                            ),
                            Text(
                              '${item.quantity}',
                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                            IconButton(
                              icon: const Icon(Icons.add_circle_outline),
                              onPressed: () => onIncrease(item),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          // 底部總計與結帳區塊
          Container(
            padding: const EdgeInsets.all(16.0),
            color: Colors.grey[200],
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '總計: \$${totalPrice.toStringAsFixed(2)}',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepPurple,
                  ),
                  onPressed: () async {
                    bool isLoggedIn = false;

                    if (!isLoggedIn) {
                      showDialog(
                        context: context,
                        builder: (dialogContext) => AlertDialog(
                          title: const Text('請先登入'),
                          content: const Text('結帳需要登入會員喔！'),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(dialogContext),
                              child: const Text('取消'),
                            ),
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.deepPurple,
                              ),
                              onPressed: () async {
                                Navigator.pop(dialogContext);
                                final userData = await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => const LoginPage(),
                                  ),
                                );

                                if (userData != null && context.mounted) {
                                  _goToCheckout(context);
                                }
                              },
                              child: const Text(
                                '前往登入',
                                style: TextStyle(color: Colors.white),
                              ),
                            ),
                          ],
                        ),
                      );
                    } else {
                      _goToCheckout(context);
                    }
                  },
                  child: const Text(
                    '前往結帳',
                    style: TextStyle(fontSize: 16, color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
class CheckoutScreen extends StatefulWidget {
  final List<dynamic> cartItems;
  final double totalPrice;
  final VoidCallback onClearCart;

  const CheckoutScreen({
    super.key,
    required this.cartItems,
    required this.totalPrice,
    required this.onClearCart,
  });

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  @override
  void initState() {
    super.initState();
    print("DEBUG: 進入結帳頁時的 Email 為 -> ${UserManager.currentUserEmail}");
  }

  // 文字輸入控制項
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _mobileController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();

  // 生日下拉選單變數
  int? _selectedYear;
  int? _selectedMonth;
  int? _selectedDay;

  // 付款方式 (預設現金付款)
  String _paymentMethod = '現金付款';

  // 動態生成年份 (例如 1950 ~ 今年)
  List<int> get _years {
    int currentYear = DateTime.now().year;
    return List.generate(currentYear - 1950 + 1, (index) => currentYear - index);
  }

  // 計算選定年月的天數
  int _getDaysInMonth(int? year, int? month) {
    if (year == null || month == null) return 31;
    return DateTime(year, month + 1, 0).day;
  }


  // 發送訂單至後端
  Future<void> _submitOrder() async {
    print('🛒 購物車第一項資料結構：${widget.cartItems.first}');
    print('👉 1. 按鈕有成功點擊！');

    //if (!_formKey.currentState!.validate()) {
    //print('❌ 2. 表單驗證失敗！有欄位未填或格式不對！');
    //return;
    //}

    print('✅ 3. 驗證通過，開始送出訂單！');

    if (_selectedYear == null || _selectedMonth == null || _selectedDay == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('請完整選擇出生年月日')),
      );
      return;
    }

    final birthday = '$_selectedYear-$_selectedMonth-$_selectedDay';

    // 1. 組合完整的訂單資料
    final orderData = {
      'recipient': {
        'name': _nameController.text,
        'birthday': birthday,
        'mobile': _mobileController.text,
        'phone': _phoneController.text,
        'address': _addressController.text,
      },
      'paymentMethod': _paymentMethod,
      'items': widget.cartItems.map((dynamic item) {
        if (item is CartItem) {
          return item.toJson();
        } else if (item is Map) {
          // 👈 這裡做最全面的相容性取值！
          final String option = item['selectedOption'] ?? item['spec'] ?? item['option'] ?? '標準規格';
          return {
            'id': item['productId'] ?? item['id'],
            'title': item['title'],
            'spec': option, // 👈 確保一定有拿到規格傳給後端
            'price': item['price'],
            'quantity': item['quantity'],
          };
        }
        return item;
      }).toList(),
      'totalPrice': widget.totalPrice,
    };

    // 2. 呼叫 ApiService 將完整資料傳給後端
    bool success = await ApiService.createOrder(orderData);
    // 如果你的 ApiService 已經支援帶入完整 orderData，可改為：
    // bool success = await ApiService.createOrderWithDetails(orderData);

    if (mounted) {
      if (success) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('🎉 訂單建立成功！'),
            content: Text('付款方式：$_paymentMethod\n收件人：${_nameController.text}\n已成功傳送至後端！'),
            actions: [
              TextButton(
                onPressed: () {
                  widget.onClearCart(); // 👈 加上這行：在返回首頁前執行清空購物車！
                  Navigator.of(context).popUntil((route) => route.isFirst);
                },
                child: const Text('回到首頁'),
              ),
            ],
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('下單失敗，請確認後端連線')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('結帳與收件資訊'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start, // 修正這裡：CrossAxisAlignment
            children: [
              const Text('收件人資料', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),

              // 姓名
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: '姓名 *', border: OutlineInputBorder()),
                validator: (val) => (val == null || val.isEmpty) ? '請輸入姓名' : null,
              ),
              const SizedBox(height: 12),

              // 生日 (下拉選單)
              const Text('生日 *', style: TextStyle(fontSize: 14, color: Colors.grey)),
              const SizedBox(height: 6),
              Row(
                children: [
                  // 年
                  Expanded(
                    child: DropdownButtonFormField<int>(
                      value: _selectedYear,
                      hint: const Text('年'),
                      items: _years.map((y) => DropdownMenuItem(value: y, child: Text('$y 年'))).toList(),
                      onChanged: (val) => setState(() {
                        _selectedYear = val;
                        _selectedDay = null; // 重置日
                      }),
                      decoration: const InputDecoration(border: OutlineInputBorder()),
                    ),
                  ),
                  const SizedBox(width: 8),
                  // 月
                  // 月
                  Expanded(
                    child: DropdownButtonFormField<int>(
                      value: _selectedMonth,
                      hint: const Text('月'),
                      items: List.generate(12, (i) => i + 1)
                          .map((m) => DropdownMenuItem(value: m, child: Text('$m 月')))
                          .toList(),
                      onChanged: (val) => setState(() {
                        _selectedMonth = val;
                        _selectedDay = null; // 重置日
                      }),
                      decoration: const InputDecoration(border: OutlineInputBorder()),
                    ),
                  ),
                  const SizedBox(width: 8),
                  // 日
                  Expanded(
                    child: DropdownButtonFormField<int>(
                      value: _selectedDay,
                      hint: const Text('日'),
                      items: List.generate(_getDaysInMonth(_selectedYear, _selectedMonth), (i) => i + 1)
                          .map((d) => DropdownMenuItem(value: d, child: Text('$d 日')))
                          .toList(),
                      onChanged: (val) => setState(() => _selectedDay = val),
                      decoration: const InputDecoration(border: OutlineInputBorder()),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // 手機
              TextFormField(
                controller: _mobileController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(labelText: '手機號碼 *', border: OutlineInputBorder()),
                validator: (val) => (val == null || val.isEmpty) ? '請輸入手機號碼' : null,
              ),
              const SizedBox(height: 12),

              // 市話 (選填)
              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(labelText: '市內電話 (選填)', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 12),

              // 地址
              TextFormField(
                controller: _addressController,
                decoration: const InputDecoration(labelText: '收件地址 *', border: OutlineInputBorder()),
                validator: (val) => (val == null || val.isEmpty) ? '請輸入收件地址' : null,
              ),
              const SizedBox(height: 24),

              // 付款方式選擇
              const Text('付款方式', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              RadioListTile<String>(
                title: const Text('現金付款'),
                value: '現金付款',
                groupValue: _paymentMethod,
                onChanged: (val) => setState(() => _paymentMethod = val!),
              ),
              RadioListTile<String>(
                title: const Text('信用卡'),
                value: '信用卡',
                groupValue: _paymentMethod,
                onChanged: (val) => setState(() => _paymentMethod = val!),
              ),
              RadioListTile<String>(
                title: const Text('LINE Pay'),
                value: 'LINE Pay',
                groupValue: _paymentMethod,
                onChanged: (val) => setState(() => _paymentMethod = val!),
              ),

              const SizedBox(height: 24),

              // 確認結帳按鈕
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                  //onPressed: _submitOrder,
                  onPressed: () {
                    print('🔥 點擊按鈕本體成功！');
                    _submitOrder();
                  },
                  child: Text(
                    '確認下單 (總金額 \$${widget.totalPrice.toInt()})',
                    style: const TextStyle(fontSize: 18, color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
