import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/shared_widget.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageCtrl = PageController();
  int _currentPage = 0;

  final List<_OnboardData> _pages = const [
    _OnboardData(
      tag: 'DISCOVER FASHION',
      title: 'Latest Trends',
      desc:
          'Explore the newest collections from top designers and stay ahead of the curve with exclusive pieces',
      imageAsset: 'assets/images/onboarding1.jpeg',
    ),
    _OnboardData(
      tag: 'SEAMLESS EXPERIENCE',
      title: 'Easy Shopping',
      desc:
          'Browse, select, and purchase your favorite items with our intuitive and elegant shopping interface',
      imageAsset: 'assets/images/onboarding2.jpeg',
    ),
    _OnboardData(
      tag: 'PREMIUM SERVICE',
      title: 'Fast Delivery',
      desc:
          'Receive your luxury fashion pieces with express delivery and white-glove service to your door',
      imageAsset: 'assets/images/onboarding3.jpeg',
    ),
  ];

  void _next() {
    if (_currentPage < _pages.length - 1) {
      _pageCtrl.nextPage(
          duration: const Duration(milliseconds: 350), curve: Curves.easeInOut);
    } else {
      Navigator.pushReplacementNamed(context, '/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.bgGradient),
        child: Stack(
          children: [
            // Decorative bg blobs
            Positioned(
              left: 0,
              top: 60,
              child: Opacity(
                opacity: 0.08,
                child: Container(
                    width: 140,
                    height: 140,
                    decoration: const BoxDecoration(
                        gradient: AppColors.goldGradient,
                        shape: BoxShape.circle)),
              ),
            ),
            Positioned(
              right: 0,
              bottom: 220,
              child: Opacity(
                opacity: 0.05,
                child: Container(
                    width: 120,
                    height: 120,
                    decoration: const BoxDecoration(
                        color: AppColors.grey, shape: BoxShape.circle)),
              ),
            ),
            SafeArea(
              child: Column(
                children: [
                  // Top bar
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                    child: Row(
                      children: [
                        const MaisonLogo(size: 0.85),
                        const Spacer(),
                        GestureDetector(
                          onTap: () =>
                              Navigator.pushReplacementNamed(context, '/login'),
                          child: Text('SKIP',
                              style: AppTextStyles.label(
                                  color: AppColors.grey, letterSpacing: 1)),
                        ),
                      ],
                    ),
                  ),
                  // PageView
                  Expanded(
                    child: PageView.builder(
                      controller: _pageCtrl,
                      onPageChanged: (i) => setState(() => _currentPage = i),
                      itemCount: _pages.length,
                      itemBuilder: (context, i) =>
                          _OnboardPage(data: _pages[i]),
                    ),
                  ),
                  // Dots
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      _pages.length,
                      (i) => AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        width: _currentPage == i ? 32 : 8,
                        height: 8,
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        decoration: BoxDecoration(
                          gradient: _currentPage == i
                              ? AppColors.goldGradientReverse
                              : null,
                          color: _currentPage == i
                              ? null
                              : AppColors.border.withOpacity(0.5),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  // NEXT button
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
                    child: GoldButton(
                      text: _currentPage == _pages.length - 1
                          ? 'GET STARTED'
                          : 'NEXT',
                      onTap: _next,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OnboardPage extends StatelessWidget {
  final _OnboardData data;
  const _OnboardPage({required this.data});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned.fill(
                      top: 16,
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(color: AppColors.border),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x26000000),
                              blurRadius: 40,
                              offset: Offset(0, 18),
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(24),
                          child: Image.asset(
                            data.imageAsset,
                            fit: BoxFit.cover,
                            alignment: Alignment.topCenter,
                            errorBuilder: (_, __, ___) => Container(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    AppColors.cream,
                                    AppColors.border,
                                  ],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                borderRadius: BorderRadius.circular(24),
                              ),
                              child: const Center(
                                child: Icon(
                                  Icons.image,
                                  size: 60,
                                  color: AppColors.gold,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      right: 14,
                      top: 0,
                      child: Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.9),
                          shape: BoxShape.circle,
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x19000000),
                              blurRadius: 12,
                              offset: Offset(0, 4),
                            ),
                          ],
                        ),
                        child: const Center(
                          child: Icon(
                            Icons.favorite_outline,
                            size: 22,
                            color: AppColors.dark,
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: 24),
          Text(data.tag,
              style:
                  AppTextStyles.label(color: AppColors.gold, letterSpacing: 3)),
          const SizedBox(height: 8),
          Text(data.title,
              style: AppTextStyles.display(size: 32, letterSpacing: 4)),
          const SizedBox(height: 12),
          Text(
            data.desc,
            textAlign: TextAlign.center,
            style: AppTextStyles.body(
                color: AppColors.grey, size: 14, weight: FontWeight.w300),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _OnboardData {
  final String tag;
  final String title;
  final String desc;
  final String imageAsset;

  const _OnboardData({
    required this.tag,
    required this.title,
    required this.desc,
    required this.imageAsset,
  });
}
