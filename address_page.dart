import 'package:flutter/material.dart';
import 'user_manager.dart';

class AddressPage extends StatefulWidget {
  final String userEmail;

  const AddressPage({Key? key, required this.userEmail}) : super(key: key);

  @override
  State<AddressPage> createState() => _AddressPageState();
}

class _AddressPageState extends State<AddressPage> {
  // 新增地址彈窗
  void _showAddAddressDialog() {
    final nameController = TextEditingController();
    final phoneController = TextEditingController();
    final addressController = TextEditingController();
    bool isDefault = false;
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('新增收件地址'),
          content: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: nameController,
                    decoration: const InputDecoration(labelText: '收件人姓名'),
                    validator: (v) => v == null || v.isEmpty ? '請輸入姓名' : null,
                  ),
                  TextFormField(
                    controller: phoneController,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(labelText: '聯絡電話'),
                    validator: (v) => v == null || v.isEmpty ? '請輸入電話' : null,
                  ),
                  TextFormField(
                    controller: addressController,
                    decoration: const InputDecoration(labelText: '詳細地址'),
                    validator: (v) => v == null || v.isEmpty ? '請輸入地址' : null,
                  ),
                  const SizedBox(height: 12),
                  SwitchListTile(
                    title: const Text('設為常用/預設地址', style: TextStyle(fontSize: 14)),
                    value: isDefault,
                    activeColor: Colors.deepPurple,
                    onChanged: (val) {
                      setDialogState(() {
                        isDefault = val;
                      });
                    },
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('取消'),
            ),
            ElevatedButton(
              onPressed: () {
                if (formKey.currentState!.validate()) {
                  UserManager.addAddress(widget.userEmail, {
                    'name': nameController.text.trim(),
                    'phone': phoneController.text.trim(),
                    'address': addressController.text.trim(),
                    'isDefault': isDefault,
                  });
                  setState(() {});
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('已成功新增地址！')),
                  );
                }
              },
              child: const Text('儲存'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final addresses = UserManager.getAddresses(widget.userEmail);

    return Scaffold(
      appBar: AppBar(title: const Text('收件地址管理'), centerTitle: true),
      body: addresses.isEmpty
          ? Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.location_off_outlined, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 12),
            Text('目前還沒有任何收件地址', style: TextStyle(color: Colors.grey[600], fontSize: 16)),
          ],
        ),
      )
          : ListView.builder(
        padding: const EdgeInsets.all(16.0),
        itemCount: addresses.length,
        itemBuilder: (context, index) {
          final item = addresses[index];
          bool isDefault = item['isDefault'] ?? false;

          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            shape: RoundedRectangleBorder(
              side: BorderSide(
                color: isDefault ? Colors.deepPurple : Colors.transparent,
                width: 1.5,
              ),
              borderRadius: BorderRadius.circular(8),
            ),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: isDefault ? Colors.deepPurple : Colors.grey[300],
                child: Icon(Icons.location_on, color: isDefault ? Colors.white : Colors.grey[700]),
              ),
              title: Row(
                children: [
                  Text('${item['name']} (${item['phone']})'),
                  if (isDefault) ...[
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.deepPurple.shade50,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const Text(
                        '常用',
                        style: TextStyle(color: Colors.deepPurple, fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ]
                ],
              ),
              subtitle: Text(item['address'] ?? ''),
              trailing: PopupMenuButton<String>(
                onSelected: (val) {
                  if (val == 'default') {
                    setState(() {
                      UserManager.setDefaultAddress(widget.userEmail, index);
                    });
                  } else if (val == 'delete') {
                    setState(() {
                      UserManager.deleteAddress(widget.userEmail, index);
                    });
                  }
                },
                itemBuilder: (context) => [
                  if (!isDefault)
                    const PopupMenuItem(value: 'default', child: Text('設為常用')),
                  const PopupMenuItem(value: 'delete', child: Text('刪除地址', style: TextStyle(color: Colors.red))),
                ],
              ),
            ),
          );
        },
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 14),
            backgroundColor: Colors.deepPurple,
            foregroundColor: Colors.white,
          ),
          onPressed: _showAddAddressDialog,
          icon: const Icon(Icons.add),
          label: const Text('新增新地址', style: TextStyle(fontSize: 16)),
        ),
      ),
    );
  }
}