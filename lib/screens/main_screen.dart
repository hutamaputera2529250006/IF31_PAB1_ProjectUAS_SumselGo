import 'package:flutter/material.dart';

import 'package:if31_pab1_projectuas_sumselgo/screens/favorite_screen.dart';
import 'package:if31_pab1_projectuas_sumselgo/screens/home_screen.dart';
import 'package:if31_pab1_projectuas_sumselgo/screens/profile_screen.dart';
import 'package:if31_pab1_projectuas_sumselgo/screens/search_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key, this.initialIndex = 0});

  final int initialIndex;

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  // TODO: 1. Variabel indeks tab yang sedang aktif.
  late int _currentIndex = widget.initialIndex;

  // TODO: 2. Daftar layar untuk setiap tab.
  late final List<Widget> _children = <Widget>[
    HomeScreen(onSearchTap: () => _onTabTapped(1)),
    const SearchScreen(),
    const FavoriteScreen(),
    ProfileScreen(onFavoriteTap: () => _onTabTapped(2)),
  ];

  void _onTabTapped(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // TODO: 3. Isi layar mengikuti tab yang aktif.
      body: _children[_currentIndex],
      // TODO: 4. Navigasi bawah dengan 4 menu.
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: _onTabTapped,
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.search), label: 'Cari'),
          BottomNavigationBarItem(
            icon: Icon(Icons.favorite_border),
            activeIcon: Icon(Icons.favorite),
            label: 'Favorit',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}