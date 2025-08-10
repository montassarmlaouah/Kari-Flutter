import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:kari/models/contact_message.dart';
import '../buttom_nav.dart'; // Make sure this path is correct

class ContactListScreen extends StatefulWidget {
  final String apiUrl;

  const ContactListScreen({
    super.key,
    required this.apiUrl,
  });

  @override
  State<ContactListScreen> createState() => _ContactListScreenState();
}

class _ContactListScreenState extends State<ContactListScreen> {
  List<ContactMessage> _contacts = [];
  bool _isLoading = true;
  String? _errorMessage;
  int _currentPage = 1;
  final int _itemsPerPage = 10;
  int _selectedIndex = 2; // Assuming 2 is the index for this screen in your BottomNav

  @override
  void initState() {
    super.initState();
    _loadContacts();
  }

  Future<void> _loadContacts() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final response = await http.get(
        Uri.parse('${widget.apiUrl}?action=list'),
        headers: {'Accept': 'application/json'},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true) {
          setState(() {
            _contacts = (data['contacts'] as List)
                .map((contact) => ContactMessage.fromJson(contact))
                .toList();
          });
        } else {
          throw Exception(data['message'] ?? 'Failed to load contacts');
        }
      } else {
        throw Exception('HTTP error ${response.statusCode}');
      }
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _markAsRead(int contactId) async {
    try {
      final response = await http.post(
        Uri.parse('${widget.apiUrl}?action=mark_read&id=$contactId'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true) {
          setState(() {
            _contacts = _contacts.map((contact) {
              if (contact.id == contactId) {
                return contact.copyWith(statut: 'lu');
              }
              return contact;
            }).toList();
          });
        } else {
          throw Exception(data['message'] ?? 'Failed to mark as read');
        }
      } else {
        throw Exception('HTTP error ${response.statusCode}');
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur: ${e.toString()}')),
      );
    }
  }

  Future<void> _deleteContact(int contactId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmer la suppression'),
        content: const Text('Voulez-vous vraiment supprimer ce message ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Supprimer', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      final response = await http.delete(
        Uri.parse('${widget.apiUrl}?action=delete&id=$contactId'),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true) {
          setState(() {
            _contacts.removeWhere((contact) => contact.id == contactId);
          });
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Message supprimé avec succès')),
          );
        } else {
          throw Exception(data['message'] ?? 'Failed to delete');
        }
      } else {
        throw Exception('HTTP error ${response.statusCode}');
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur: ${e.toString()}')),
      );
    }
  }

  void _showContactDetails(ContactMessage contact) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(contact.fullName),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildDetailRow('Email', contact.email),
              if (contact.telephone != null)
                _buildDetailRow('Téléphone', contact.telephone!),
              _buildDetailRow('Sujet', contact.sujet),
              const SizedBox(height: 16),
              const Text('Message:',
                  style: TextStyle(fontWeight: FontWeight.bold)),
              Text(contact.message),
              const SizedBox(height: 16),
              _buildDetailRow('Date', contact.formattedDate),
              _buildDetailRow('Statut', contact.statut ?? 'nouveau'),
            ],
          ),
        ),
        actions: [
          if ((contact.statut ?? 'nouveau').toLowerCase() == 'nouveau')
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                _markAsRead(contact.id!);
              },
              child: const Text('Marquer comme lu'),
            ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Fermer'),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(String? status) {
    switch (status?.toLowerCase()) {
      case 'nouveau':
      case 'new':
        return Colors.red;
      case 'lu':
      case 'read':
        return Colors.blue; // You can change this to a lighter turquoise or green if desired
      case 'repondu':
      case 'replied':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  String _getStatusDisplayName(String? status) {
    switch (status?.toLowerCase()) {
      case 'nouveau':
      case 'new':
        return 'Nouveau';
      case 'lu':
      case 'read':
        return 'Lu';
      case 'repondu':
      case 'replied':
        return 'Répondu';
      default:
        return status ?? 'Nouveau';
    }
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
                '$label:', style: const TextStyle(fontWeight: FontWeight.bold)),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  void _onItemTapped(int index) {
    setState(() => _selectedIndex = index);
    // Add navigation logic here based on index if your CustomBottomNav doesn't handle it
  }

  @override
  Widget build(BuildContext context) {
    final displayedContacts = _contacts
        .skip((_currentPage - 1) * _itemsPerPage)
        .take(_itemsPerPage)
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Messages de Contact'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadContacts,
            // color: Theme.of(context).appBarTheme.foregroundColor, // Inherits from theme
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null
          ? Center(child: Text(_errorMessage!))
          : _contacts.isEmpty
          ? const Center(child: Text('Aucun message trouvé'))
          : Column(
        children: [
          Expanded(
            child: ListView.builder(
              itemCount: displayedContacts.length,
              itemBuilder: (context, index) {
                final contact = displayedContacts[index];
                final status = contact.statut ?? 'nouveau';
                final statusColor = _getStatusColor(status);

                return Card(
                  // Card properties set in ThemeData
                  child: ListTile(
                    title: Text(contact.fullName, style: TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text(contact.sujet, style: TextStyle(color: Colors.grey[700])),
                    trailing: Chip(
                      label: Text(_getStatusDisplayName(status)),
                      backgroundColor: statusColor.withOpacity(0.2),
                      labelStyle: TextStyle(color: statusColor),
                    ),
                    onTap: () => _showContactDetails(contact),
                    leading: CircleAvatar(
                      backgroundColor: statusColor.withOpacity(0.8),
                      child: Text(
                        contact.fullName.isNotEmpty ? contact.fullName[0].toUpperCase() : '',
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          if (_contacts.length > _itemsPerPage)
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    icon: const Icon(Icons.chevron_left),
                    onPressed: _currentPage > 1
                        ? () => setState(() => _currentPage--)
                        : null,
                    color: Theme.of(context).primaryColor, // Use theme primary color
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: Text(
                      'Page $_currentPage / ${(_contacts.length / _itemsPerPage).ceil()}',
                      style: TextStyle(fontSize: 16, color: Colors.grey[700]),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.chevron_right),
                    onPressed: _currentPage <
                        (_contacts.length / _itemsPerPage).ceil()
                        ? () => setState(() => _currentPage++)
                        : null,
                    color: Theme.of(context).primaryColor, // Use theme primary color
                  ),
                ],
              ),
            ),
        ],
      ),
      bottomNavigationBar: CustomBottomNav(
        selectedIndex: _selectedIndex,
        onItemTapped: _onItemTapped,
      ),
    );
  }
}