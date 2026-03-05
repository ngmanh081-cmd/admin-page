import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

void main() => runApp(const MaterialApp(
  home: AdminDashboard(),
  debugShowCheckedModeBanner: false,
));

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  _AdminDashboardState createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  List profiles = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchProfiles();
  }

  // 1. Hàm lấy danh sách hồ sơ (Giữ nguyên địa chỉ 127.0.0.1)
  Future<void> fetchProfiles() async {
    setState(() => isLoading = true);
    try {
      final response = await http.get(Uri.parse('http://127.0.0.1:8000/api/profiles?limit=100'));
      if (response.statusCode == 200) {
        setState(() {
          profiles = json.decode(response.body);
          isLoading = false;
        });
      }
    } catch (e) {
      debugPrint("Lỗi kết nối API: $e");
      setState(() => isLoading = false);
    }
  }

  // 2. Hàm Xóa Hồ sơ dành cho Admin
  Future<void> deleteProfile(int profileId) async {
    try {
      final response = await http.delete(
        Uri.parse('http://127.0.0.1:8000/api/admin/profiles/$profileId'),
      );

      if (response.statusCode == 200) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Đã xóa thành công hồ sơ ID: $profileId")),
        );
        fetchProfiles(); // Tải lại danh sách sau khi xóa
      }
    } catch (e) {
      debugPrint("Lỗi khi xóa: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Trang Quản Trị Hệ Thống"), 
        backgroundColor: Colors.redAccent,
        actions: [
          IconButton(onPressed: fetchProfiles, icon: const Icon(Icons.refresh))
        ],
      ),
      body: isLoading 
        ? const Center(child: CircularProgressIndicator())
        : ListView.builder(
            itemCount: profiles.length,
            itemBuilder: (context, index) {
              final profile = profiles[index];
              return Card(
                margin: const EdgeInsets.all(10),
                child: ListTile(
                  leading: CircleAvatar(child: Text(profile['UserID'].toString())),
                  title: Text("Giá: ${profile['PricePerHour']} VNĐ/giờ"),
                  subtitle: Text(profile['Bio'] ?? "Không có mô tả"),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Trạng thái hoạt động
                      Icon(
                        profile['IsActive'] ? Icons.check_circle : Icons.pause_circle,
                        color: profile['IsActive'] ? Colors.green : Colors.grey,
                      ),
                      const SizedBox(width: 8),
                      // Nút Xóa hồ sơ
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () {
                          // Hiện thông báo xác nhận trước khi xóa
                          showDialog(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              title: const Text("Xác nhận"),
                              content: const Text("Bạn có chắc muốn xóa hồ sơ này?"),
                              actions: [
                                TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Hủy")),
                                TextButton(
                                  onPressed: () {
                                    Navigator.pop(ctx);
                                    deleteProfile(profile['ProfileID']);
                                  }, 
                                  child: const Text("Xóa", style: TextStyle(color: Colors.red))
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
      floatingActionButton: FloatingActionButton(
        onPressed: fetchProfiles,
        child: const Icon(Icons.sync),
      ),
    );
  }
}