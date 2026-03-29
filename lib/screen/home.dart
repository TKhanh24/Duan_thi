import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:duan_thi/model/profile.dart';
import 'package:duan_thi/screen/profile.dart';
import 'package:duan_thi/screen/login.dart';
import 'package:duan_thi/screen/product.dart';
import 'package:duan_thi/api/login_api.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  bool? _isLoggedIn;

  // ===================== INIT =====================

  @override
  void initState() {
    super.initState();
    _checkLoginStatus();
  }

  // ===================== LOGIC =====================

  Future<void> _checkLoginStatus() async {
    final loggedIn = await AuthService().isLoggedIn();
    if (!mounted) return;
    setState(() => _isLoggedIn = loggedIn);
    if (!loggedIn) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _showLoginDialog());
    }
  }

  void _showLoginDialog() {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          content: const Row(
            children: [
              Icon(Icons.lock_outline, color: Colors.grey),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Bạn cần đăng nhập để sử dụng chức năng này',
                  style: TextStyle(color: Colors.grey),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const Login()),
                ).then((_) => _checkLoginStatus());
              },
              child: const Text(
                'Đăng nhập',
                style: TextStyle(
                  color: Colors.orange,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Hủy'),
            ),
          ],
        );
      },
    );
  }

  void _confirmLogout() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: const Text('Đăng xuất'),
        content: const Text('Bạn có chắc muốn đăng xuất không?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            onPressed: () async {
              Navigator.pop(context);
              await AuthService().logout();
              if (!mounted) return;
              setState(() => _isLoggedIn = false);
              _showLoginDialog();
            },
            child: const Text('Đăng xuất'),
          ),
        ],
      ),
    );
  }

  Future<void> _handleGoToProfile() async {
    if (_isLoggedIn != true) {
      _showLoginDialog();
      return;
    }
    final dio = Dio();
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) =>
          const Center(child: CircularProgressIndicator(color: Colors.teal)),
    );
    try {
      final response = await dio.get('https://dummyjson.com/users/1');
      if (!mounted) return;
      Navigator.pop(context);
      if (response.statusCode == 200) {
        final profile = Profile.fromJson(response.data);
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => ProfileScreen(profile: profile)),
        );
      }
    } catch (e) {
      if (mounted) Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Không thể tải thông tin: $e'),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  /// Điều hướng sang màn hình danh sách sản phẩm
  void _handleGoToProducts() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ProductListScreen()),
    );
  }

  // ===================== BUILD =====================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(),
      drawer: _buildDrawer(),
      body: _buildBody(),
    );
  }

  // ===================== APPBAR =====================

  AppBar _buildAppBar() {
    return AppBar(
      title: const Text(
        'My Application',
        style: TextStyle(fontWeight: FontWeight.bold),
      ),
      backgroundColor: Colors.teal.shade100,
      centerTitle: true,
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 16.0),
          child: InkWell(
            onTap: _handleGoToProfile,
            customBorder: const CircleBorder(),
            child: Stack(
              alignment: Alignment.center,
              children: [
                const CircleAvatar(
                  radius: 18,
                  backgroundColor: Colors.teal,
                  child: Icon(Icons.person, color: Colors.white, size: 20),
                ),
                if (_isLoggedIn == false)
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: Container(
                      padding: const EdgeInsets.all(2),
                      decoration: const BoxDecoration(
                        color: Colors.orange,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.lock,
                        color: Colors.white,
                        size: 10,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ===================== DRAWER =====================

  Widget _buildDrawer() {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          // Header
          const DrawerHeader(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.teal, Colors.tealAccent],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                CircleAvatar(
                  backgroundColor: Colors.white,
                  child: Icon(Icons.person, color: Colors.teal),
                ),
                SizedBox(height: 10),
                Text(
                  'Menu Hệ Thống',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),

          // Trang chủ
          ListTile(
            leading: const Icon(Icons.home, color: Colors.teal),
            title: const Text('Trang chủ'),
            onTap: () => Navigator.pop(context),
          ),

          // Hồ sơ cá nhân
          ExpansionTile(
            leading: const Icon(Icons.info_outline, color: Colors.teal),
            title: const Text('Thông tin tác giả'),
            // Các thông tin hiện ra khi nhấn vào để mở rộng
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                alignment: Alignment.centerLeft,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    authorInfoItem("Họ và tên", "Trần Khánh"),
                    authorInfoItem("Mã sinh viên", "22T1020640"),
                    authorInfoItem("Lớp", "Công nghệ thông tin H"),
                    const SizedBox(height: 8),
                    // Nút để vẫn có thể đi tới trang Profile chi tiết như cũ nếu muốn
                    // TextButton.icon(
                    //   onPressed: () {
                    //     Navigator.pop(context); // Đóng Drawer
                    //     _handleGoToProfile(); // Gọi hàm lấy Profile từ API
                    //   },
                    //   icon: const Icon(Icons.person, size: 18),
                    //   label: const Text("Xem hồ sơ đầy đủ"),
                    // ),
                  ],
                ),
              ),
            ],
          ),

          // ---- MỤC MỚI: Sản phẩm ----
          ListTile(
            leading: const Icon(Icons.store_outlined, color: Colors.teal),
            title: const Text('Sản phẩm'),
            trailing: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.teal,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Text(
                '',
                style: TextStyle(color: Colors.white, fontSize: 10),
              ),
            ),
            onTap: () {
              Navigator.pop(context); // Đóng Drawer
              _handleGoToProducts(); // Mở ProductListScreen
            },
          ),

          const Divider(),

          // Đăng xuất
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text('Đăng xuất'),
            onTap: () {
              Navigator.pop(context);
              if (_isLoggedIn != true) {
                _showLoginDialog();
              } else {
                _confirmLogout();
              }
            },
          ),
        ],
      ),
    );
  }

  // ===================== BODY =====================

  Widget _buildBody() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.teal.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.dashboard_customize,
              size: 80,
              color: Colors.teal,
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'Chào mừng bạn trở lại!',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.teal,
            ),
          ),
          const SizedBox(height: 8),
          // const Text(
          //   'Nhấn vào Avatar để xem thông tin cá nhân',
          //   style: TextStyle(color: Colors.grey),
          // ),
          const SizedBox(height: 32),

          // Shortcut button vào Products
          OutlinedButton.icon(
            onPressed: _handleGoToProducts,
            icon: const Icon(Icons.store_outlined, color: Colors.teal),
            label: const Text(
              'Xem sản phẩm',
              style: TextStyle(color: Colors.teal),
            ),
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: Colors.teal),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),

          const SizedBox(height: 12),

          if (_isLoggedIn == false)
            ElevatedButton.icon(
              onPressed: _showLoginDialog,
              icon: const Icon(Icons.login),
              label: const Text('Đăng nhập ngay'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.teal,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
        ],
      ),
    );
  }

  // Hàm này dùng để tạo ra từng dòng thông tin (Họ tên, Mã SV...)
  Widget authorInfoItem(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "$label: ",
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.teal, // Đổi màu cho đồng bộ với app của bạn
            ),
          ),
          Expanded(
            child: Text(value, style: const TextStyle(color: Colors.black87)),
          ),
        ],
      ),
    );
  }
}
