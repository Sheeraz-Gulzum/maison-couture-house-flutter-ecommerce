import 'dart:async';

import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _fadeAnim;
  late Animation<double> _scaleAnim;
  Timer? _navigationTimer;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1200));
    _fadeAnim = Tween<double>(begin: 0, end: 1)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeIn));
    _scaleAnim = Tween<double>(begin: 0.85, end: 1.0)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOut));
    _ctrl.forward();

    _navigationTimer = Timer(const Duration(seconds: 3), () {
      if (mounted) Navigator.pushReplacementNamed(context, '/onboarding');
    });
  }

  @override
  void dispose() {
    _navigationTimer?.cancel();
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.bgGradient),
        child: FadeTransition(
          opacity: _fadeAnim,
          child: ScaleTransition(
            scale: _scaleAnim,
            child: Stack(
              children: [
                // Decorative circles
                Positioned(
                  left: -20,
                  top: 100,
                  child: Opacity(
                    opacity: 0.08,
                    child: Container(
                      width: 180,
                      height: 180,
                      decoration: const BoxDecoration(
                        gradient: AppColors.goldGradient,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  right: -30,
                  bottom: 200,
                  child: Opacity(
                    opacity: 0.05,
                    child: Container(
                      width: 140,
                      height: 140,
                      decoration: const BoxDecoration(
                        color: AppColors.grey,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ),
                // Center content
                Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Gold glow circle
                      Transform.translate(
                        offset: const Offset(0, 24),
                        child: Opacity(
                          opacity: 0.4,
                          child: Container(
                            width: 150,
                            height: 150,
                            decoration: const BoxDecoration(
                              gradient: AppColors.goldGradient,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                      ),
                      // MC monogram
                      SizedBox(
                        width: 100,
                        height: 100,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Transform.translate(
                              offset: const Offset(0, -12),
                              child: Text('M',
                                  style: const TextStyle(
                                    fontFamily: 'Cormorant Garamond',
                                    fontSize: 32,
                                    fontWeight: FontWeight.w400,
                                    color: AppColors.dark,
                                  )),
                            ),
                            Transform.translate(
                              offset: const Offset(0, 10),
                              child: Text('C',
                                  style: const TextStyle(
                                    fontFamily: 'Cormorant Garamond',
                                    fontSize: 32,
                                    fontWeight: FontWeight.w400,
                                    color: AppColors.dark,
                                  )),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'MAISON',
                        style: const TextStyle(
                          fontFamily: 'Cormorant Garamond',
                          fontSize: 28,
                          fontWeight: FontWeight.w300,
                          color: AppColors.dark,
                          letterSpacing: 8.4,
                          height: 1.5,
                        ),
                      ),
                      Text(
                        'Couture',
                        style: const TextStyle(
                          fontFamily: 'Cormorant Garamond',
                          fontSize: 24,
                          fontWeight: FontWeight.w400,
                          color: AppColors.dark,
                          letterSpacing: 6,
                          height: 1.5,
                        ),
                      ),
                      Text(
                        'House',
                        style: const TextStyle(
                          fontFamily: 'Cormorant Garamond',
                          fontSize: 20,
                          fontWeight: FontWeight.w300,
                          color: AppColors.dark,
                          letterSpacing: 4,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'HAUTE COUTURE',
                        style: AppTextStyles.label(letterSpacing: 2.75),
                      ),
                    ],
                  ),
                ),
                // Bottom dots
                Positioned(
                  bottom: 55,
                  left: 0,
                  right: 0,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Opacity(
                        opacity: 0.52,
                        child: Container(
                          width: 9,
                          height: 9,
                          margin: const EdgeInsets.symmetric(horizontal: 3),
                          decoration: const BoxDecoration(
                              color: AppColors.gold, shape: BoxShape.circle),
                        ),
                      ),
                      Container(
                        width: 10,
                        height: 10,
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        decoration: const BoxDecoration(
                            color: AppColors.gold, shape: BoxShape.circle),
                      ),
                      Container(
                        width: 10,
                        height: 10,
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        decoration: const BoxDecoration(
                            color: AppColors.gold, shape: BoxShape.circle),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  bottom: 25,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: Text('EST. 2025',
                        style: AppTextStyles.label(
                            color: const Color(0xFF8B8B8B),
                            size: 9,
                            letterSpacing: 1.8)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
