import 'package:flutter/material.dart';
import 'dart:async'; // Required for Future.delayed
import 'dart:math' as math; // Required for math.pi

class WelcomePage extends StatefulWidget {
  const WelcomePage({super.key});

  @override
  State<WelcomePage> createState() => _WelcomePageState();
}

class _WelcomePageState extends State<WelcomePage>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _rotationAnimation;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2), // Total duration for all animations
    );

    // Rotation animation for the logo (one full rotation for a subtle effect)
    _rotationAnimation = Tween<double>(begin: 0, end: 2 * math.pi).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );

    // Fade in animation for all main content
    _fadeAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeIn),
    );

    // Slide animation for the logo and app name group, coming from slightly below
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.5), // Starts 50% below its final position
      end: Offset.zero, // Ends at its original position
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

    // Scale animation for the logo and app name group, with a bouncy effect
    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.elasticOut), // Provides a nice bouncy finish
    );

    _controller.forward(); // Start playing all defined animations

    // After the animations complete, redirect to Page1 (the first introduction page).
    // This ensures that the WelcomePage is always shown briefly on app launch
    // before the user proceeds to the main onboarding flow.
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        // Use pushReplacementNamed to replace the current route, preventing
        // the user from navigating back to the WelcomePage using the back button.
        Navigator.pushReplacementNamed(context, '/page1');
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose(); // Dispose the controller to prevent memory leaks
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Set the background color to a vibrant turquoise blue
      backgroundColor: const Color(0xFF00BCD4), // A standard, vibrant turquoise color
      body: SafeArea(
        // SafeArea ensures content is not obscured by device notches or status bars
        child: Center(
          // Center widget aligns its child (Column) in the middle of the screen
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center, // Vertically centers the children
            crossAxisAlignment: CrossAxisAlignment.center, // Horizontally centers the children
            children: [
              // AnimatedBuilder rebuilds its child whenever the animation changes,
              // allowing for dynamic visual updates.
              AnimatedBuilder(
                animation: _controller,
                builder: (context, child) {
                  return FadeTransition(
                    opacity: _fadeAnimation, // Applies the fade-in effect
                    child: SlideTransition(
                      position: _slideAnimation, // Applies the slide-up effect
                      child: ScaleTransition(
                        scale: _scaleAnimation, // Applies the scale-up (bouncy) effect
                        child: Column( // Column to stack the logo and app name
                          children: [
                            Transform.rotate(
                              angle: _rotationAnimation.value, // Applies the rotation animation
                              child: Image.asset(
                                'assets/logo.png', // Path to your app's logo image
                                height: 120, // Set the height of the logo
                                width: 120,  // Set the width of the logo
                                fit: BoxFit.contain, // Ensures the image fits within its bounds
                              ),
                            ),
                            const SizedBox(height: 20), // Spacing between the logo and the app name
                            const Text(
                              'Kari', // Your application's name
                              style: TextStyle(
                                fontSize: 48, // Large font size for prominence
                                fontWeight: FontWeight.bold, // Bold font weight
                                color: Colors.white, // White color for contrast against turquoise background
                                letterSpacing: 2, // Adds space between letters for better readability
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 40), // More spacing below the main logo and name
              FadeTransition(
                opacity: _fadeAnimation, // Applies fade animation to the welcome message
                child: const Text(
                  'Bienvenue', // Welcome message text
                  style: TextStyle(
                    fontSize: 28, // Larger font size for the welcome message
                    color: Colors.white, // White color
                    fontWeight: FontWeight.w500, // Medium font weight
                    letterSpacing: 1, // Adds subtle letter spacing
                  ),
                  textAlign: TextAlign.center, // Centers the text
                ),
              ),
              const SizedBox(height: 10), // Spacing for a potential tagline
              FadeTransition(
                opacity: _fadeAnimation, // Applies fade animation to the tagline
                child: Text(
                  'Votre prochaine aventure commence ici.', // A welcoming tagline
                  style: TextStyle(
                    fontSize: 18, // Font size for the tagline
                    color: Colors.white.withOpacity(0.8), // Slightly transparent white for a softer look
                  ),
                  textAlign: TextAlign.center, // Centers the text
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}