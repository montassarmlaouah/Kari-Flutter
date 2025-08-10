import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:kari/models/user.dart'; // Import centralisé
import 'package:kari/pages/client/home_client.dart';
import 'package:kari/pages/proprietaire/ajouter_maison_page.dart';
import 'package:kari/pages/proprietaire/home_proprietaire.dart';
import 'package:kari/pages/proprietaire/liste-contact.dart';
import 'package:kari/pages/proprietaire/modifier_maison_page.dart' hide AjouterMaisonPage;
import 'package:kari/pages/proprietaire/profil_propritaire.dart' hide User;
import 'package:kari/pages/proprietaire/reservations_screen.dart';
import 'package:kari/pages/proprietaire/statistiques_proprietaire_screen.dart';
import 'package:kari/pages/proprietaire/supprimer_maison_page.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'pages/page/Page1.dart';
import 'pages/page/Page2.dart';
import 'pages/page/Page3.dart';
import 'pages/page/Page4.dart';
import 'pages/register/register_step1.dart' hide RegisterStep2, RegisterStep3;
import 'pages/register/register_step2.dart';
import 'pages/register/register_step3.dart';
import 'pages/register/register_step4.dart';
import 'models/register_data.dart';
import 'pages/welcome_page.dart';
import 'pages/login_page.dart';
import 'pages/client/contact_page.dart';
import 'pages/client/mes_reservations_page.dart';
import 'pages/client/profil_client.dart' hide User;

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  Future<User> _loadUserFromSharedPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    final userJson = prefs.getString('current_user');

    if (userJson != null) {
      return User.fromJson(json.decode(userJson));
    } else {
      return User(
        id: 0,
        nom: 'Invité',
        prenom: '',
        email: '',
        telephone: '',
        role: 'Client',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Kari',
      initialRoute: '/welcome',
      routes: <String, WidgetBuilder>{
        '/welcome': (context) => const WelcomePage(),
        '/login': (context) => LoginPage(),
        '/page1': (context) => const Page1(),
        '/page2': (context) => const Page2(),
        '/page3': (context) => const Page3(),
        '/page4': (context) => const Page4(),

        '/home-Client': (context) {
          final args = ModalRoute.of(context)!.settings.arguments;
          final RegisterData? registerData = args is RegisterData ? args : null;
          return HomePage(registerData: registerData);
        },

        '/home_owner': (context) {
          final args = ModalRoute.of(context)!.settings.arguments;
          final RegisterData? registerData = args is RegisterData ? args : null;
          return HomeProprietaire(registerData: registerData);
        },

        '/ajouter-maison': (context) =>  AjouterMaisonPage(),
        '/modifier-maison': (context) =>  ModifierMaisonPage(),
        '/supprimer-maison': (context) =>  SupprimerMaisonPage(),

        '/stastique':(context) => ContactListScreen(
          apiUrl: 'http://192.168.1.4/kari/api/contact.php',
        ),

        '/liste-reservations': (context) => ReservationsScreen(),
        '/mes-reservations': (context) => const MesReservationsPage(),
        '/contact': (context) => const ContactPage(),
        '/profil': (context) => const ProfilPage(),
        '/profil2': (context) => const ProfilPage2(),

        '/register-step1': (context) => RegisterStep1(registerData: RegisterData()),

        '/register-step2': (context) {
          final args = ModalRoute.of(context)!.settings.arguments as RegisterData;
          return RegisterStep2(registerData: args);
        },



        '/register-step3': (context) {
          final args = ModalRoute.of(context)!.settings.arguments as RegisterData;
          return RegisterStep3(registerData: args);
        },

        '/register-step4': (context) {
          final args = ModalRoute.of(context)!.settings.arguments as RegisterData;
          return RegisterStep4(registerData: args);
        },
      },

      onUnknownRoute: (settings) {
        return MaterialPageRoute(
          builder: (context) => Scaffold(
            body: Center(
              child: Text('Route ${settings.name} non trouvée'),
            ),
          ),
        );
      },

      theme: ThemeData(
        primarySwatch: Colors.orange,
      ),
    );
  }
}