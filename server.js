const express = require('express');
const cors = require('cors');

const app = express();
const PORT = 3000;

// 中間件 (Middleware)
app.use(cors()); // 允許 Flutter 跨網域請求
app.use(express.json()); // 解析 JSON 格式請求

// 模擬資料庫裡的商品資料
// 模擬資料庫裡的商品資料 (已新增 images 與 options 欄位)
const mockProducts = [
  {
    id: 'p1',
    title: 'BT21 攜帶式手風扇',
    description: '風速功能三段，USB充電。',
    price: 650,
    imageUrl: 'assets/images/handy fan1.jpg',
    images: [
      'assets/images/handy fan1.jpg',
      'assets/images/handy fan3.jpg',
      'assets/images/handy fan2.jpg'
    ],
    options: ['KOYA', 'RJ', 'SHOOKY', 'MANG', 'CHIMMY', 'TATA', 'COOKY']
  },
  {
    id: 'p2',
    title: 'BT21 BABY FLUFFY系列吊飾',
    description: '全系列現貨。',
    price: 590,
    imageUrl: 'assets/images/hang tag1.jpg',
    images: [
      'assets/images/hang tag1.jpg',
      'assets/images/hang tag2.jpg'
    ],
    options: ['KOYA', 'RJ', 'SHOOKY', 'MANG', 'CHIMMY', 'TATA', 'COOKY']
  },
  {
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
  },
  {
    id: 'p4',
    title: 'BT21 鍵盤',
    description: '多色可選，現貨齊全。',
    price: 950,
    imageUrl: 'assets/images/bt21_keyboard.jpg',
    images: [
      'assets/images/bt21_keyboard.jpg',
      'assets/images/bt21_keyboard3.jpg',
    ],
    options: [
      'CHIMMY黃色',
      'COOKY粉色',
      'KOYA藍色',
      'TATA紅色',
      'MANG紫色',
      'RJ白色',
      'SHOOKY棕色'
    ]
  },
  {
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
  },
];

// 儲存訂單的陣列 (暫存於記憶體)
let orders = [];

// 測試 API 首頁
app.get('/', (req, res) => {
  res.send('Shopping App Backend is running!');
});

// 1. 取得所有商品 API（支援搜尋）
app.get('/api/products', (req, res) => {
  const searchQuery = req.query.search ? req.query.search.trim().toLowerCase() : '';

  if (!searchQuery) {
    return res.json(mockProducts);
  }

  // 根據關鍵字過濾商品
  const filtered = mockProducts.filter((p) => {
    return (
      p.title.toLowerCase().includes(searchQuery) ||
      p.description.toLowerCase().includes(searchQuery)
    );
  });

  res.json(filtered);
});

// 2. 下單 API (接收 Flutter 傳來的訂單)
// 處理訂單 API
app.post('/api/orders', (req, res) => {
  const orderData = req.body;

  console.log('--------------------------------');
  console.log('📦 收到新訂單！');
  console.log('詳細內容：', orderData);
  console.log('--------------------------------');

  res.status(200).json({ message: '訂單建立成功！', order: orderData });
});

// 3. 取得所有訂單 API (供瀏覽器查詢)
app.get('/api/orders', (req, res) => {
  res.json(orders);
});

// 啟動伺服器
app.listen(PORT, () => {
  console.log(`🚀 伺服器已成功啟動：http://localhost:${PORT}`);
});