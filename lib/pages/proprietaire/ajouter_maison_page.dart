import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:cached_network_image/cached_network_image.dart';
import '../buttom_nav.dart';

// Modèle de données pour la maison (inchangé)
class Maison {
  final int? id;
  final String titre;
  final String description;
  final double prixParNuit;
  final String typeLogement;
  final String adresse;
  final String ville;
  final String codePostal;
  final int nombreChambres;
  final int nombreLits;
  final int nombreSallesBain;
  final int capaciteMax;
  final int superficie;
  final Map<String, bool> equipements;
  final String? imagePrincipaleUrl;
  final List<String> imagesSecondairesUrls;

  Maison({
    this.id,
    required this.titre,
    required this.description,
    required this.prixParNuit,
    required this.typeLogement,
    required this.adresse,
    required this.ville,
    required this.codePostal,
    required this.nombreChambres,
    required this.nombreLits,
    required this.nombreSallesBain,
    required this.capaciteMax,
    required this.superficie,
    required this.equipements,
    this.imagePrincipaleUrl,
    this.imagesSecondairesUrls = const [],
  });
}

class AjouterMaisonPage extends StatefulWidget {
  final Maison? maisonToEdit;

  const AjouterMaisonPage({Key? key, this.maisonToEdit}) : super(key: key);

  @override
  _AjouterMaisonPageState createState() => _AjouterMaisonPageState();
}

class _AjouterMaisonPageState extends State<AjouterMaisonPage> {
  final _formKey = GlobalKey<FormState>();
  final ImagePicker _picker = ImagePicker();

  late final TextEditingController _titreController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _prixController;
  late final TextEditingController _adresseController;
  late final TextEditingController _villeController;
  late final TextEditingController _codePostalController;
  late final TextEditingController _superficieController;

  String _typeLogement = 'Appartement';
  int _nombreChambres = 1;
  int _nombreLits = 1;
  int _nombreSallesBain = 1;
  int _capaciteMax = 2;

  final Map<String, bool> _equipements = {
    'wifi': false, 'parking': false, 'piscine': false, 'climatisation': false,
    'chauffage': false, 'cuisine': false, 'machine_laver': false, 'lave_vaisselle': false,
    'television': false, 'balcon': false, 'jardin': false, 'animaux_autorises': false,
    'fumeur_autorise': false, 'acces_handicapes': false,
  };

  File? _mainImageFile;
  List<File> _secondaryImageFiles = [];
  String? _existingMainImageUrl;
  List<String> _existingSecondaryImageUrls = [];
  int _selectedIndex = 0;

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _titreController = TextEditingController();
    _descriptionController = TextEditingController();
    _prixController = TextEditingController();
    _adresseController = TextEditingController();
    _villeController = TextEditingController();
    _codePostalController = TextEditingController();
    _superficieController = TextEditingController();

    if (widget.maisonToEdit != null) {
      final maison = widget.maisonToEdit!;
      _titreController.text = maison.titre;
      _descriptionController.text = maison.description;
      _prixController.text = maison.prixParNuit.toString();
      _typeLogement = maison.typeLogement;
      _adresseController.text = maison.adresse;
      _villeController.text = maison.ville;
      _codePostalController.text = maison.codePostal;
      _nombreChambres = maison.nombreChambres;
      _nombreLits = maison.nombreLits;
      _nombreSallesBain = maison.nombreSallesBain;
      _capaciteMax = maison.capaciteMax;
      _superficieController.text = maison.superficie.toString();
      maison.equipements.forEach((key, value) {
        if (_equipements.containsKey(key)) {
          _equipements[key] = value;
        }
      });
      _existingMainImageUrl = maison.imagePrincipaleUrl;
      _existingSecondaryImageUrls = maison.imagesSecondairesUrls;
    }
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

  void _onItemTapped(int index) {
    setState(() => _selectedIndex = index);
  }

  Future<void> _pickMainImage() async {
    final XFile? selectedFile = await _picker.pickImage(source: ImageSource.gallery);
    if (selectedFile != null) {
      final fileLength = await selectedFile.length();
      if (fileLength > 5 * 1024 * 1024) {
        _showAlertDialog('Erreur', 'L\'image principale ne peut pas dépasser 5Mo.');
        return;
      }
      setState(() {
        _mainImageFile = File(selectedFile.path);
        _existingMainImageUrl = null;
      });
    }
  }

  Future<void> _pickSecondaryImages() async {
    final List<XFile> selectedFiles = await _picker.pickMultiImage();
    if (selectedFiles.isNotEmpty) {
      final validFiles = <File>[];
      for (var file in selectedFiles) {
        if (await file.length() <= 5 * 1024 * 1024) {
          validFiles.add(File(file.path));
        } else {
          _showAlertDialog('Erreur', 'Une ou plusieurs images secondaires dépassent 5Mo et ont été ignorées.');
        }
      }
      setState(() {
        _secondaryImageFiles.addAll(validFiles);
      });
    }
  }

  void _removeSecondaryImage(int index) {
    setState(() {
      if (index < _existingSecondaryImageUrls.length) {
        _existingSecondaryImageUrls.removeAt(index);
      } else {
        _secondaryImageFiles.removeAt(index - _existingSecondaryImageUrls.length);
      }
    });
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_mainImageFile == null && _existingMainImageUrl == null) {
      _showAlertDialog('Erreur', 'Veuillez sélectionner une image principale.');
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final isEditing = widget.maisonToEdit != null;
      final apiUrl = isEditing
          ? 'http://192.168.1.4/kari/api/maisons.php?id=${widget.maisonToEdit!.id}'
          : 'http://192.168.1.4/kari/api/maisons.php';

      var request = http.MultipartRequest('POST', Uri.parse(apiUrl));

      if (isEditing) {
        request.fields['_method'] = 'PUT';
      }

      // Ajout des champs du formulaire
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
      // IMPORTANT: Ajoutez l'ID du propriétaire. Remplacez 1 par l'ID réel.
      request.fields['id_proprietaire'] = '1';

      _equipements.forEach((key, value) {
        request.fields[key] = value ? '1' : '0';
      });

      // Gestion des images
      if (_mainImageFile != null) {
        // Nouvelle image principale
        request.files.add(await http.MultipartFile.fromPath('image_principale', _mainImageFile!.path));
      } else if (_existingMainImageUrl != null) {
        // L'image principale existante est conservée
        request.fields['existing_image_principale'] = _existingMainImageUrl!;
      }

      // Ajout des images secondaires existantes qui ont été conservées
      request.fields['existing_images_secondaires'] = json.encode(_existingSecondaryImageUrls);

      // Ajout des nouvelles images secondaires
      for (var file in _secondaryImageFiles) {
        request.files.add(await http.MultipartFile.fromPath('images_secondaires[]', file.path));
      }

      final response = await request.send();
      final responseData = await response.stream.bytesToString();
      final data = json.decode(responseData);

      if (data['success']) {
        if (mounted) {
          _showSuccessDialog('Succès', data['message'] ?? 'Maison ${isEditing ? 'modifiée' : 'ajoutée'} avec succès!');
        }
      } else {
        throw Exception(data['message'] ?? 'Erreur lors de la soumission du formulaire.');
      }
    } on FormatException catch (e) {
      _showAlertDialog('Erreur de format', 'Le serveur a renvoyé une réponse invalide. Erreur: $e');
      print(e);
    } catch (e) {
      _showAlertDialog('Erreur', 'Une erreur est survenue: $e');
      print(e);
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Widget _buildNumberField({
    required String label,
    required int value,
    required void Function(int) onChanged,
    int minValue = 1,
  }) {
    return Row(
      children: [
        Expanded(child: Text(label)),
        SizedBox(width: 16),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: Icon(Icons.remove_circle_outline),
              onPressed: () {
                if (value > minValue) {
                  onChanged(value - 1);
                }
              },
            ),
            Text('$value'),
            IconButton(
              icon: Icon(Icons.add_circle_outline),
              onPressed: () => onChanged(value + 1),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildEquipementsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Équipements', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        SizedBox(height: 8),
        Wrap(
          spacing: 8.0,
          children: _equipements.keys.map((String key) {
            final String label = key.replaceAll('_', ' ').toCapitalized();
            return Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Checkbox(
                  value: _equipements[key],
                  onChanged: (bool? value) {
                    setState(() {
                      _equipements[key] = value!;
                    });
                  },
                ),
                Text(label),
              ],
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildImageUploadSection() {
    const String baseUrl = 'http://192.168.1.4/kari/';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Image principale', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        SizedBox(height: 8),
        InkWell(
          onTap: _pickMainImage,
          child: Container(
            height: 150,
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.grey[200],
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.grey[400]!),
            ),
            child: Center(
              child: _mainImageFile != null
                  ? ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.file(_mainImageFile!, fit: BoxFit.cover),
              )
                  : _existingMainImageUrl != null
                  ? ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: CachedNetworkImage(
                  imageUrl: '$baseUrl$_existingMainImageUrl',
                  fit: BoxFit.cover,
                  placeholder: (context, url) => Center(child: CircularProgressIndicator()),
                  errorWidget: (context, url, error) => Icon(Icons.broken_image, size: 50),
                ),
              )
                  : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.add_a_photo, color: Colors.grey, size: 50),
                  SizedBox(height: 8),
                  Text('Cliquer pour choisir une image', style: TextStyle(color: Colors.grey)),
                ],
              ),
            ),
          ),
        ),
        SizedBox(height: 16),

        Text('Images secondaires', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        SizedBox(height: 8),
        InkWell(
          onTap: _pickSecondaryImages,
          child: Container(
            height: 100,
            padding: EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.grey[200],
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.grey[400]!),
            ),
            child: Row(
              children: [
                Icon(Icons.add_photo_alternate, color: Colors.grey, size: 40),
                SizedBox(width: 8),
                Text('Ajouter d\'autres images', style: TextStyle(color: Colors.grey)),
              ],
            ),
          ),
        ),
        SizedBox(height: 8),
        if (_existingSecondaryImageUrls.isNotEmpty || _secondaryImageFiles.isNotEmpty)
          SizedBox(
            height: 100,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: _existingSecondaryImageUrls.length + _secondaryImageFiles.length,
              itemBuilder: (context, index) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: Stack(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: SizedBox(
                          width: 100,
                          height: 100,
                          child: index < _existingSecondaryImageUrls.length
                              ? CachedNetworkImage(
                            imageUrl: '$baseUrl${_existingSecondaryImageUrls[index]}',
                            fit: BoxFit.cover,
                            placeholder: (context, url) => Center(child: CircularProgressIndicator()),
                            errorWidget: (context, url, error) => Icon(Icons.broken_image),
                          )
                              : Image.file(
                            _secondaryImageFiles[index - _existingSecondaryImageUrls.length],
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      Positioned(
                        top: 4,
                        right: 4,
                        child: GestureDetector(
                          onTap: () => _removeSecondaryImage(index),
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.red,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(Icons.close, color: Colors.white, size: 18),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
      ],
    );
  }

  void _showAlertDialog(String title, String message) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(title),
          content: Text(message),
          actions: <Widget>[
            TextButton(
              child: Text('OK'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  void _showSuccessDialog(String title, String message) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(title),
          content: Text(message),
          actions: <Widget>[
            TextButton(
              child: Text('OK'),
              onPressed: () {
                Navigator.of(context).pop();
                Navigator.of(context).pop(true);
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.maisonToEdit == null ? 'Ajouter une maison' : 'Modifier la maison'),
        backgroundColor: const Color(0xFF46B3B7),
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text('Informations générales', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
              SizedBox(height: 16),
              TextFormField(
                controller: _titreController,
                decoration: InputDecoration(labelText: 'Titre de la propriété', border: OutlineInputBorder()),
                validator: (value) => value?.isEmpty == true ? 'Veuillez entrer un titre' : null,
              ),
              SizedBox(height: 16),
              TextFormField(
                controller: _descriptionController,
                decoration: InputDecoration(labelText: 'Description', border: OutlineInputBorder()),
                maxLines: 5,
                validator: (value) => value?.isEmpty == true ? 'Veuillez entrer une description' : null,
              ),
              SizedBox(height: 16),
              TextFormField(
                controller: _prixController,
                decoration: InputDecoration(labelText: 'Prix par nuit (DT)', border: OutlineInputBorder()),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value?.isEmpty == true) return 'Veuillez entrer un prix';
                  if (double.tryParse(value!) == null) return 'Veuillez entrer un nombre valide';
                  return null;
                },
              ),
              SizedBox(height: 16),
              DropdownButtonFormField<String>(
                decoration: InputDecoration(labelText: 'Type de logement', border: OutlineInputBorder()),
                value: _typeLogement,
                items: ['Appartement', 'Maison', 'Villa'].map<DropdownMenuItem<String>>((String value) {
                  return DropdownMenuItem<String>(
                    value: value,
                    child: Text(value),
                  );
                }).toList(),
                onChanged: (String? newValue) => setState(() => _typeLogement = newValue!),
              ),
              SizedBox(height: 24),

              Text('Localisation', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
              SizedBox(height: 16),
              TextFormField(
                controller: _adresseController,
                decoration: InputDecoration(labelText: 'Adresse', border: OutlineInputBorder()),
              ),
              SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _villeController,
                      decoration: InputDecoration(labelText: 'Ville', border: OutlineInputBorder()),
                    ),
                  ),
                  SizedBox(width: 16),
                  Expanded(
                    child: TextFormField(
                      controller: _codePostalController,
                      decoration: InputDecoration(labelText: 'Code postal', border: OutlineInputBorder()),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 24),

              Text('Caractéristiques', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
              SizedBox(height: 16),
              _buildNumberField(
                label: 'Nombre de chambres',
                value: _nombreChambres,
                onChanged: (newValue) => setState(() => _nombreChambres = newValue),
              ),
              _buildNumberField(
                label: 'Nombre de lits',
                value: _nombreLits,
                onChanged: (newValue) => setState(() => _nombreLits = newValue),
              ),
              _buildNumberField(
                label: 'Nombre de salles de bain',
                value: _nombreSallesBain,
                onChanged: (newValue) => setState(() => _nombreSallesBain = newValue),
              ),
              _buildNumberField(
                label: 'Capacité maximale',
                value: _capaciteMax,
                onChanged: (newValue) => setState(() => _capaciteMax = newValue),
                minValue: 2,
              ),
              SizedBox(height: 16),
              TextFormField(
                controller: _superficieController,
                decoration: InputDecoration(labelText: 'Superficie (m²)', border: OutlineInputBorder()),
                keyboardType: TextInputType.number,
                validator: (value) => value != null && value.isNotEmpty && int.tryParse(value) == null ? 'Veuillez entrer un nombre valide' : null,
              ),
              SizedBox(height: 24),

              _buildEquipementsSection(),
              SizedBox(height: 24),

              _buildImageUploadSection(),
              SizedBox(height: 32),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _submitForm,
                  child: _isLoading
                      ? CircularProgressIndicator(color: Colors.white)
                      : Text(widget.maisonToEdit == null ? 'Ajouter la maison' : 'Enregistrer les modifications'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF46B3B7),
                    padding: EdgeInsets.symmetric(vertical: 16),
                    textStyle: TextStyle(fontSize: 18),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: CustomBottomNav(
        selectedIndex: _selectedIndex,
        onItemTapped: _onItemTapped,
      ),
    );
  }
}

extension StringCasingExtension on String {
  String toCapitalized() => split(' ').map((word) {
    if (word.isEmpty) return '';
    return word[0].toUpperCase() + word.substring(1).toLowerCase();
  }).join(' ');
}