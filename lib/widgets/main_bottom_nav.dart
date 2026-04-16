import 'package:flutter/material.dart';

class MainBottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const MainBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  static const primaryBlue = Color(0xff006FB8);

  Widget _buildIcon({required IconData icon, required bool isActive}) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: isActive ? primaryBlue.withOpacity(0.12) : Colors.transparent,
        shape: BoxShape.circle,
      ),
      child: Icon(
        icon,
        color: isActive ? primaryBlue : Colors.grey,
        size: isActive ? 26 : 24,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 8,
            offset: Offset(0, -2),
          ),
        ],
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(18),
          topRight: Radius.circular(18),
        ),
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(18),
          topRight: Radius.circular(18),
        ),
        child: BottomNavigationBar(
          backgroundColor: Colors.white,
          elevation: 0,
          type: BottomNavigationBarType.fixed,
          currentIndex: currentIndex,
          onTap: onTap,
          selectedItemColor: primaryBlue,
          unselectedItemColor: Colors.grey,
          selectedFontSize: 12,
          unselectedFontSize: 12,
          showUnselectedLabels: true,
          items: [
            BottomNavigationBarItem(
              label: "Home",
              icon: _buildIcon(
                icon: Icons.home_outlined,
                isActive: currentIndex == 0,
              ),
            ),
            BottomNavigationBarItem(
              label: "Info",
              icon: _buildIcon(
                icon: Icons.info_outline,
                isActive: currentIndex == 1,
              ),
            ),
            BottomNavigationBarItem(
              label: "Profil",
              icon: _buildIcon(
                icon: Icons.person_outline,
                isActive: currentIndex == 2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
