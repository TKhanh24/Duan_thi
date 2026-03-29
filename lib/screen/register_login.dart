import 'package:flutter/material.dart';
import 'package:duan_thi/api/login_api.dart';
import 'package:duan_thi/screen/home.dart';
import 'package:duan_thi/screen/login.dart';

class RequireLoginLabel extends StatefulWidget {
  const RequireLoginLabel({super.key});

  @override
  State<RequireLoginLabel> createState() => _RequireLoginLabelState();
}

class _RequireLoginLabelState extends State<RequireLoginLabel> {
  bool? _isLoggedIn;

  @override
  void initState() {
    super.initState();
    _checkLoginStatus();
  }

  void _checkLoginStatus() async {
    bool loggedIn = await AuthService().isLoggedIn();
    setState(() {
      _isLoggedIn = loggedIn;
    });

    if (!loggedIn) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _showLoginDialog();
      });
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
          content: Row(
            children: [
              const Icon(Icons.lock_outline, color: Colors.grey),
              const SizedBox(width: 10),
              const Expanded(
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
                );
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
              onPressed: () {
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const HomePage()),
                  (route) => false,
                );
              },
              child: const Text('Hủy'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoggedIn == null || _isLoggedIn == true) {
      return const SizedBox();
    }

    return const SizedBox();
  }
}
