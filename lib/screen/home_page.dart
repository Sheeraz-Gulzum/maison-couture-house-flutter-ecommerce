import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../theme/app_theme.dart';
import '../widgets/shared_widget.dart';
import '../services/firestore_service.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _navIndex = 0;

  final List<Map<String, String>> _categories = [
    {'label': 'All', 'image': ''},
    {'label': 'Women', 'image': 'assets/images/home2.jpeg'},
    {'label': 'Men', 'image': 'assets/images/home3.jpeg'},
    {'label': 'Shoes', 'image': 'assets/images/home4.jpeg'},
    {'label': 'Bags', 'image': 'assets/images/home5.jpeg'},
    {'label': 'Jewelry', 'image': 'assets/images/home6.jpeg'},
    {'label': 'Access.', 'image': 'assets/images/home7.jpeg'},
    {'label': 'Kids', 'image': 'assets/images/home8.jpeg'},
  ];

  void _onNavTap(int index) {
    setState(() => _navIndex = index);
    switch (index) {
      case 1:
        Navigator.pushNamed(context, '/category');
        break;
      case 2:
        Navigator.pushNamed(context, '/wishlist');
        break;
      case 3:
        Navigator.pushNamed(context, '/profile');
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: MaisonAppBar(
        onCartTap: () => Navigator.pushNamed(context, '/cart'),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── HERO BANNER ──────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: GestureDetector(
                onTap: () => Navigator.pushNamed(context, '/productListing'),
                child: Container(
                  height: 168,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x14000000),
                        blurRadius: 24,
                        offset: Offset(0, 8),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: Stack(
                      children: [
                        Image.asset(
                          'assets/images/home1.jpeg',
                          width: double.infinity,
                          height: double.infinity,
                          fit: BoxFit.cover,
                          alignment: Alignment.topCenter,
                          errorBuilder: (_, __, ___) => Container(
                            decoration: const BoxDecoration(
                              gradient: AppColors.goldGradient,
                            ),
                          ),
                        ),
                        Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                Colors.black.withOpacity(0.2),
                                Colors.black.withOpacity(0.6),
                              ],
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'NEW SEASON',
                                style: AppTextStyles.label(
                                  color: AppColors.goldLight,
                                  letterSpacing: 3,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Winter Collection',
                                style: AppTextStyles.display(
                                  color: Colors.white,
                                  size: 24,
                                  letterSpacing: 4,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Discover exclusive pieces with up to 40% off',
                                style: AppTextStyles.body(
                                  color: Colors.white,
                                  weight: FontWeight.w300,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  gradient: AppColors.goldGradientReverse,
                                  borderRadius: BorderRadius.circular(10),
                                  boxShadow: const [
                                    BoxShadow(
                                      color: Color(0x66D4AF37),
                                      blurRadius: 12,
                                      offset: Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: Text(
                                  'SHOP NOW',
                                  style: AppTextStyles.button(size: 12),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // ── CATEGORIES ROW ────────────────────────────────────────────
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: SectionHeader(
                title: 'CATEGORIES',
                actionText: 'View All',
                onAction: () => Navigator.pushNamed(context, '/category'),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 100,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: _categories.length,
                itemBuilder: (context, i) {
                  final cat = _categories[i];
                  final isAll = cat['label'] == 'All';
                  return GestureDetector(
                    onTap: () => Navigator.pushNamed(context, '/category'),
                    child: Container(
                      width: 82,
                      margin: const EdgeInsets.only(right: 8),
                      decoration: BoxDecoration(
                        gradient: isAll
                            ? const LinearGradient(
                                colors: [Color(0x19F4E4C1), Color(0x19D4AF37)],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              )
                            : null,
                        color: isAll ? null : AppColors.cardBg,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isAll ? AppColors.gold : AppColors.border,
                          width: 1,
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (isAll)
                            Container(
                              width: 48,
                              height: 48,
                              decoration: const BoxDecoration(
                                gradient: AppColors.goldGradient,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.grid_view,
                                size: 22,
                                color: AppColors.dark,
                              ),
                            )
                          else
                            ClipOval(
                              child: Image.asset(
                                cat['image']!,
                                width: 48,
                                height: 48,
                                fit: BoxFit.cover,
                                alignment: Alignment.topCenter,
                                errorBuilder: (_, __, ___) => Container(
                                  width: 48,
                                  height: 48,
                                  color: AppColors.cream,
                                  child: const Icon(
                                    Icons.category,
                                    size: 22,
                                    color: AppColors.gold,
                                  ),
                                ),
                              ),
                            ),
                          const SizedBox(height: 6),
                          Text(
                            cat['label']!,
                            style: AppTextStyles.label(
                              color: isAll ? AppColors.dark : AppColors.grey,
                              size: 11,
                              letterSpacing: 1,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

            // ── TRENDING NOW ──────────────────────────────────────────────
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: SectionHeader(
                title: 'TRENDING NOW',
                actionText: 'View All',
                onAction: () => Navigator.pushNamed(context, '/productListing'),
              ),
            ),
            const SizedBox(height: 12),
            StreamBuilder<QuerySnapshot>(
              stream: FirestoreService().getProductsStream(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(32),
                      child: CircularProgressIndicator(color: AppColors.gold),
                    ),
                  );
                }

                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Text('No products found',
                          style: AppTextStyles.body()),
                    ),
                  );
                }

                final products = snapshot.data!.docs;

                return GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: 0.56,
                  ),
                  itemCount: products.length,
                  itemBuilder: (context, i) {
                    final p = products[i].data() as Map<String, dynamic>;
                    p['id'] = products[i].id;
                    final originalPrice = p['originalPrice'] ?? p['original'];

                    return ProductCard(
                      name: p['name'] ?? '',
                      price: _priceText(p['price']),
                      originalPrice: originalPrice != null
                          ? _priceText(originalPrice)
                          : null,
                      discount: p['discount'],
                      imageUrl: p['image'],
                      rating: (p['rating'] ?? 0.0).toDouble(),
                      reviewCount: p['reviewCount'] ?? p['reviews'] ?? 0,
                      onTap: () => Navigator.pushNamed(
                        context,
                        '/productDetails',
                        arguments: p,
                      ),
                      onAddToCart: () async {
                        final user = FirebaseAuth.instance.currentUser;
                        if (user != null) {
                          await FirestoreService().addToCart(user.uid, p);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Added to cart')),
                          );
                        } else {
                          Navigator.pushNamed(context, '/login');
                        }
                      },
                      onAddToWishlist: () async {
                        final user = FirebaseAuth.instance.currentUser;
                        if (user != null) {
                          await FirestoreService().addToWishlist(user.uid, p);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Added to wishlist')),
                          );
                        } else {
                          Navigator.pushNamed(context, '/login');
                        }
                      },
                    );
                  },
                );
              },
            ),

            // ── SHOP BY BRAND ─────────────────────────────────────────────
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: SectionHeader(title: 'SHOP BY BRAND'),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 3,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                childAspectRatio: 1.6,
                children:
                    ['CHANEL', 'DIOR', 'GUCCI', 'PRADA', 'VERSACE', 'HERMÈS']
                        .map(
                          (brand) => Container(
                            decoration: AppDecorations.card(borderRadius: 12),
                            child: Center(
                              child: Text(
                                brand,
                                style: AppTextStyles.display(
                                  size: 11,
                                  letterSpacing: 2,
                                ),
                              ),
                            ),
                          ),
                        )
                        .toList(),
              ),
            ),
            const SizedBox(height: 90), // nav bar space
          ],
        ),
      ),
      bottomNavigationBar: MaisonBottomNav(
        currentIndex: _navIndex,
        onTap: _onNavTap,
      ),
    );
  }
}

String _priceText(dynamic value) {
  final text = value?.toString() ?? '';
  return text.startsWith('LKR') ? text : 'LKR $text';
}
