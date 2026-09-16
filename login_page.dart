import 'package:flutter/material.dart';
import 'user_manager.dart'; // 確定有引入 user_manager
import 'register_page.dart'; // ➕ 1. 補上註冊頁面的引用

class LoginPage extends StatefulWidget {
  final String? defaultEmail;

  const LoginPage({Key? key, this.defaultEmail}) : super(key: key);

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _emailController;
  final _passwordController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController(text: widget.defaultEmail ?? '');
  }

  void _handleLogin() {
    if (_formKey.currentState!.validate()) {
      String email = _emailController.text.trim();
      String password = _passwordController.text;

      // 1. 從 UserManager 裡面搜尋註冊時儲存的完整資料
      final userData = UserManager.login(email, password);

      if (userData != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('登入成功！')),
        );

        // 2. 把包含完整名字 (Ty) 的 Map 傳回 ProfilePage
        Navigator.pop(context, userData);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('帳號或密碼錯誤，或該帳號尚未註冊！')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('會員登入'), centerTitle: true),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('歡迎回來', style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
              const SizedBox(height: 24),

              // 電子郵件輸入框
              TextFormField(
                controller: _emailController,
                decoration: const InputDecoration(
                  labelText: '電子郵件',
                  prefixIcon: Icon(Icons.email_outlined),
                  border: OutlineInputBorder(),
                ),
                validator: (v) => v == null || v.isEmpty ? '請輸入電子郵件' : null,
              ),
              const SizedBox(height: 16),

              // 密碼輸入框
              TextFormField(
                controller: _passwordController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: '密碼',
                  prefixIcon: Icon(Icons.lock_outline),
                  border: OutlineInputBorder(),
                ),
                validator: (v) => v == null || v.isEmpty ? '請輸入密碼' : null,
              ),
              const SizedBox(height: 24),

              // 登入按鈕
              ElevatedButton(
                onPressed: _handleLogin,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: Colors.deepPurple,
                  foregroundColor: Colors.white,
                ),
                child: const Text('登入', style: TextStyle(fontSize: 16)),
              ),

              const SizedBox(height: 16),

              // ➕ 2. 新增註冊新帳戶按鈕區塊
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text("還沒有帳號嗎？"),
                  TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const RegisterPage()),
                      );
                    },
                    child: const Text(
                      '註冊新帳戶',
                      style: TextStyle(
                        color: Colors.deepPurple,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}