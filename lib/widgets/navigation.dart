import 'package:flutter/material.dart';
import '../pages/accueil.dart';
import '../pages/menu.dart';
import '../pages/nutrition.dart';
import '../pages/recette.dart';
import '../pages/modification.dart';

class BottomNavigationWidget extends StatelessWidget {
  final String userId;
  final int currentIndex;

  const BottomNavigationWidget({
    super.key,
    required this.userId,
    required this.currentIndex,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Container(
          height: 70,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildNavItem(
                context,
                icon: Icons.home,
                label: 'Accueil',
                index: 0,
                onTap: () => _navigateToPage(context, 0),
              ),
              _buildNavItem(
                context,
                icon: Icons.restaurant_menu,
                label: 'Menu',
                index: 1,
                onTap: () => _navigateToPage(context, 1),
              ),
              _buildNavItem(
                context,
                icon: Icons.restaurant,
                label: 'Nutrition',
                index: 2,
                onTap: () => _navigateToPage(context, 2),
              ),
              _buildNavItem(
                context,
                icon: Icons.menu_book,
                label: 'Recette',
                index: 3,
                onTap: () => _navigateToPage(context, 3),
              ),
              _buildNavItem(
                context,
                icon: Icons.person,
                label: 'Modification',
                index: 4,
                onTap: () => _navigateToPage(context, 4),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(
    BuildContext context, {
    required IconData icon,
    required String label,
    required int index,
    required VoidCallback onTap,
  }) {
    final bool isActive = currentIndex == index;

    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            color: isActive ? Colors.indigoAccent : Colors.grey,
            size: 24,
          ),
          SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              color: isActive ? Colors.indigoAccent : Colors.grey,
              fontSize: 12,
              fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }

  void _navigateToPage(BuildContext context, int index) {
    if (index == currentIndex) return; // Ne pas naviguer si déjà sur la page

    Widget page;
    switch (index) {
      case 0:
        page = AccueilPage(userId: userId);
        break;
      case 1:
        page = MenuPage(userId: userId);
        break;
      case 2:
        page = NutritionPage(userId: userId);
        break;
      case 3:
        page = RecettePage(userId: userId);
        break;
      case 4:
        page = ModificationPage(userId: userId);
        break;
      default:
        return;
    }

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => page),
    );
  }
}
