import 'package:flutter/material.dart';

class CustomBottomNav extends StatelessWidget {
  final int selectedIndex;
  final Function(int) onItemTapped;

  const CustomBottomNav({
    super.key,
    required this.selectedIndex,
    required this.onItemTapped,
  });

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      currentIndex: selectedIndex,
      onTap: (index) {
        onItemTapped(index);
        _navigateToPage(context, index);
      },
      type: BottomNavigationBarType.fixed,
      selectedItemColor: const Color(0xFF46B3B7),
      unselectedItemColor: Colors.grey,
      items: [
        BottomNavigationBarItem(
          icon: Image.asset(
            selectedIndex == 0
                ? 'assets/accueilbleu.png' // Selected (blue)
                : 'assets/accuiel.png',     // Unselected
            height: 24,
          ),
          label: 'Accueil',
        ),
        BottomNavigationBarItem(
          icon: Image.asset(
            selectedIndex == 1
                ? 'assets/reservationsbleu.png'
                : 'assets/reservations.png',
            height: 24,
          ),
          label: 'Réservations',
        ),
        BottomNavigationBarItem(
          icon: Image.asset(
            selectedIndex == 2
                ? 'assets/statistiquebleu.png'
                : 'assets/statistique.png',
            height: 24,
          ),
          label: 'Contact',
        ),
        BottomNavigationBarItem(
          icon: Image.asset(
            selectedIndex == 3
                ? 'assets/profilbleu.png'
                : 'assets/profil.png',
            height: 24,
          ),
          label: 'Profil',
        ),
      ],
    );
  }

  void _navigateToPage(BuildContext context, int index) {
    switch (index) {
      case 0: // Accueil
        Navigator.pushNamedAndRemoveUntil(
            context,
            '/home_owner',
                (route) => false
        );
        break;
      case 1: // Réservations
        Navigator.pushNamedAndRemoveUntil(
            context,
            '/liste-reservations',
                (route) => false
        );
        break;
      case 2:
        Navigator.pushNamedAndRemoveUntil(
            context,
            '/stastique',
                (route) => false
        );
        break;
      case 3:
        Navigator.pushNamedAndRemoveUntil(
            context,
            '/profil2',
                (route) => false
        );
        break;
    }
  }
}