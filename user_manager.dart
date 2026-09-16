class UserManager {

  // 1. 新增當前登入使用者的 Email 紀錄變數
  // 1. 紀錄當前登入者的 Email 變數（不能刪掉這行）
  static String? currentUserEmail;

// 2. 帳號資料
  static final Map<String, Map<String, String>> _users = {};

// 3. 取得當前登入者姓名（放在 _users 下方就不會紅字了）
  static String? get currentUserName {
    if (currentUserEmail == null) return null;
    return _users[currentUserEmail]?['name'];
  }
  // 地址資料 key: email, value: 地址列表 List<Map<String, dynamic>>
  static final Map<String, List<Map<String, dynamic>>> _userAddresses = {};

  // --- 帳號管理 ---
  static bool register(String name, String email, String password) {
    if (_users.containsKey(email)) return false;
    _users[email] = {'name': name, 'password': password};
    _userAddresses[email] = []; // 初始化地址列表
    return true;
  }

  static Map<String, String>? login(String email, String password) {
    if (_users.containsKey(email)) {
      final user = _users[email]!;
      if (user['password'] == password) {
        // 2. 登入成功時，自動紀錄目前登入的 email
        currentUserEmail = email;
        return {'name': user['name']!, 'email': email};
      }
    }
    return null;
  }

  // 3. 新增登出功能
  static void logout() {
    currentUserEmail = null;
  }

  static void clearAllUsers() {
    _users.clear();
    _userAddresses.clear();
    currentUserEmail = null;
  }

  // --- 地址管理 ---
  static List<Map<String, dynamic>> getAddresses(String email) {
    return _userAddresses[email] ?? [];
  }

  // 取得常用（預設）地址
  static Map<String, dynamic>? getDefaultAddress(String email) {
    // 1. 先用傳入的 email 找
    if (_userAddresses.containsKey(email) && _userAddresses[email]!.isNotEmpty) {
      final list = _userAddresses[email]!;
      try {
        return list.firstWhere((item) => item['isDefault'] == true);
      } catch (_) {
        return list.first;
      }
    }

    // 2. 容錯機制：如果 email 對不上，直接抓全域第一筆設為常用的地址
    for (var addressList in _userAddresses.values) {
      if (addressList.isNotEmpty) {
        try {
          return addressList.firstWhere((item) => item['isDefault'] == true);
        } catch (_) {
          return addressList.first;
        }
      }
    }

    return null;
  }

  // 新增地址
  static void addAddress(String email, Map<String, dynamic> addressData) {
    if (!_userAddresses.containsKey(email)) {
      _userAddresses[email] = [];
    }

    // 如果設為預設，先把其他地址的預設取消
    if (addressData['isDefault'] == true) {
      for (var item in _userAddresses[email]!) {
        item['isDefault'] = false;
      }
    } else if (_userAddresses[email]!.isEmpty) {
      // 若是第一筆地址，自動設為預設
      addressData['isDefault'] = true;
    }

    _userAddresses[email]!.add(addressData);
  }

  // 設定指定索引的地址為預設
  static void setDefaultAddress(String email, int index) {
    final list = _userAddresses[email];
    if (list != null && index < list.length) {
      for (int i = 0; i < list.length; i++) {
        list[i]['isDefault'] = (i == index);
      }
    }
  }

  // 刪除地址
  static void deleteAddress(String email, int index) {
    final list = _userAddresses[email];
    if (list != null && index < list.length) {
      bool wasDefault = list[index]['isDefault'] ?? false;
      list.removeAt(index);
      if (wasDefault && list.isNotEmpty) {
        list[0]['isDefault'] = true;
      }
    }
  }
}