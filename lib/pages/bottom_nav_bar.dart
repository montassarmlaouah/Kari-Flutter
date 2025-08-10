import 'package:flutter/material.dart';

class CustomBottomNavBar extends StatelessWidget {
  final int selectedIndex;
  final Function(int) onItemTapped;

  const CustomBottomNavBar({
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
                ? 'assets/contactbleu.png'
                : 'assets/contact.png',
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
            '/home-Client',
                (route) => false
        );
        break;
      case 1: // Réservations
        Navigator.pushNamedAndRemoveUntil(
            context,
            '/mes-reservations',
                (route) => false
        );
        break;
      case 2: // Contact
        Navigator.pushNamedAndRemoveUntil(
            context,
            '/contact',
                (route) => false
        );
        break;
      case 3: // Profil
        Navigator.pushNamedAndRemoveUntil(
            context,
            '/profil',
                (route) => false
        );
        break;
    }
  }
}