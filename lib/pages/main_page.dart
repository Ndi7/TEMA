import 'package:flutter/material.dart';
import 'home_page.dart';
import 'info_page.dart';
import 'profile_page.dart';
import '../widgets/main_bottom_nav.dart';

class MainPage extends StatefulWidget {
  final int userId;
  final String userName;
  final String email;
  final String? phone;
  final String? address;

  const MainPage({
    super.key,
    required this.userId,
    required this.userName,
    required this.email,
    this.phone,
    this.address,
  });

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: [
          HomePage(
            userName: widget.userName,
            key: ValueKey(_currentIndex), // 🔥 PENTING
          ),
          const InfoPage(),
          ProfilePage(userId: widget.userId),
        ],
      ),
      bottomNavigationBar: MainBottomNav(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
      ),
    );
  }
}
