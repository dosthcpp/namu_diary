import 'package:flutter/material.dart';
class CustomBottomNavigationBar extends StatelessWidget {
  final int selectedIdx;
  final ValueChanged<int> onTap;
  const CustomBottomNavigationBar({super.key, required this.selectedIdx, required this.onTap});
  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      currentIndex: selectedIdx,
      onTap: onTap,
      type: BottomNavigationBarType.fixed,
      backgroundColor: Colors.green.shade900,
      selectedItemColor: Colors.white,
      unselectedItemColor: Colors.white54,
      items: const [
        BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
        BottomNavigationBarItem(icon: Icon(Icons.notifications), label: 'Alarm'),
        BottomNavigationBarItem(icon: Icon(Icons.chat), label: 'Chat'),
        BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
      ],
    );
  }
}
