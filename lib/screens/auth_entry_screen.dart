import 'package:flutter/material.dart';

// --- Global Constants & Theme ---
// Colors matched to the screenshot for a vibrant look
const Color primaryRed = Color(0xFFE54058);
const Color secondaryRed = Color(0xFFEE5A6F);
const Color socialButtonBorder = Color(0xFFEEEEEE);

void main() {
  runApp(const DatingAuthApp());
}

class DatingAuthApp extends StatelessWidget {
  const DatingAuthApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Dating App Entry',
      theme: ThemeData(
        // Set the primary color for consistent styling
        primaryColor: primaryRed,
        colorScheme: ColorScheme.fromSeed(seedColor: primaryRed),
        scaffoldBackgroundColor: Colors.white,
        useMaterial3: true,
      ),
      home: const AuthEntryScreen(),
    );
  }
}

// --- Auth Entry Screen Implementation ---

class AuthEntryScreen extends StatelessWidget {
  const AuthEntryScreen({super.key});

  // Placeholder function for navigation
  void _navigateToSignupForm(BuildContext context, String method) {
    print('Navigating to detailed Sign Up form using: $method');
    // In a real app, you would navigate here:
    // Navigator.push(context, MaterialPageRoute(builder: (context) => const SignupFormScreen(method: method)));
  }

  void _handleSocialLogin(String provider) {
    print('Starting login with $provider');
    // Implement Google/Facebook/Apple sign-in logic here
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 40.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              // --- 1. Logo Placeholder (Gradient Swirl) ---
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(30),
                  boxShadow: [
                    BoxShadow(
                      color: primaryRed.withOpacity(0.3),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
                  // Simulate the gradient look of the logo
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFFFF7B5C), // Lighter Orange/Red
                      Color(0xFFE84281), // Deep Pink
                      Color(0xFF9932CC), // Purple
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: const Center(
                  // You can replace this with your actual app logo image
                  child: Icon(Icons.favorite_border, color: Colors.white, size: 50),
                ),
              ),

              const SizedBox(height: 50),

              // --- 2. Title ---
              const Text(
                'Sign up to continue',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),

              const SizedBox(height: 30),

              // --- 3. Primary Button: Continue with email ---
              PrimaryActionButton(
                text: 'Continue with email',
                onClick: () => _navigateToSignupForm(context, 'Email'),
                isFilled: true,
              ),

              const SizedBox(height: 15),

              // --- 4. Secondary Button: Use phone number ---
              PrimaryActionButton(
                text: 'Use phone number',
                onClick: () => _navigateToSignupForm(context, 'Phone'),
                isFilled: false,
              ),

              const SizedBox(height: 50),

              // --- 5. Separator "or sign up with" ---
              const SeparatorWithText(text: 'or sign up with'),

              const SizedBox(height: 30),

              // --- 6. Social Media Buttons ---
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  SocialButton(
                    icon: const Icon(Icons.facebook, color: Color(0xFF4267B2)), // Facebook Blue
                    onClick: () => _handleSocialLogin('Facebook'),
                  ),
                  const SizedBox(width: 15),
                  SocialButton(
                    icon: const Icon(Icons.mail_outline, color: Color(0xFFDB4437)), // Google Red
                    onClick: () => _handleSocialLogin('Google'),
                  ),
                  const SizedBox(width: 15),
                  SocialButton(
                    icon: const Icon(Icons.apple, color: Colors.black),
                    onClick: () => _handleSocialLogin('Apple'),
                  ),
                ],
              ),

              const SizedBox(height: 100),

              // --- 7. Legal Links ---
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  TextLink(text: 'Terms of use', onClick: () => print('View Terms')),
                  const SizedBox(width: 30),
                  TextLink(text: 'Privacy Policy', onClick: () => print('View Policy')),
                ],
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}

// --- Custom Components ---

class PrimaryActionButton extends StatelessWidget {
  final String text;
  final VoidCallback onClick;
  final bool isFilled;

  const PrimaryActionButton({
    super.key,
    required this.text,
    required this.onClick,
    required this.isFilled,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 50,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8.0),
        border: isFilled ? null : Border.all(color: secondaryRed, width: 1.5),
      ),
      child: ElevatedButton(
        onPressed: onClick,
        style: ElevatedButton.styleFrom(
          backgroundColor: isFilled ? primaryRed : Colors.white,
          foregroundColor: isFilled ? Colors.white : secondaryRed,
          shadowColor: isFilled ? primaryRed.withOpacity(0.5) : Colors.transparent,
          elevation: isFilled ? 5 : 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8.0),
          ),
          padding: EdgeInsets.zero, // Remove default padding
        ),
        child: Text(
          text,
          style: TextStyle(
            fontSize: 16,
            fontWeight: isFilled ? FontWeight.w600 : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

class SeparatorWithText extends StatelessWidget {
  final String text;

  const SeparatorWithText({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        const Expanded(child: Divider(color: socialButtonBorder, thickness: 1)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10.0),
          child: Text(
            text,
            style: const TextStyle(color: Colors.grey, fontSize: 13),
          ),
        ),
        const Expanded(child: Divider(color: socialButtonBorder, thickness: 1)),
      ],
    );
  }
}

class SocialButton extends StatelessWidget {
  final Icon icon;
  final VoidCallback onClick;

  const SocialButton({
    super.key,
    required this.icon,
    required this.onClick,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onClick,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        width: 60,
        height: 50,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: socialButtonBorder, width: 1),
        ),
        child: icon,
      ),
    );
  }
}

class TextLink extends StatelessWidget {
  final String text;
  final VoidCallback onClick;

  const TextLink({super.key, required this.text, required this.onClick});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onClick,
      child: Text(
        text,
        style: const TextStyle(
          color: primaryRed,
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
