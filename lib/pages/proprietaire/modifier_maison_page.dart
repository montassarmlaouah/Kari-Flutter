import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:io';
import 'package:image_picker/image_picker.dart';

import '../buttom_nav.dart';

class ModifierMaisonPage extends StatefulWidget {
  @override
  _ModifierMaisonPageState createState() => _ModifierMaisonPageState();
}

class _ModifierMaisonPageState extends State<ModifierMaisonPage> {
  List<Map<String, dynamic>> _maisons = [];
  Map<String, dynamic>? _selectedMaison;
  bool _isLoading = true;
  bool _isEditing = false;
  bool _isSubmitting = false;

  final _formKey = GlobalKey<FormState>();
  final ImagePicker _picker = ImagePicker();

  // Controllers pour les champs de texte
  final TextEditingController _titreController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _prixController = TextEditingController();
  final TextEditingController _adresseController = TextEditingController();
  final TextEditingController _villeController = TextEditingController();
  final TextEditingController _codePostalController = TextEditingController();
  final TextEditingController _superficieController = TextEditingController();

  // Variables pour les sélections
  String _typeLogement = 'Appartement';
  int _nombreChambres = 1;
  int _nombreLits = 1;
  int _nombreSallesBain = 1;
  int _capaciteMax = 2;

  // Variables pour les équipements
  bool _wifi = false;
  bool _parking = false;
  bool _piscine = false;
  bool _climatisation = false;
  bool _chauffage = false;
  bool _cuisine = false;
  bool _machineLaver = false;
  bool _laveVaisselle = false;
  bool _television = false;
  bool _balcon = false;
  bool _jardin = false;
  bool _animauxAutorises = false;
  bool _fumeurAutorise = false;
  bool _accesHandicapes = false;

  // Images
  File? _imagePrincipale;
  List<File> _imagesSecondaires = [];
  String? _existingImagePrincipale;
  List<String> _existingImagesSecondaires = [];
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _loadMaisons();
  }

  @override
  void dispose() {
    _titreController.dispose();
    _descriptionController.dispose();
    _prixController.dispose();
    _adresseController.dispose();
    _villeController.dispose();
    _codePostalController.dispose();
    _superficieController.dispose();
    super.dispose();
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

  Future<void> _loadMaisonData(int id) async {
    try {
      final response = await http.get(
        Uri.parse('http://192.168.1.4/kari/api/maisons.php?id=$id'),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] && data['maison'] != null) {
          final maison = data['maison'];

          // Remplir les controllers
          _titreController.text = maison['titre'] ?? '';
          _descriptionController.text = maison['description'] ?? '';
          _prixController.text = maison['prix_par_nuit']?.toString() ?? '';
          _adresseController.text = maison['adresse'] ?? '';
          _villeController.text = maison['ville'] ?? '';
          _codePostalController.text = maison['code_postal'] ?? '';
          _superficieController.text = maison['superficie']?.toString() ?? '';

          setState(() {
            _selectedMaison = maison;
            _typeLogement = maison['type_logement'] ?? 'Appartement';
            _nombreChambres = int.tryParse(maison['nombre_chambres']?.toString() ?? '1') ?? 1;
            _nombreLits = int.tryParse(maison['nombre_lits']?.toString() ?? '1') ?? 1;
            _nombreSallesBain = int.tryParse(maison['nombre_salles_bain']?.toString() ?? '1') ?? 1;
            _capaciteMax = int.tryParse(maison['capacite_max']?.toString() ?? '2') ?? 2;

            // Équipements
            _wifi = maison['wifi'] == 1;
            _parking = maison['parking'] == 1;
            _piscine = maison['piscine'] == 1;
            _climatisation = maison['climatisation'] == 1;
            _chauffage = maison['chauffage'] == 1;
            _cuisine = maison['cuisine'] == 1;
            _machineLaver = maison['machine_laver'] == 1;
            _laveVaisselle = maison['lave_vaisselle'] == 1;
            _television = maison['television'] == 1;
            _balcon = maison['balcon'] == 1;
            _jardin = maison['jardin'] == 1;
            _animauxAutorises = maison['animaux_autorises'] == 1;
            _fumeurAutorise = maison['fumeur_autorise'] == 1;
            _accesHandicapes = maison['acces_handicapes'] == 1;

            // Images existantes
            _existingImagePrincipale = maison['image_principale'];
            _existingImagesSecondaires = [];
            if (maison['images'] != null) {
              try {
                final images = json.decode(maison['images']);
                if (images is List) {
                  _existingImagesSecondaires = List<String>.from(images);
                }
              } catch (e) {
                print('Erreur parsing images: $e');
              }
            }

            _isEditing = true;
          });
        }
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur lors du chargement: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _selectMaison(Map<String, dynamic> maison) {
    _loadMaisonData(maison['id']);
  }

  Future<void> _pickImagePrincipale() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() {
        _imagePrincipale = File(image.path);
      });
    }
  }

  Future<void> _pickImagesSecondaires() async {
    final List<XFile>? images = await _picker.pickMultiImage();
    if (images != null) {
      setState(() {
        _imagesSecondaires = images.map((image) => File(image.path)).toList();
      });
    }
  }
  void _onItemTapped(int index) {
    setState(() => _selectedIndex = index);
  }

  Future<void> _modifierMaison() async {
    if (!_formKey.currentState!.validate() || _selectedMaison == null) {
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      var request = http.MultipartRequest(
        'POST',
        Uri.parse('http://192.168.1.4/kari/api/maisons.php?id=${_selectedMaison!['id']}'),
      );

      request.fields['_method'] = 'PUT';
      request.fields['id'] = _selectedMaison!['id'].toString();
      request.fields['titre'] = _titreController.text;
      request.fields['description'] = _descriptionController.text;
      request.fields['prix_par_nuit'] = _prixController.text;
      request.fields['type_logement'] = _typeLogement;
      request.fields['adresse'] = _adresseController.text;
      request.fields['ville'] = _villeController.text;
      request.fields['code_postal'] = _codePostalController.text;
      request.fields['nombre_chambres'] = _nombreChambres.toString();
      request.fields['nombre_lits'] = _nombreLits.toString();
      request.fields['nombre_salles_bain'] = _nombreSallesBain.toString();
      request.fields['capacite_max'] = _capaciteMax.toString();
      request.fields['superficie'] = _superficieController.text;

      // Équipements
      request.fields['wifi'] = _wifi ? '1' : '0';
      request.fields['parking'] = _parking ? '1' : '0';
      request.fields['piscine'] = _piscine ? '1' : '0';
      request.fields['climatisation'] = _climatisation ? '1' : '0';
      request.fields['chauffage'] = _chauffage ? '1' : '0';
      request.fields['cuisine'] = _cuisine ? '1' : '0';
      request.fields['machine_laver'] = _machineLaver ? '1' : '0';
      request.fields['lave_vaisselle'] = _laveVaisselle ? '1' : '0';
      request.fields['television'] = _television ? '1' : '0';
      request.fields['balcon'] = _balcon ? '1' : '0';
      request.fields['jardin'] = _jardin ? '1' : '0';
      request.fields['animaux_autorises'] = _animauxAutorises ? '1' : '0';
      request.fields['fumeur_autorise'] = _fumeurAutorise ? '1' : '0';
      request.fields['acces_handicapes'] = _accesHandicapes ? '1' : '0';

      // Images
      if (_imagePrincipale != null) {
        request.files.add(await http.MultipartFile.fromPath(
          'image_principale',
          _imagePrincipale!.path,
        ));
      }

      for (int i = 0; i < _imagesSecondaires.length; i++) {
        request.files.add(await http.MultipartFile.fromPath(
          'images_secondaires[]',
          _imagesSecondaires[i].path,
        ));
      }

      final response = await request.send();
      final responseData = await response.stream.bytesToString();
      final data = json.decode(responseData);

      if (data['success']) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(data['message'] ?? 'Maison modifiée avec succès!'),
            backgroundColor: Colors.green,
          ),
        );
        setState(() {
          _isEditing = false;
          _selectedMaison = null;
          _imagePrincipale = null;
          _imagesSecondaires.clear();
        });
        _loadMaisons();
      } else {
        throw Exception(data['message'] ?? 'Erreur lors de la modification');
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() {
        _isSubmitting = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Modifier la maison' : 'Sélectionner une maison'),
        backgroundColor: const Color(0xFF46B3B7),
        foregroundColor: Colors.white,
        actions: _isEditing
            ? [
          IconButton(
            onPressed: () {
              setState(() {
                _isEditing = false;
                _selectedMaison = null;
                _imagePrincipale = null;
                _imagesSecondaires.clear();
              });
            },
            icon: const Icon(Icons.close),
          ),
        ]
            : null,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _isEditing
          ? _buildEditForm()
          : _buildMaisonsList(),
      bottomNavigationBar: CustomBottomNav(
        selectedIndex: _selectedIndex,
        onItemTapped: _onItemTapped,
      ),
    );
  }

  Widget _buildMaisonsList() {
    if (_maisons.isEmpty) {
      return const Center(
        child: Text(
          'Aucune maison trouvée',
          style: TextStyle(fontSize: 16, color: Colors.grey),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16.0),
      itemCount: _maisons.length,
      itemBuilder: (context, index) {
        final maison = _maisons[index];
        final imageUrl = maison['image_principale'] != null
            ? 'http://192.168.1.4/kari/${maison['image_principale']}'

            : null;

        return Card(
          margin: const EdgeInsets.only(bottom: 16.0),
          child: ListTile(
            leading: imageUrl != null
                ? ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.network(
                imageUrl,
                width: 60,
                height: 60,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) =>
                    Container(
                      width: 60,
                      height: 60,
                      color: Colors.grey[200],
                      child: const Icon(Icons.broken_image),
                    ),
              ),
            )
                : Container(
              width: 60,
              height: 60,
              color: Colors.grey[200],
              child: const Icon(Icons.home),
            ),
            title: Text(
              maison['titre'] ?? 'Maison',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(maison['ville'] ?? ''),
                Text(
                  '${maison['prix_par_nuit'] ?? 0} TND / nuit',
                  style: const TextStyle(
                    color: Color(0xFF46B3B7),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            trailing: const Icon(Icons.edit, color: Color(0xFF46B3B7)),
            onTap: () => _selectMaison(maison),
          ),
        );
      },

    );
  }

  Widget _buildEditForm() {
    return Form(
      key: _formKey,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Informations de base
            _buildSectionTitle('Informations de base'),
            _buildTextField(
              controller: _titreController,
              label: 'Titre *',
              validator: (value) => value?.isEmpty == true ? 'Titre requis' : null,
            ),
            const SizedBox(height: 16),
            _buildTextField(
              controller: _descriptionController,
              label: 'Description *',
              maxLines: 3,
              validator: (value) => value?.isEmpty == true ? 'Description requise' : null,
            ),
            const SizedBox(height: 16),
            _buildTextField(
              controller: _prixController,
              label: 'Prix par nuit (TND) *',
              keyboardType: TextInputType.number,
              validator: (value) {
                if (value?.isEmpty == true) return 'Prix requis';
                if (double.tryParse(value!) == null || double.parse(value) <= 0) {
                  return 'Prix invalide';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            DropdownButtonFormField<String>(
              value: _typeLogement,
              decoration: const InputDecoration(
                labelText: 'Type de logement',
                border: OutlineInputBorder(),
              ),
              items: ['Appartement', 'Maison', 'Villa']
                  .map((type) => DropdownMenuItem(value: type, child: Text(type)))
                  .toList(),
              onChanged: (value) => setState(() => _typeLogement = value!),
            ),

            const SizedBox(height: 16),

            // Localisation
            _buildSectionTitle('Localisation'),
            _buildTextField(
              controller: _adresseController,
              label: 'Adresse *',
              validator: (value) => value?.isEmpty == true ? 'Adresse requise' : null,
            ),
            const SizedBox(height: 16),
            _buildTextField(
              controller: _villeController,
              label: 'Ville *',
              validator: (value) => value?.isEmpty == true ? 'Ville requise' : null,
            ),
            const SizedBox(height: 16),
            _buildTextField(
              controller: _codePostalController,
              label: 'Code postal',
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 24),

            // Caractéristiques
            _buildSectionTitle('Caractéristiques'),
            Row(
              children: [
                Expanded(child: _buildNumberField('Chambres', _nombreChambres, (value) => setState(() => _nombreChambres = value))),
                const SizedBox(width: 16),
                Expanded(child: _buildNumberField('Lits', _nombreLits, (value) => setState(() => _nombreLits = value))),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(child: _buildNumberField('Salles de bain', _nombreSallesBain, (value) => setState(() => _nombreSallesBain = value))),
                const SizedBox(width: 16),
                Expanded(child: _buildNumberField('Capacité max', _capaciteMax, (value) => setState(() => _capaciteMax = value))),
              ],
            ),
            const SizedBox(height: 16),
            _buildTextField(
              controller: _superficieController,
              label: 'Superficie (m²)',
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 24),

            // Équipements
            _buildSectionTitle('Équipements'),
            _buildEquipementSection(),
            const SizedBox(height: 24),

            // Images
            _buildSectionTitle('Images'),
            _buildImageSection(),
            const SizedBox(height: 32),

            // Bouton de modification
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _isSubmitting ? null : _modifierMaison,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF46B3B7),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: _isSubmitting
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text(
                  'Modifier la maison',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: Color(0xFF46B3B7),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    int maxLines = 1,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
      maxLines: maxLines,
      keyboardType: keyboardType,
      validator: validator,
    );
  }

  Widget _buildNumberField(String label, int value, Function(int) onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Row(
            children: [
              IconButton(
                onPressed: value > 1 ? () => onChanged(value - 1) : null,
                icon: const Icon(Icons.remove),
              ),
              Expanded(
                child: Text(
                  value.toString(),
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 16),
                ),
              ),
              IconButton(
                onPressed: () => onChanged(value + 1),
                icon: const Icon(Icons.add),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildEquipementSection() {
    return Column(
      children: [
        _buildEquipementRow('WiFi', _wifi, (value) => setState(() => _wifi = value)),
        _buildEquipementRow('Parking', _parking, (value) => setState(() => _parking = value)),
        _buildEquipementRow('Piscine', _piscine, (value) => setState(() => _piscine = value)),
        _buildEquipementRow('Climatisation', _climatisation, (value) => setState(() => _climatisation = value)),
        _buildEquipementRow('Chauffage', _chauffage, (value) => setState(() => _chauffage = value)),
        _buildEquipementRow('Cuisine équipée', _cuisine, (value) => setState(() => _cuisine = value)),
        _buildEquipementRow('Machine à laver', _machineLaver, (value) => setState(() => _machineLaver = value)),
        _buildEquipementRow('Lave-vaisselle', _laveVaisselle, (value) => setState(() => _laveVaisselle = value)),
        _buildEquipementRow('Télévision', _television, (value) => setState(() => _television = value)),
        _buildEquipementRow('Balcon', _balcon, (value) => setState(() => _balcon = value)),
        _buildEquipementRow('Jardin', _jardin, (value) => setState(() => _jardin = value)),
        _buildEquipementRow('Animaux autorisés', _animauxAutorises, (value) => setState(() => _animauxAutorises = value)),
        _buildEquipementRow('Fumeur autorisé', _fumeurAutorise, (value) => setState(() => _fumeurAutorise = value)),
        _buildEquipementRow('Accès handicapés', _accesHandicapes, (value) => setState(() => _accesHandicapes = value)),
      ],
    );
  }

  Widget _buildEquipementRow(String label, bool value, Function(bool) onChanged) {
    return CheckboxListTile(
      title: Text(label),
      value: value,
      onChanged: (newValue) => onChanged(newValue ?? false),
      activeColor: const Color(0xFF46B3B7),
    );
  }

  Widget _buildImageSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Image principale
        const Text('Image principale', style: TextStyle(fontWeight: FontWeight.w500)),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: _pickImagePrincipale,
          child: Container(
            height: 150,
            width: double.infinity,
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey),
              borderRadius: BorderRadius.circular(8),
            ),
            child: _imagePrincipale != null
                ? ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.file(_imagePrincipale!, fit: BoxFit.cover),
            )
                : _existingImagePrincipale != null
                ? ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.network(
                'http://192.168.1.4/kari/$_existingImagePrincipale',
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) =>
                const Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.add_a_photo, size: 50, color: Colors.grey),
                    Text('Modifier l\'image principale'),
                  ],
                ),
              ),
            )
                : const Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.add_a_photo, size: 50, color: Colors.grey),
                Text('Ajouter une image principale'),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Images secondaires
        const Text('Images secondaires', style: TextStyle(fontWeight: FontWeight.w500)),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: _pickImagesSecondaires,
          child: Container(
            height: 100,
            width: double.infinity,
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey),
              borderRadius: BorderRadius.circular(8),
            ),
            child: _imagesSecondaires.isNotEmpty
                ? ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: _imagesSecondaires.length,
              itemBuilder: (context, index) {
                return Padding(
                  padding: const EdgeInsets.all(4.0),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.file(
                      _imagesSecondaires[index],
                      width: 80,
                      fit: BoxFit.cover,
                    ),
                  ),
                );
              },
            )
                : _existingImagesSecondaires.isNotEmpty
                ? ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: _existingImagesSecondaires.length,
              itemBuilder: (context, index) {
                return Padding(
                  padding: const EdgeInsets.all(4.0),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      'http://192.168.1.4/kari/${_existingImagesSecondaires[index]}',
                      width: 80,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) =>
                          Container(
                            width: 80,
                            color: Colors.grey[200],
                            child: const Icon(Icons.broken_image),
                          ),
                    ),
                  ),
                );
              },
            )
                : const Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.add_photo_alternate, size: 40, color: Colors.grey),
                Text('Ajouter des images secondaires'),
              ],
            ),
          ),
        ),
      ],
    );
  }
}