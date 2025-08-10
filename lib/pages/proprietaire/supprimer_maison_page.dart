import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import '../buttom_nav.dart'; // Make sure this import is correct

class SupprimerMaisonPage extends StatefulWidget {
  @override
  _SupprimerMaisonPageState createState() => _SupprimerMaisonPageState();
}

class _SupprimerMaisonPageState extends State<SupprimerMaisonPage> {
  List<Map<String, dynamic>> _maisons = [];
  bool _isLoading = true;
  Set<int> _selectedMaisons = {};
  bool _isDeleting = false;
  int _selectedIndex = 0; // You need this state variable for the bottom nav

  @override
  void initState() {
    super.initState();
    _loadMaisons();
  }

  Future<void> _loadMaisons() async {
    try {
      final response = await http.get(
        Uri.parse('http://192.168.1.4/kari/api/maisons.php'),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          _maisons = List<Map<String, dynamic>>.from(data['maisons'] ?? []);
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur lors du chargement: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _supprimerMaison(int id) async {
    try {
      final response = await http.delete(
        Uri.parse('http://192.168.1.4/kari/api/maisons.php?id=$id'),
      );

      final data = json.decode(response.body);

      if (data['success']) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(data['message'] ?? 'Maison supprimée avec succès!'),
            backgroundColor: Colors.green,
          ),
        );
        _loadMaisons();
      } else {
        throw Exception(data['message'] ?? 'Erreur lors de la suppression');
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _supprimerMaisonsSelectionnees() async {
    if (_selectedMaisons.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Veuillez sélectionner au moins une maison à supprimer'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    // Confirmation
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Confirmer la suppression'),
          content: Text(
            'Êtes-vous sûr de vouloir supprimer ${_selectedMaisons.length} maison(s) ? Cette action est irréversible.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Annuler'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(true),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              child: const Text('Supprimer'),
            ),
          ],
        );
      },
    );

    if (confirm != true) return;

    setState(() {
      _isDeleting = true;
    });

    try {
      int successCount = 0;
      int errorCount = 0;

      for (int id in _selectedMaisons) {
        try {
          final response = await http.delete(
            Uri.parse('http://192.168.1.4/kari/api/maisons.php?id=$id'),
          );

          final data = json.decode(response.body);

          if (data['success']) {
            successCount++;
          } else {
            errorCount++;
          }
        } catch (e) {
          errorCount++;
        }
      }

      String message;
      Color backgroundColor;

      if (errorCount == 0) {
        message = '$successCount maison(s) supprimée(s) avec succès!';
        backgroundColor = Colors.green;
      } else if (successCount == 0) {
        message = 'Erreur lors de la suppression de toutes les maisons';
        backgroundColor = Colors.red;
      } else {
        message = '$successCount maison(s) supprimée(s), $errorCount erreur(s)';
        backgroundColor = Colors.orange;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: backgroundColor,
        ),
      );

      setState(() {
        _selectedMaisons.clear();
      });

      _loadMaisons();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() {
        _isDeleting = false;
      });
    }
  }

  void _confirmerSuppressionUnique(Map<String, dynamic> maison) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Confirmer la suppression'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Êtes-vous sûr de vouloir supprimer cette maison ?'),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      maison['titre'] ?? 'Maison',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(maison['ville'] ?? ''),
                    Text('${maison['prix_par_nuit'] ?? 0} TND / nuit'),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Cette action est irréversible.',
                style: TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Annuler'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                _supprimerMaison(maison['id']);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              child: const Text('Supprimer'),
            ),
          ],
        );
      },
    );
  }

  void _onItemTapped(int index) {
    setState(() => _selectedIndex = index);
    // You may also want to add navigation logic here
    // e.g., if (index == 0) { Navigator.pushReplacementNamed(context, '/home'); }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Supprimer des maisons'),
        backgroundColor: const Color(0xFF46B3B7),
        foregroundColor: Colors.white,
        actions: [
          if (_selectedMaisons.isNotEmpty)
            IconButton(
              onPressed: _isDeleting ? null : _supprimerMaisonsSelectionnees,
              icon: _isDeleting
                  ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
                  : const Icon(Icons.delete),
              tooltip: 'Supprimer les maisons sélectionnées',
            ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _buildMaisonsList(),
      floatingActionButton: _selectedMaisons.isNotEmpty
          ? FloatingActionButton.extended(
        onPressed: _isDeleting ? null : _supprimerMaisonsSelectionnees,
        backgroundColor: Colors.red,
        foregroundColor: Colors.white,
        icon: _isDeleting
            ? const SizedBox(
          width: 20,
          height: 20,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
          ),
        )
            : const Icon(Icons.delete),
        label: Text('Supprimer (${_selectedMaisons.length})'),
      )
          : null,
      bottomNavigationBar: CustomBottomNav(
        selectedIndex: _selectedIndex,
        onItemTapped: _onItemTapped,
      ),
    );
  }

  Widget _buildMaisonsList() {
    if (_maisons.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.home_outlined,
              size: 80,
              color: Colors.grey,
            ),
            SizedBox(height: 16),
            Text(
              'Aucune maison trouvée',
              style: TextStyle(fontSize: 18, color: Colors.grey),
            ),
            SizedBox(height: 8),
            Text(
              'Ajoutez des maisons pour pouvoir les supprimer',
              style: TextStyle(fontSize: 14, color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        // En-tête avec instructions
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16.0),
          color: Colors.red[50],
          child: Row(
            children: [
              const Icon(Icons.warning, color: Colors.red),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Suppression de maisons',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.red,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Sélectionnez les maisons à supprimer. Cette action est irréversible.',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.red[700],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        // Liste des maisons
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(16.0),
            itemCount: _maisons.length,
            itemBuilder: (context, index) {
              final maison = _maisons[index];
              final maisonId = maison['id'];
              final isSelected = _selectedMaisons.contains(maisonId);
              final imageUrl = maison['image_principale'] != null
                  ? 'http://192.168.1.4/kari/${maison['image_principale']}'
                  : null;

              return Card(
                margin: const EdgeInsets.only(bottom: 12.0),
                color: isSelected ? Colors.red[50] : null,
                child: ListTile(
                  leading: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Checkbox(
                        value: isSelected,
                        onChanged: (bool? value) {
                          setState(() {
                            if (value == true) {
                              _selectedMaisons.add(maisonId);
                            } else {
                              _selectedMaisons.remove(maisonId);
                            }
                          });
                        },
                        activeColor: Colors.red,
                      ),
                      const SizedBox(width: 8),
                      imageUrl != null
                          ? ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.network(
                          imageUrl,
                          width: 50,
                          height: 50,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              Container(
                                width: 50,
                                height: 50,
                                color: Colors.grey[200],
                                child: const Icon(Icons.broken_image),
                              ),
                        ),
                      )
                          : Container(
                        width: 50,
                        height: 50,
                        color: Colors.grey[200],
                        child: const Icon(Icons.home),
                      ),
                    ],
                  ),
                  title: Text(
                    maison['titre'] ?? 'Maison',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: isSelected ? Colors.red[700] : null,
                    ),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(maison['ville'] ?? ''),
                      Text(
                        '${maison['prix_par_nuit'] ?? 0} TND / nuit',
                        style: TextStyle(
                          color: isSelected ? Colors.red[600] : const Color(0xFF46B3B7),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  trailing: IconButton(
                    onPressed: () => _confirmerSuppressionUnique(maison),
                    icon: const Icon(Icons.delete_forever, color: Colors.red),
                    tooltip: 'Supprimer cette maison',
                  ),
                  onTap: () {
                    setState(() {
                      if (isSelected) {
                        _selectedMaisons.remove(maisonId);
                      } else {
                        _selectedMaisons.add(maisonId);
                      }
                    });
                  },
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}