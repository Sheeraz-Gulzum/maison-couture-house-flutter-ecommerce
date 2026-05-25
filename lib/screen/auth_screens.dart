import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../theme/app_theme.dart';
import '../widgets/shared_widget.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';

// ══════════════════════════════ LOGIN SCREEN ══════════════════════════════
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _authService = AuthService();
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      _showError('Please fill in all fields');
      return;
    }

    setState(() => _isLoading = true);

    try {
      await _authService.signIn(email: email, password: password);
      if (!mounted) return;
      Navigator.pushReplacementNamed(context, '/home');
    } on FirebaseAuthException catch (e) {
      _showError(_mapFirebaseError(e.code));
    } catch (e) {
      _showError('An unexpected error occurred');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red.shade700,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  String _mapFirebaseError(String code) {
    switch (code) {
      case 'user-not-found':
        return 'No account found with this email';
      case 'wrong-password':
        return 'Incorrect password';
      case 'invalid-email':
        return 'Please enter a valid email address';
      case 'user-disabled':
        return 'This account has been disabled';
      case 'invalid-credential':
        return 'Invalid email or password';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later';
      default:
        return 'Login failed. Please try again';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.bgGradient),
        child: Stack(
          children: [
            // Decorative blob top-left
            Positioned(
              left: -30,
              top: 80,
              child: Opacity(
                opacity: 0.06,
                child: Container(
                    width: 140,
                    height: 140,
                    decoration: const BoxDecoration(
                        gradient: AppColors.goldGradient,
                        shape: BoxShape.circle)),
              ),
            ),
            // Decorative blob bottom-right
            Positioned(
              right: 30,
              bottom: 140,
              child: Opacity(
                opacity: 0.04,
                child: Container(
                    width: 120,
                    height: 120,
                    decoration: const BoxDecoration(
                        color: AppColors.grey, shape: BoxShape.circle)),
              ),
            ),
            SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  children: [
                    const SizedBox(height: 32),
                    // Logo area
                    SizedBox(
                      width: 56,
                      height: 56,
                      child: Stack(
                        children: [
                          Positioned(
                              left: 18,
                              top: 6,
                              child: Text('M',
                                  style: const TextStyle(
                                      fontFamily: 'Cormorant Garamond',
                                      fontSize: 14,
                                      fontWeight: FontWeight.w400,
                                      color: AppColors.dark))),
                          Positioned(
                              left: 19,
                              top: 16,
                              child: Text('C',
                                  style: const TextStyle(
                                      fontFamily: 'Cormorant Garamond',
                                      fontSize: 14,
                                      fontWeight: FontWeight.w400,
                                      color: AppColors.dark))),
                        ],
                      ),
                    ),
                    Text('MAISON',
                        style:
                            AppTextStyles.display(size: 24, letterSpacing: 6)),
                    Text('WELCOME BACK',
                        style: AppTextStyles.label(letterSpacing: 3)),
                    const SizedBox(height: 32),
                    // Card
                    Container(
                      decoration: AppDecorations.card(borderRadius: 24),
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        children: [
                          Text('Sign In',
                              style: AppTextStyles.display(
                                  size: 20, letterSpacing: 4)),
                          const SizedBox(height: 6),
                          Text('Enter your credentials to continue',
                              style: AppTextStyles.body(
                                  color: AppColors.grey,
                                  weight: FontWeight.w300)),
                          const SizedBox(height: 24),
                          MaisonInput(
                              label: 'EMAIL ADDRESS',
                              hint: 'your@email.com',
                              controller: _emailController,
                              keyboardType: TextInputType.emailAddress),
                          const SizedBox(height: 16),
                          MaisonInput(
                              label: 'PASSWORD',
                              hint: 'Enter your password',
                              controller: _passwordController,
                              obscure: true),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Container(
                                width: 20,
                                height: 20,
                                decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.8),
                                    borderRadius: BorderRadius.circular(4),
                                    border:
                                        Border.all(color: AppColors.border)),
                              ),
                              const SizedBox(width: 10),
                              Text('Remember me',
                                  style: AppTextStyles.body(
                                      color: AppColors.grey)),
                              const Spacer(),
                              Text('Forgot Password?',
                                  style: AppTextStyles.body(
                                      color: AppColors.gold)),
                            ],
                          ),
                          const SizedBox(height: 24),
                          _isLoading
                              ? const SizedBox(
                                  height: 52,
                                  child: Center(
                                    child: CircularProgressIndicator(
                                      color: AppColors.gold,
                                    ),
                                  ),
                                )
                              : GoldButton(
                                  text: 'SIGN IN',
                                  onTap: _handleLogin,
                                ),
                          const SizedBox(height: 24),
                          Text('OR CONTINUE WITH',
                              style: AppTextStyles.label(
                                  color: AppColors.greyLight,
                                  letterSpacing: 2)),
                          const SizedBox(height: 16),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              _SocialBtn(
                                label: 'Google',
                              ),
                              const SizedBox(width: 12),
                              _SocialBtn(
                                label: 'Apple',
                              ),
                              const SizedBox(width: 12),
                              _SocialBtn(
                                label: 'Facebook',
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text("Don't have an account?",
                                  style: AppTextStyles.body(
                                      color: AppColors.grey)),
                              const SizedBox(width: 4),
                              GestureDetector(
                                onTap: () =>
                                    Navigator.pushNamed(context, '/signup'),
                                child: Text('Sign Up',
                                    style: AppTextStyles.body(
                                        color: AppColors.gold,
                                        weight: FontWeight.w500)),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text('SECURE LOGIN • PRIVACY PROTECTED',
                        style: AppTextStyles.label(
                            color: AppColors.greyLight,
                            size: 10,
                            letterSpacing: 2)),
                    const SizedBox(height: 32),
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

class _SocialBtn extends StatelessWidget {
  final String label;
  const _SocialBtn({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 90,
      height: 48,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.8),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
        boxShadow: const [
          BoxShadow(
              color: Color(0x0A000000), blurRadius: 8, offset: Offset(0, 2))
        ],
      ),
      child: Center(child: _BrandIcon(label: label)),
    );
  }
}

class _BrandIcon extends StatelessWidget {
  final String label;
  const _BrandIcon({required this.label});

  @override
  Widget build(BuildContext context) {
    switch (label) {
      case 'Google':
        return SizedBox(
          width: 38,
          height: 32,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Text(
                'G',
                style: AppTextStyles.body(
                  color: const Color(0xFF4285F4),
                  size: 24,
                  weight: FontWeight.w700,
                ),
              ),
              Positioned(
                right: 7,
                top: 7,
                child: _BrandDot(color: const Color(0xFFEA4335)),
              ),
              Positioned(
                left: 7,
                bottom: 7,
                child: _BrandDot(color: const Color(0xFF34A853)),
              ),
              Positioned(
                right: 7,
                bottom: 7,
                child: _BrandDot(color: const Color(0xFFFBBC05)),
              ),
            ],
          ),
        );
      case 'Facebook':
        return const Icon(Icons.facebook, size: 26, color: Color(0xFF1877F2));
      case 'Apple':
      default:
        return const Icon(Icons.apple, size: 26, color: Colors.black);
    }
  }
}

class _BrandDot extends StatelessWidget {
  final Color color;
  const _BrandDot({required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 5,
      height: 5,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
      ),
    );
  }
}

// ═══════════════════════════ SIGN UP SCREEN ═══════════════════════════════
class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _authService = AuthService();
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _handleSignUp() async {
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();
    final confirmPassword = _confirmPasswordController.text.trim();

    if (name.isEmpty ||
        email.isEmpty ||
        password.isEmpty ||
        confirmPassword.isEmpty) {
      _showError('Please fill in all fields');
      return;
    }

    if (password != confirmPassword) {
      _showError('Passwords do not match');
      return;
    }

    if (password.length < 6) {
      _showError('Password must be at least 6 characters');
      return;
    }

    setState(() => _isLoading = true);

    try {
      final credential =
          await _authService.signUp(email: email, password: password);
      // Update the display name
      await credential.user?.updateDisplayName(name);

      // Save user data to Firestore
      final firestoreService = FirestoreService();
      await firestoreService.saveUserData(credential.user!.uid, {
        'name': name,
        'email': email,
        'phone': '',
        'paymentCard': {
          'brand': 'Visa',
          'last4': '4242',
          'expiry': '12/25',
          'isDefault': true,
        },
        'pushNotif': true,
        'emailNotif': true,
        'smsNotif': false,
        'orderUpdates': true,
        'promotions': true,
        'newArrivals': false,
        'priceDrops': true,
        'biometric': true,
        'faceId': false,
        'addresses': [
          {
            'label': 'HOME',
            'name': name,
            'address': '',
            'city': '',
            'phone': '',
            'isDefault': true,
          }
        ],
        'createdAt': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;
      Navigator.pushReplacementNamed(context, '/home');
    } on FirebaseAuthException catch (e) {
      _showError(_mapFirebaseError(e.code));
    } catch (e) {
      _showError('An unexpected error occurred');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: const Color.fromARGB(255, 117, 113, 31),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  String _mapFirebaseError(String code) {
    switch (code) {
      case 'email-already-in-use':
        return 'An account already exists with this email';
      case 'invalid-email':
        return 'Please enter a valid email address';
      case 'weak-password':
        return 'Password is too weak. Use at least 6 characters';
      case 'operation-not-allowed':
        return 'Email/password sign up is not enabled';
      default:
        return 'Sign up failed. Please try again';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.bgGradient),
        child: SafeArea(
          child: Stack(
            children: [
              SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 50, 16, 32),
                child: Column(
                  children: [
                    Text('Create Account',
                        style:
                            AppTextStyles.display(size: 28, letterSpacing: 6)),
                    const SizedBox(height: 8),
                    Text('Join Maison Couture House today',
                        style: AppTextStyles.body(
                            color: AppColors.grey, weight: FontWeight.w300)),
                    const SizedBox(height: 24),
                    Container(
                      decoration: AppDecorations.card(borderRadius: 24),
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          MaisonInput(
                              label: 'FULL NAME',
                              hint: 'John Doe',
                              controller: _nameController),
                          const SizedBox(height: 16),
                          MaisonInput(
                              label: 'EMAIL ADDRESS',
                              hint: 'your@email.com',
                              controller: _emailController,
                              keyboardType: TextInputType.emailAddress),
                          const SizedBox(height: 16),
                          MaisonInput(
                              label: 'PASSWORD',
                              hint: 'Create a strong password',
                              controller: _passwordController,
                              obscure: true),
                          const SizedBox(height: 16),
                          MaisonInput(
                              label: 'CONFIRM PASSWORD',
                              hint: 'Re-enter your password',
                              controller: _confirmPasswordController,
                              obscure: true),
                          const SizedBox(height: 20),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 20,
                                height: 20,
                                margin: const EdgeInsets.only(top: 2),
                                decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.8),
                                    borderRadius: BorderRadius.circular(4),
                                    border:
                                        Border.all(color: AppColors.border)),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: RichText(
                                  text: TextSpan(
                                    style: AppTextStyles.body(
                                        color: AppColors.grey, size: 13),
                                    children: [
                                      const TextSpan(text: 'I agree to the '),
                                      TextSpan(
                                          text: 'Terms & Conditions',
                                          style: AppTextStyles.body(
                                              color: AppColors.gold,
                                              weight: FontWeight.w500)),
                                      const TextSpan(text: ' and '),
                                      TextSpan(
                                          text: 'Privacy Policy',
                                          style: AppTextStyles.body(
                                              color: AppColors.gold,
                                              weight: FontWeight.w500)),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),
                          _isLoading
                              ? const SizedBox(
                                  height: 52,
                                  child: Center(
                                    child: CircularProgressIndicator(
                                      color: AppColors.gold,
                                    ),
                                  ),
                                )
                              : GoldButton(
                                  text: 'CREATE ACCOUNT',
                                  onTap: _handleSignUp,
                                ),
                          const SizedBox(height: 20),
                          Text('OR SIGN UP WITH',
                              style: AppTextStyles.label(
                                  color: AppColors.greyLight,
                                  letterSpacing: 2)),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(
                                child: _SocialBtn(label: 'Google'),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _SocialBtn(label: 'Apple'),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _SocialBtn(label: 'Facebook'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              // Back button top-left
              Positioned(
                left: 16,
                top: 8,
                child: GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Row(
                    children: [
                      const Icon(Icons.arrow_back_ios_new,
                          size: 16, color: AppColors.grey),
                      const SizedBox(width: 4),
                      Text('Back',
                          style: AppTextStyles.body(color: AppColors.grey)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
