import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:roti_q/constants/app_colors.dart';
import 'package:roti_q/pages/menu_page.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  late final List<Widget> _pages;
  late final PageController _pageController;
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _pages = [
      const MenuPage(),
      const Placeholder(),
      const Placeholder(),
    ];
    _pageController = PageController();
    _currentIndex = 0;
  }

  void _animateToPage(int index) {
    if (index >= 0 && index < _pages.length) {
      _pageController.animateToPage(
        index,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    _pages.clear();
    _currentIndex = 0;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PageView.builder(
        controller: _pageController,
        itemCount: _pages.length,
        itemBuilder: (context, index) => _pages[index],
        onPageChanged: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
          _pageController.jumpToPage(index);
        },
        type: BottomNavigationBarType.fixed,
        backgroundColor: AppColors.white,
        selectedFontSize: 14.0,
        unselectedFontSize: 14.0,
        selectedItemColor: AppColors.brown,
        unselectedItemColor: AppColors.grey,
        items: [
          BottomNavigationBarItem(
            icon: SvgPicture.asset(
              _currentIndex == 0
                  ? 'assets/icons/home_active_icon.svg'
                  : 'assets/icons/home_inactive_icon.svg',
              width: 35.0,
            ),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: SvgPicture.asset(
              _currentIndex == 1
                  ? 'assets/icons/invoice_active_icon.svg'
                  : 'assets/icons/invoice_inactive_icon.svg',
              width: 35.0,
            ),
            label: 'Orders',
          ),
          BottomNavigationBarItem(
            icon: SvgPicture.asset(
              _currentIndex == 2
                  ? 'assets/icons/profile_active_icon.svg'
                  : 'assets/icons/profile_inactive_icon.svg',
              width: 35.0,
            ),
            label: 'About Us',
          ),
        ],
      ),
    );
  }
}
