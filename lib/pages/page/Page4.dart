import 'package:flutter/material.dart';
import '../../models/register_data.dart'; // Keep this import as it was in the original code

class Page4 extends StatefulWidget {
  const Page4({super.key});

  @override
  State<Page4> createState() => _Page4State();
}

class _Page4State extends State<Page4> with SingleTickerProviderStateMixin {
  // AnimationController to manage the animation's progress
  late AnimationController _controller;
  // Animations for different elements
  late Animation<double> _opacityAnimation;
  late Animation<Offset> _slideAnimationText1;
  late Animation<Offset> _slideAnimationText2;
  late Animation<double> _scaleAnimationImage;
  late Animation<Offset> _slideAnimationButton;

  @override
  void initState() {
    super.initState();
    // Initialize the AnimationController
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1500), // Total animation duration
      vsync: this,
    );

    // Define opacity animation for the main title 'Kari'
    _opacityAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.6, curve: Curves.easeOut), // Animates for first 60% of controller duration
      ),
    );

    // Define slide animation for the first text (Visualisation Détaillée !)
    _slideAnimationText1 = Tween<Offset>(
      begin: const Offset(0.0, 0.5), // Starts slightly below its final position
      end: Offset.zero, // Ends at its original position
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.2, 0.8, curve: Curves.easeOut), // Starts later, animates for 60%
      ),
    );

    // Define slide animation for the second text (Explorez chaque propriété...)
    _slideAnimationText2 = Tween<Offset>(
      begin: const Offset(0.0, 0.5), // Starts slightly below its final position
      end: Offset.zero, // Ends at its original position
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.4, 1.0, curve: Curves.easeOut), // Starts even later, animates for 60%
      ),
    );

    // Define scale animation for the image
    _scaleAnimationImage = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.7, curve: Curves.elasticOut), // Elastic effect for image
      ),
    );

    // Define slide animation for the button
    _slideAnimationButton = Tween<Offset>(
      begin: const Offset(0.0, 1.0), // Starts from bottom
      end: Offset.zero, // Ends at its original position
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.6, 1.0, curve: Curves.easeOut), // Animates towards the end
      ),
    );

    // Start the animation when the widget is initialized
    _controller.forward();
  }

  @override
  void dispose() {
    // Dispose the controller to free up resources
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Access registerData (if needed, ensure it's passed correctly in your navigation)
    final registerData = RegisterData(); // Placeholder, ensure this is handled based on your app's flow

    return Scaffold(
      // Changed background color to a shade of teal/turquoise
      backgroundColor: const Color(0xFF00BCD4), // A standard, vibrant turquoise color
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 40),
            // AnimatedOpacity for the main title 'Kari'
            FadeTransition(
              opacity: _opacityAnimation,
              child: const Text(
                'Kari',
                style: TextStyle(
                  fontSize: 48,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  letterSpacing: 2,
                ),
              ),
            ),
            // ScaleTransition for the image
            Expanded(
              child: ScaleTransition(
                scale: _scaleAnimationImage,
                child: Image.asset(
                  'assets/page4.png', // Ensure this asset is in your pubspec.yaml
                  fit: BoxFit.contain,
                ),
              ),
            ),
            const SizedBox(height: 30),
            // SlideTransition for the first text
            SlideTransition(
              position: _slideAnimationText1,
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 25.0),
                child: Text(
                  'Visualisation Détaillée !',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 15),
            // SlideTransition for the second text
            SlideTransition(
              position: _slideAnimationText2,
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 35.0),
                child: Text(
                  'Explorez chaque propriété avec des images de qualité et des descriptions complètes.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 18,
                    color: Colors.white70,
                    height: 1.5,
                  ),
                ),
              ),
            ),
            const Spacer(),
            // SlideTransition for the button
            SlideTransition(
              position: _slideAnimationButton,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 40.0),
                child: ElevatedButton(
                  onPressed: () {
                    // Navigate to the login page, passing registerData
                    Navigator.pushNamed(
                      context,
                      '/login',
                      arguments: registerData,
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white, // Button background remains white
                    foregroundColor: Colors.teal.shade700, // Button text color changed to a darker teal
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 50, vertical: 18),
                  ),
                  child: const Text(
                    'Continuer',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
