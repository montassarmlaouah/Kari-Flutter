import 'package:flutter/material.dart';

class Page3 extends StatefulWidget {
  const Page3({super.key});

  @override
  State<Page3> createState() => _Page3State();
}

class _Page3State extends State<Page3> with SingleTickerProviderStateMixin {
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

    // Define opacity animation for the main title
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

    // Define slide animation for the second text (Accédez à une multitude...)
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
    return Scaffold(
      // Changed background color to a shade of teal/turquoise
      backgroundColor: const Color(0xFF00BCD4), // A standard, vibrant turquoise color
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 20),
            // AnimatedOpacity for the main title 'Kari'
            FadeTransition(
              opacity: _opacityAnimation,
              child: const Text(
                'Kari',
                style: TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(height: 20),
            // ScaleTransition for the image
            Expanded(
              flex: 3, // Takes 3 parts of available space
              child: ScaleTransition(
                scale: _scaleAnimationImage,
                child: Image.asset(
                  'assets/page3.png', // Ensure this asset is in your pubspec.yaml
                  fit: BoxFit.contain,
                ),
              ),
            ),
            const SizedBox(height: 20),
            // Content section with flexible space
            Expanded(
              flex: 2, // Takes 2 parts of available space
              child: SingleChildScrollView( // Added scroll for small devices
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // SlideTransition for the first text
                    SlideTransition(
                      position: _slideAnimationText1,
                      child: const Text(
                        'Visualisation Détaillée !',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    // SlideTransition for the second text
                    SlideTransition(
                      position: _slideAnimationText2,
                      child: const Text(
                        'Accédez à une multitude annonces mises à jour régulièrement.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 18,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(height: 30),
                    // SlideTransition for the button
                    SlideTransition(
                      position: _slideAnimationButton,
                      child: ElevatedButton(
                        onPressed: () {
                          // Navigate to the next page
                          Navigator.pushNamed(context, '/page4');
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white, // Button background remains white
                          foregroundColor: Colors.teal.shade700, // Button text color changed to a darker teal
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 40, vertical: 15),
                        ),
                        child: const Text(
                          'Passer à la suite',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20), // Extra space at bottom
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
