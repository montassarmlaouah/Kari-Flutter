import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import '../../models/register_data.dart';
import '../../services/auth_service.dart';
import '../bottom_nav_bar.dart'; // Make sure this path is correct
import '../login_page.dart';
import './profil_client.dart' hide CustomBottomNavBar;
import 'details_maison_page.dart';

// --- HomePage Widget ---
class HomePage extends StatefulWidget {
  // Make registerData nullable and optional
  final RegisterData? registerData;

  const HomePage({super.key, this.registerData});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List maisons = [];

  bool isLoading = true;
  String filter = 'recent';
  Map<String, dynamic>? currentUser;
  int _selectedIndex = 0; // Index for bottom navigation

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
        builder: (_) => MaisonDetailPage(
          // Ensure maison is passed as Map<String, dynamic>
          maison: Map<String, dynamic>.from(maison),
        ),
      ),
    );
  }

  Future<void> loadCurrentUser() async {
    final user = await AuthService.getCurrentUser();
    if (!mounted) return; // Check if the widget is still mounted
    setState(() {
      // Use widget.registerData if it's not null, otherwise fall back to 'user'
      currentUser = {'prenom': widget.registerData?.prenom ?? user?.prenom ?? 'U'};
    });
  }

  Future<void> loadMaisons() async {
    if (!mounted) return; // Check if the widget is still mounted
    setState(() => isLoading = true);

    try {
      final response = await http.get(
        // --- CHANGE HERE (Already done in previous iteration): from get_maisons.php to maisons.php ---
        Uri.parse('http://192.168.1.4/kari/api/maisons.php?filter=$filter'),
      );

      if (!mounted) return; // Check again after async call
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          maisons = data['maisons'] ?? []; // Extract from 'maisons' key
          isLoading = false;
        });
        // You might want to add a debugPrint here to see the actual image_principale value
        // if (maisons.isNotEmpty) {
        //   debugPrint('First Maison Image path from API: ${maisons[0]['image_principale']}');
        // }
      } else {
        throw Exception('Échec de chargement des maisons: ${response.statusCode}');
      }
    } catch (e) {
      if (!mounted) return; // Check again after async call
      setState(() {
        isLoading = false;
        maisons = []; // Clear on error
      });
      debugPrint('Erreur lors du chargement des maisons: $e');
      // Optionally show a SnackBar or AlertDialog to the user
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
    // The actual navigation will be handled by CustomBottomNavBar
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
              'assets/logo.png', // Path to your logo image
              height: 35, // Adjusted height for better fit
            ),
          ),
        ],
      ),
      // --- BODY CONTENT ---
      body: maisons.isEmpty && !isLoading // Show welcome only if no houses AND not loading
          ? const WelcomeScreen()
          : Padding(
        padding: const EdgeInsets.all(16.0), // Consistent padding
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start, // Align filter chips to start
          children: [
            // Filter Chips Section
            SingleChildScrollView( // Allow horizontal scrolling for filters if many
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  const Text(
                    'Filtrer par:',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(width: 10),
                  _buildFilterChip('Populaire', 'popular'),
                  const SizedBox(width: 10),
                  _buildFilterChip('Moins cher', 'price'),
                  const SizedBox(width: 10),
                  _buildFilterChip('Récentes', 'recent'),
                ],
              ),
            ),
            const SizedBox(height: 20),
            // Loading Indicator or House Grid
            isLoading
                ? const Center(
              child: Padding(
                padding: EdgeInsets.all(20.0),
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF46B3B7)),
                ),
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
                  childAspectRatio: 0.7, // Adjusted for better card fit
                  crossAxisSpacing: 16, // Increased spacing
                  mainAxisSpacing: 16, // Increased spacing
                ),
                itemCount: maisons.length,
                itemBuilder: (context, index) {
                  final maison = maisons[index];
                  return GestureDetector(
                    onTap: () => goToMaisonDetail(maison),
                    child: MaisonCard(maison: maison), // Use a dedicated widget for cleaner code
                  );
                },
              ),
            ),
          ],
        ),
      ),
      // --- BOTTOM NAVIGATION BAR ---
      bottomNavigationBar: CustomBottomNavBar(
        selectedIndex: _selectedIndex,
        onItemTapped: _onItemTapped,
      ),
    );
  }

  // Helper method to build filter chips
  Widget _buildFilterChip(String label, String value) {
    return FilterChip(
      label: Text(label),
      selected: filter == value,
      selectedColor: const Color(0xFF46B3B7).withOpacity(0.2), // Light highlight
      checkmarkColor: const Color(0xFF46B3B7), // Checkmark color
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

// --- Dedicated Widget for Maison Card for better reusability and readability ---
class MaisonCard extends StatelessWidget {
  final Map<String, dynamic> maison;

  const MaisonCard({Key? key, required this.maison}) : super(key: key);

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
              height: 120, // 🔽 Réduit pour éviter le débordement
              width: double.infinity,
              fit: BoxFit.cover,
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
          const SizedBox(height: 8), // 🔽 espace final
        ],
      ),
    );
  }
}


// --- WelcomeScreen ---
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Center( // Center the content on the screen
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const Icon(
              Icons.home_outlined,
              size: 80,
              color: Color(0xFF46B3B7),
            ),
            const SizedBox(height: 20),
            const Text(
              'Bienvenue sur Kari !',
              textAlign: TextAlign.center,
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
              onPressed: () {
                // You might want to automatically load 'recent' filter or open a search bar here
                // For example, trigger a default search or navigate to a search page
                // Note: To trigger a search in the parent HomePage, you would need
                // to use a callback or a state management solution (e.g., Provider, Riverpod).
                // For simplicity here, we'll just print a message.
                debugPrint('Lancer la recherche button pressed');
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF46B3B7),
                foregroundColor: Colors.white, // Text color
                padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text(
                'Lancer la recherche',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}