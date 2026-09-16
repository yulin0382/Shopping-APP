import 'address_page.dart';
import 'package:flutter/material.dart';
import 'login_page.dart';
import 'register_page.dart';
import 'user_manager.dart'; // 記得確認有匯入

class ProfilePage extends StatefulWidget {
  const ProfilePage({Key? key}) : super(key: key);

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  bool isLoggedIn = false;
  String userName = '';
  String userEmail = '';

  @override
  Widget build(BuildContext context) {
    // 判斷 currentUserEmail 是否有值（有值代表已登入）
    final isLoggedIn = UserManager.currentUserEmail != null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('個人資料'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: isLoggedIn ? _buildLoggedInView() : _buildLoggedOutView(),
      ),
    );
  }

  // 🔒 未登入介面
  Widget _buildLoggedOutView() {
    return Padding(
      padding: const EdgeInsets.all(32.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(height: 60),
          CircleAvatar(
            radius: 45,
            backgroundColor: Colors.grey[200],
            child: Icon(Icons.person_outline, size: 50, color: Colors.grey[600]),
          ),
          const SizedBox(height: 20),
          const Text(
            '歡迎來到購物商場',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            '登入或註冊帳號以查看個人資料與訂單紀錄',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey[600]),
          ),
          const SizedBox(height: 36),

          ElevatedButton(
            style: ElevatedButton.styleFrom(
              minimumSize: const Size.fromHeight(50),
              backgroundColor: Colors.deepPurple,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const LoginPage()),
              );
              _handleAuthResult(result);
            },
            child: const Text('會員登入', style: TextStyle(fontSize: 16)),
          ),
          const SizedBox(height: 12),

          OutlinedButton(
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(50),
            ),
            onPressed: () async {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const RegisterPage()),
              );
              _handleAuthResult(result);
            },
            child: const Text('申請帳戶 / 註冊', style: TextStyle(fontSize: 16)),
          ),
        ],
      ),
    );
  }

  // 🔓 已登入介面
  Widget _buildLoggedInView() {
    return Column(
      children: [
        const SizedBox(height: 20),
        Center(
          child: Column(
            children: [
              const CircleAvatar(
                radius: 50,
                backgroundColor: Colors.deepPurple,
                child: Icon(Icons.person, size: 50, color: Colors.white),
              ),
              const SizedBox(height: 12),

// 1. 顯示姓名（大字粗體）
              Text(
                UserManager.currentUserName ?? '使用者',
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),

              // 2. 顯示 Email（小字灰色）
              Text(
                UserManager.currentUserEmail ?? '',
                style: TextStyle(fontSize: 14, color: Colors.grey[600]),
              ),
            ],
          ),
        ),
        const SizedBox(height: 30),
        const Divider(),

        _buildProfileTile(
          icon: Icons.shopping_bag_outlined,
          title: '我的訂單',
          onTap: () {},
        ),
        _buildProfileTile(
          icon: Icons.favorite_border,
          title: '我的收藏',
          onTap: () {},
        ),
        _buildProfileTile(
          icon: Icons.location_on_outlined,
          title: '收件地址管理',
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => AddressPage(userEmail: userEmail),
              ),
            );
          },
        ),
        _buildProfileTile(
          icon: Icons.settings_outlined,
          title: '帳號設定',
          onTap: () {},
        ),

        // 清空測試資料按鈕
        _buildProfileTile(
          icon: Icons.cleaning_services_outlined,
          title: '清空所有註冊測試資料',
          onTap: () {
            _showClearDataDialog(context);
          },
        ),

        const Divider(),
        const SizedBox(height: 10),

        ListTile(
          leading: const Icon(Icons.logout, color: Colors.red),
          title: const Text(
            '登出帳號',
            style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
          ),
          onTap: () {
            _showLogoutDialog(context);
          },
        ),
      ],
    );
  }

  void _handleAuthResult(dynamic result) {
    if (result != null && result is Map<String, String>) {
      setState(() {
        isLoggedIn = true;
        userName = result['name'] ?? '使用者';
        userEmail = result['email'] ?? '';
      });
    }
  }

  Widget _buildProfileTile({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
      onTap: onTap,
    );
  }

  // 1. 登出確認彈窗
  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('確認登出'),
        content: const Text('您確定要登出目前的帳號嗎？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                isLoggedIn = false;
                userName = '';
                userEmail = '';
              });
            },
            child: const Text('登出', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  // 2. 清除資料確認彈窗（修正紅線的地方）
  void _showClearDataDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('確認清空資料'),
        content: const Text('確定要清除所有已註冊的測試帳號嗎？清除後需要重新註冊。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);

              // 執行清空資料
              UserManager.clearAllUsers();

              // 切回未登入
              setState(() {
                isLoggedIn = false;
                userName = '';
                userEmail = '';
              });

              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('已成功清空所有註冊資料！')),
              );
            },
            child: const Text('確認清空', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}