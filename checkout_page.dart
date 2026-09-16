import 'login_page.dart';
import 'package:flutter/material.dart';
import 'user_manager.dart';

class CheckoutPage extends StatefulWidget {
  final String userEmail;

  const CheckoutPage({Key? key, required this.userEmail}) : super(key: key);

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  final _formKey = GlobalKey<FormState>();

  bool _useDefaultAddress = true; // 是否勾選使用常用地址

  // 輸入框 Controller
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _telController = TextEditingController(); // 市內電話 (選填)
  final _addressController = TextEditingController();

  // 生日選擇變數
  int? _birthYear;
  int? _birthMonth;
  int? _birthDay;

  // 付款方式
  String _paymentMethod = '現金付款';

  @override
  @override
  void initState() {
    super.initState();

    bool isLoggedIn = UserManager.currentUserEmail != null && UserManager.currentUserEmail!.isNotEmpty;
    if (!isLoggedIn) {
      // 未登入：跳出登入視窗
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _showLoginDialog();
      });
    } else {
      // 已登入：載入常用地址
      final defaultAddress = UserManager.getDefaultAddress(UserManager.currentUserEmail!);
      if (defaultAddress != null) {
        _loadDefaultAddress(defaultAddress);
      } else {
        _useDefaultAddress = false;
      }
    }
  }

  // 跳出未登入提示彈窗
  void _showLoginDialog() {
    showDialog(
      context: context,
      barrierDismissible: false, // 強制選擇，不能點擊背景關閉
      builder: (context) => AlertDialog(
        title: const Text('請先登入會員'),
        content: const Text('結帳與下單功能需要登入會員才能繼續喔！'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context); // 關閉彈窗
              Navigator.pop(context); // 退回上一頁
            },
            child: const Text('返回上一頁'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.deepPurple),
            onPressed: () {
              Navigator.pop(context); // 關閉彈窗
              // 跳轉到登入頁面
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => const LoginPage()),
              );
            },
            child: const Text('前往登入', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _telController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  // 載入常用地址資料
  void _loadDefaultAddress(Map<String, dynamic> defaultAddress) {
    _nameController.text = defaultAddress['name'] ?? '';
    _phoneController.text = defaultAddress['phone'] ?? '';
    _addressController.text = defaultAddress['address'] ?? '';
  }

  // 提交訂單
  void _submitOrder() {
    if (_formKey.currentState!.validate()) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('訂單建立成功！'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('收件人：${_nameController.text}'),
              Text('電話：${_phoneController.text}'),
              if (_telController.text.isNotEmpty) Text('市話：${_telController.text}'),
              Text('地址：${_addressController.text}'),
              Text('付款方式：$_paymentMethod'),
              if (_birthYear != null && _birthMonth != null && _birthDay != null)
                Text('生日：$_birthYear/$_birthMonth/$_birthDay'),
            ],
          ),
          actions: [
            ElevatedButton(
              onPressed: () {
                // 直接退回到應用程式的第一頁（首頁/商品列表）
                Navigator.of(context).popUntil((route) => route.isFirst);
              },
              child: const Text('確定'),
            )
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final defaultAddress = UserManager.getDefaultAddress(widget.userEmail);
    final bool isReadOnly = _useDefaultAddress && defaultAddress != null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('結帳與收件資訊'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // --- 收件人資料標題 ---
              const Text(
                '收件人資料',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),

              // --- 常用地址勾選區塊 ---
              if (defaultAddress != null)
                Card(
                  margin: const EdgeInsets.only(bottom: 16),
                  elevation: 0,
                  color: Colors.deepPurple.shade50.withOpacity(0.5),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                    side: BorderSide(color: Colors.deepPurple.shade100),
                  ),
                  child: CheckboxListTile(
                    title: const Text(
                      '使用常用收件地址',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                    ),
                    subtitle: Text(
                      '${defaultAddress['name']} (${defaultAddress['phone']})\n${defaultAddress['address']}',
                      style: const TextStyle(fontSize: 13),
                    ),
                    value: _useDefaultAddress,
                    activeColor: Colors.deepPurple,
                    controlAffinity: ListTileControlAffinity.leading,
                    onChanged: (val) {
                      setState(() {
                        _useDefaultAddress = val ?? false;
                        if (_useDefaultAddress) {
                          _loadDefaultAddress(defaultAddress);
                        } else {
                          // 切換為手動填寫時自動清空欄位
                          _nameController.clear();
                          _phoneController.clear();
                          _addressController.clear();
                        }
                      });
                    },
                  ),
                )
              else
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 16),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.amber.shade50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.amber.shade200),
                  ),
                  child: Row(
                    children: const [
                      Icon(Icons.info_outline, color: Colors.amber, size: 20),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '尚未設定常用地址，請在下方手動填寫。',
                          style: TextStyle(color: Colors.amber, fontSize: 13),
                        ),
                      ),
                    ],
                  ),
                ),

              // --- 姓名輸入框 ---
              TextFormField(
                controller: _nameController,
                readOnly: isReadOnly,
                decoration: InputDecoration(
                  labelText: '姓名 *',
                  filled: isReadOnly,
                  fillColor: isReadOnly ? Colors.grey.shade100 : Colors.transparent,
                  border: const OutlineInputBorder(),
                ),
                validator: (v) => v == null || v.trim().isEmpty ? '請輸入姓名' : null,
              ),
              const SizedBox(height: 16),

              // --- 生日選擇器 ---
              const Text('生日 *', style: TextStyle(color: Colors.grey, fontSize: 12)),
              const SizedBox(height: 4),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<int>(
                      value: _birthYear,
                      decoration: const InputDecoration(border: OutlineInputBorder(), hintText: '年'),
                      items: List.generate(80, (i) => 2026 - i)
                          .map((y) => DropdownMenuItem(value: y, child: Text('$y 年')))
                          .toList(),
                      onChanged: (v) => setState(() => _birthYear = v),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: DropdownButtonFormField<int>(
                      value: _birthMonth,
                      decoration: const InputDecoration(border: OutlineInputBorder(), hintText: '月'),
                      items: List.generate(12, (i) => i + 1)
                          .map((m) => DropdownMenuItem(value: m, child: Text('$m 月')))
                          .toList(),
                      onChanged: (v) => setState(() => _birthMonth = v),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: DropdownButtonFormField<int>(
                      value: _birthDay,
                      decoration: const InputDecoration(border: OutlineInputBorder(), hintText: '日'),
                      items: List.generate(31, (i) => i + 1)
                          .map((d) => DropdownMenuItem(value: d, child: Text('$d 日')))
                          .toList(),
                      onChanged: (v) => setState(() => _birthDay = v),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // --- 手機號碼輸入框 ---
              TextFormField(
                controller: _phoneController,
                readOnly: isReadOnly,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  labelText: '手機號碼 *',
                  filled: isReadOnly,
                  fillColor: isReadOnly ? Colors.grey.shade100 : Colors.transparent,
                  border: const OutlineInputBorder(),
                ),
                validator: (v) => v == null || v.trim().isEmpty ? '請輸入手機號碼' : null,
              ),
              const SizedBox(height: 16),

              // --- 市內電話 (選填) ---
              TextFormField(
                controller: _telController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: '市內電話 (選填)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),

              // --- 收件地址輸入框 ---
              TextFormField(
                controller: _addressController,
                readOnly: isReadOnly,
                maxLines: 2,
                decoration: InputDecoration(
                  labelText: '收件地址 *',
                  filled: isReadOnly,
                  fillColor: isReadOnly ? Colors.grey.shade100 : Colors.transparent,
                  border: const OutlineInputBorder(),
                ),
                validator: (v) => v == null || v.trim().isEmpty ? '請輸入收件地址' : null,
              ),

              const SizedBox(height: 24),
              const Divider(height: 1),
              const SizedBox(height: 20),

              // --- 付款方式區塊 ---
              const Text(
                '付款方式',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),

              RadioListTile<String>(
                title: const Text('現金付款'),
                value: '現金付款',
                groupValue: _paymentMethod,
                activeColor: Colors.deepPurple,
                onChanged: (v) => setState(() => _paymentMethod = v!),
              ),
              RadioListTile<String>(
                title: const Text('信用卡'),
                value: '信用卡',
                groupValue: _paymentMethod,
                activeColor: Colors.deepPurple,
                onChanged: (v) => setState(() => _paymentMethod = v!),
              ),
              RadioListTile<String>(
                title: const Text('LINE Pay'),
                value: 'LINE Pay',
                groupValue: _paymentMethod,
                activeColor: Colors.deepPurple,
                onChanged: (v) => setState(() => _paymentMethod = v!),
              ),

              const SizedBox(height: 32),

              // --- 送出按鈕 ---
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                  backgroundColor: Colors.deepPurple,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                onPressed: _submitOrder,
                child: const Text('確認送出訂單', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}