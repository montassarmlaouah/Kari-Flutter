import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import '../../models/register_data.dart';
import '../../services/auth_service.dart';
import '../buttom_nav.dart';
import '../login_page.dart';
import '../client/profil_client.dart';
import 'details_maison_page2.dart';

// Main HomePage for property owners
class HomeProprietaire extends StatefulWidget {
  final RegisterData? registerData;

  const HomeProprietaire({super.key, this.registerData});

  @override
  State<HomeProprietaire> createState() => _HomePageState();
}

class _HomePageState extends State<HomeProprietaire> {
  List maisons = [];
  bool isLoading = true;
  String filter = 'recent';
  Map<String, dynamic>? currentUser;
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    loadMaisons();
    loadCurrentUser();
  }

  void goToMaisonDetail(Map<dynamic, dynamic> maison) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => MaisonDetailPage2(
          maison: Map<String, dynamic>.from(maison),
        ),
      ),
    );
  }

  Future<void> loadCurrentUser() async {
    final user = await AuthService.getCurrentUser();
    if (!mounted) return;
    setState(() {
      currentUser = {'prenom': widget.registerData?.prenom ?? user?.prenom ?? 'U'};
    });
  }

  Future<void> loadMaisons() async {
    if (!mounted) return;
    setState(() => isLoading = true);

    try {
      final response = await http.get(
        Uri.parse('http://192.168.1.4/kari/api/maisons.php?filter=$filter'),
      );

      if (!mounted) return;
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          maisons = data['maisons'] ?? [];
          isLoading = false;
        });
      } else {
        throw Exception('Échec de chargement des maisons: ${response.statusCode}');
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        isLoading = false;
        maisons = [];
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur lors du chargement des maisons: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void logout() async {
    await AuthService.logout();
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const LoginPage()),
    );
  }

  void navigateToProfil() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ProfilPage()),
    );
  }

  void _onItemTapped(int index) {
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF46B3B7),
        title: const Text(
          'Kari',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Image.asset(
              'assets/logo.png',
              height: 35,
            ),
          ),
        ],
      ),
      body: maisons.isEmpty && !isLoading
          ? const WelcomeScreen()
          : Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildFilterChip('Récent', 'recent'),
                  const SizedBox(width: 8),
                  _buildFilterChip('Prix (croissant)', 'price_asc'),
                  const SizedBox(width: 8),
                  _buildFilterChip('Prix (décroissant)', 'price_desc'),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Action buttons - Style moderne avec des boutons arrondis
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildModernButton(
                    label: 'Ajouter',
                    icon: Icons.add,
                    color: const Color(0xFF46B3B7),
                    onPressed: () => Navigator.pushNamed(context, '/ajouter-maison'),
                  ),
                  const SizedBox(width: 12),
                  _buildModernButton(
                    label: 'Modifier',
                    icon: Icons.edit,
                    color: const Color(0xFFFF9800),
                    onPressed: () => Navigator.pushNamed(context, '/modifier-maison'),
                  ),
                  const SizedBox(width: 12),
                  _buildModernButton(
                    label: 'Supprimer',
                    icon: Icons.delete,
                    color: const Color(0xFFE53E3E),
                    onPressed: () => Navigator.pushNamed(context, '/supprimer-maison'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            isLoading
                ? const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF46B3B7)),
              ),
            )
                : Expanded(
              child: maisons.isEmpty
                  ? const Center(
                child: Text(
                  'Aucune maison trouvée pour ce filtre.',
                  style: TextStyle(fontSize: 16, color: Colors.grey),
                ),
              )
                  : GridView.builder(
                gridDelegate:
                const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 0.7,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                ),
                itemCount: maisons.length,
                itemBuilder: (context, index) {
                  final maison = maisons[index];
                  return GestureDetector(
                    onTap: () => goToMaisonDetail(maison),
                    child: MaisonCard(maison: maison),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: CustomBottomNav(
        selectedIndex: _selectedIndex,
        onItemTapped: _onItemTapped,
      ),
    );
  }

  // Widget pour créer des boutons modernes arrondis
  Widget _buildModernButton({
    required String label,
    required IconData icon,
    required Color color,
    required VoidCallback onPressed,
  }) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.3),
            spreadRadius: 0,
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ElevatedButton.icon(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(25),
          ),
          minimumSize: const Size(120, 48),
        ),
        icon: Icon(
          icon,
          size: 20,
          color: Colors.white,
        ),
        label: Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
      ),
    );
  }

  Widget _buildFilterChip(String label, String value) {
    return FilterChip(
      label: Text(label),
      selected: filter == value,
      selectedColor: const Color(0xFF46B3B7).withOpacity(0.2),
      checkmarkColor: const Color(0xFF46B3B7),
      labelStyle: TextStyle(
        color: filter == value ? const Color(0xFF46B3B7) : Colors.black87,
        fontWeight: filter == value ? FontWeight.bold : FontWeight.normal,
      ),
      onSelected: (_) {
        setState(() => filter = value);
        loadMaisons();
      },
    );
  }
}

class MaisonCard extends StatelessWidget {
  final Map<String, dynamic> maison;

  const MaisonCard({super.key, required this.maison});

  @override
  Widget build(BuildContext context) {
    final imageFileName = maison['image_principale'];
    final imageUrl = imageFileName != null
        ? 'http://192.168.1.4/kari/$imageFileName'
        : 'https://via.placeholder.com/150';

    final prix = maison['prix_par_nuit'] != null
        ? '${maison['prix_par_nuit']} TND / nuit'
        : 'Prix non dispo';

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 3,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
            child: Image.network(
              imageUrl,
              height: 120,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) =>
                  Container(
                    height: 120,
                    color: Colors.grey[200],
                    child: const Icon(Icons.broken_image, size: 50),
                  ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Text(
              maison['titre'] ?? 'Maison',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: Text(
              prix,
              style: const TextStyle(fontSize: 14, color: Colors.grey),
            ),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.home_outlined,
              size: 80,
              color: Color(0xFF46B3B7),
            ),
            const SizedBox(height: 20),
            const Text(
              'Bienvenue sur Kari !',
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Color(0xFF46B3B7)),
            ),
            const SizedBox(height: 10),
            const Text(
              'Commencez votre recherche pour trouver la maison de vos rêves.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
            const SizedBox(height: 40),
            ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF46B3B7),
                padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text(
                'Lancer la recherche',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }
}