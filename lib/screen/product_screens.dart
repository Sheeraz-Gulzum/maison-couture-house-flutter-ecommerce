import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../theme/app_theme.dart';
import '../widgets/shared_widget.dart';
import '../services/data_migration.dart';
import '../services/firestore_service.dart';

// ══════════════════════════ CATEGORY PAGE ═════════════════════════════════
class CategoryPage extends StatefulWidget {
  const CategoryPage({super.key});

  @override
  State<CategoryPage> createState() => _CategoryPageState();
}

class _CategoryPageState extends State<CategoryPage> {
  int _navIndex = 1;
  final List<Map<String, dynamic>> _cats = [
    {
      'name': 'Women',
      'count': '245 Items',
      'image': 'assets/images/home2.jpeg'
    },
    {'name': 'Men', 'count': '189 Items', 'image': 'assets/images/home3.jpeg'},
    {
      'name': 'Shoes',
      'count': '156 Items',
      'image': 'assets/images/home4.jpeg'
    },
    {'name': 'Bags', 'count': '98 Items', 'image': 'assets/images/home5.jpeg'},
    {
      'name': 'Jewelry',
      'count': '134 Items',
      'image': 'assets/images/home6.jpeg'
    },
    {
      'name': 'Accessories',
      'count': '87 Items',
      'image': 'assets/images/home7.jpeg'
    },
    {
      'name': 'Kids Collection',
      'count': '112 Items',
      'image': 'assets/images/home8.jpeg',
      'wide': true
    },
  ];

  void _onNavTap(int i) {
    setState(() => _navIndex = i);
    switch (i) {
      case 0:
        Navigator.pushReplacementNamed(context, '/home');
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
      backgroundColor: AppColors.border,
      body: CustomScrollView(
        slivers: [
          // Header
          SliverToBoxAdapter(
            child: Container(
              color: Colors.white.withOpacity(0.95),
              child: SafeArea(
                child: Column(children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 10),
                    child: Row(children: [
                      const MaisonLogo(),
                      const Spacer(),
                      GestureDetector(
                        onTap: () => Navigator.pushNamed(context, '/cart'),
                        child: const Icon(Icons.shopping_bag_outlined,
                            size: 22, color: AppColors.dark),
                      ),
                      const SizedBox(width: 16),
                      const Icon(Icons.person_outline,
                          size: 22, color: AppColors.dark),
                    ]),
                  ),
                  // Search bar
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                    child: Container(
                      height: 48,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.8),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(children: [
                        const SizedBox(width: 16),
                        const Icon(Icons.search,
                            color: AppColors.grey, size: 20),
                        const SizedBox(width: 8),
                        Text('Search luxury fashion...',
                            style: AppTextStyles.body(color: AppColors.grey)),
                      ]),
                    ),
                  ),
                ]),
              ),
            ),
          ),
          // Title
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 4),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Shop by Category',
                        style:
                            AppTextStyles.heading(size: 22, letterSpacing: 3)),
                    const SizedBox(height: 4),
                    Text('Discover our curated collections of luxury fashion',
                        style: AppTextStyles.body(
                            color: AppColors.grey, weight: FontWeight.w300)),
                  ]),
            ),
          ),
          // Grid
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            sliver: SliverGrid(
              delegate: SliverChildBuilderDelegate(
                (context, i) {
                  final cat = _cats[i];
                  final isWide = cat['wide'] == true;
                  if (isWide) return const SizedBox.shrink();
                  return _CategoryCard(cat: cat);
                },
                childCount: _cats.length - 1,
              ),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                childAspectRatio: 0.96,
              ),
            ),
          ),
          // Kids full width
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: _CategoryCard(cat: _cats.last, height: 200),
            ),
          ),
          // Featured collections banner
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 80),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0x19D4AF37), Color(0x19F4E4C1)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.gold),
                ),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('FEATURED COLLECTIONS',
                          style: AppTextStyles.heading(
                              size: 14, letterSpacing: 3)),
                      const SizedBox(height: 6),
                      Text('Discover our handpicked seasonal favorites',
                          style: AppTextStyles.body(
                              color: AppColors.grey, weight: FontWeight.w300)),
                    ]),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar:
          MaisonBottomNav(currentIndex: _navIndex, onTap: _onNavTap),
    );
  }
}

class _CategoryCard extends StatelessWidget {
  final Map<String, dynamic> cat;
  final double? height;
  const _CategoryCard({required this.cat, this.height});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, '/productListing'),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Container(
          height: height ?? 180,
          decoration: BoxDecoration(
            boxShadow: const [
              BoxShadow(
                  color: Color(0x0F000000),
                  blurRadius: 16,
                  offset: Offset(0, 4))
            ],
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(
                cat['image'],
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  decoration:
                      const BoxDecoration(gradient: AppColors.goldGradient),
                ),
              ),
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.black.withOpacity(0.6),
                      Colors.black.withOpacity(0.2)
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('EXPLORE',
                        style: AppTextStyles.label(
                            color: AppColors.goldLight, letterSpacing: 2)),
                    const SizedBox(height: 4),
                    Text(cat['name'],
                        style: AppTextStyles.display(
                            color: Colors.white, size: 20, letterSpacing: 3)),
                    const Spacer(),
                    Text(cat['count'],
                        style: AppTextStyles.body(
                            color: Colors.white,
                            size: 11,
                            weight: FontWeight.w300)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ══════════════════════════ PRODUCT LISTING ═══════════════════════════════
class ProductListingPage extends StatelessWidget {
  const ProductListingPage({super.key});

  @override
  Widget build(BuildContext context) {
    final firestoreService = FirestoreService();

    return StreamBuilder<QuerySnapshot>(
      stream: firestoreService.getProductsStream(),
      builder: (context, snapshot) {
        final isLoading = snapshot.connectionState == ConnectionState.waiting;
        final docs = snapshot.data?.docs ?? [];
        final products = docs.isEmpty
            ? DummyData.products
                .map((product) => Map<String, dynamic>.from(product))
                .toList()
            : docs.map((doc) {
                final product = doc.data() as Map<String, dynamic>;
                return {'id': doc.id, ...product};
              }).toList();
        return Scaffold(
          backgroundColor: AppColors.background,
          body: CustomScrollView(
            slivers: [
              // Header
              SliverAppBar(
                backgroundColor: Colors.white.withOpacity(0.95),
                floating: true,
                snap: true,
                elevation: 0,
                leading: GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    margin: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.8),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: const Icon(Icons.arrow_back_ios_new,
                        size: 16, color: AppColors.dark),
                  ),
                ),
                title: const MaisonLogo(),
                actions: [
                  IconButton(
                      icon: const Icon(Icons.shopping_bag_outlined,
                          color: AppColors.dark),
                      onPressed: () => Navigator.pushNamed(context, '/cart')),
                ],
                bottom: PreferredSize(
                  preferredSize: const Size.fromHeight(50),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
                    child: Container(
                      height: 44,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.8),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(children: [
                        const SizedBox(width: 12),
                        const Icon(Icons.search,
                            color: AppColors.grey, size: 18),
                        const SizedBox(width: 8),
                        Text('Search luxury fashion...',
                            style: AppTextStyles.body(color: AppColors.grey)),
                      ]),
                    ),
                  ),
                ),
              ),
              // Title + filter
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('All Products',
                            style: AppTextStyles.heading(
                                size: 20, letterSpacing: 3)),
                        const SizedBox(height: 4),
                        Text(
                            isLoading
                                ? 'Loading products...'
                                : '${products.length} items available',
                            style: AppTextStyles.label(
                                size: 11, weight: FontWeight.w300)),
                        const SizedBox(height: 12),
                        Row(children: [
                          Expanded(
                              child:
                                  _FilterBtn(icon: Icons.sort, label: 'Sort')),
                          const SizedBox(width: 8),
                          Expanded(
                              child: _FilterBtn(
                                  icon: Icons.tune, label: 'Filter')),
                        ]),
                      ]),
                ),
              ),
              // Grid
              if (isLoading)
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.all(40),
                    child: Center(
                      child: CircularProgressIndicator(color: AppColors.gold),
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(12, 4, 12, 80),
                  sliver: SliverGrid(
                    delegate: SliverChildBuilderDelegate(
                      (context, i) {
                        final p = products[i];
                        final originalPrice =
                            p['originalPrice'] ?? p['original'];
                        return ProductCard(
                          name: p['name'] ?? '',
                          price: _priceText(p['price']),
                          originalPrice: originalPrice != null
                              ? _priceText(originalPrice)
                              : null,
                          discount: p['discount']?.toString(),
                          imageUrl: p['image']?.toString(),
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
                              await firestoreService.addToCart(user.uid, p);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: const Text('Added to cart'),
                                  backgroundColor: AppColors.gold,
                                  duration: const Duration(seconds: 1),
                                ),
                              );
                            }
                          },
                          onAddToWishlist: () async {
                            final user = FirebaseAuth.instance.currentUser;
                            if (user != null) {
                              await firestoreService.addToWishlist(user.uid, p);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: const Text('Added to wishlist'),
                                  backgroundColor: AppColors.gold,
                                  duration: const Duration(seconds: 1),
                                ),
                              );
                            }
                          },
                        );
                      },
                      childCount: products.length,
                    ),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 10,
                      crossAxisSpacing: 10,
                      childAspectRatio: 0.56,
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _FilterBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  const _FilterBtn({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 44,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.8),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        Icon(icon, size: 16, color: AppColors.dark),
        const SizedBox(width: 8),
        Text(label,
            style: AppTextStyles.body(size: 12, weight: FontWeight.w500)),
        const SizedBox(width: 8),
        const Icon(Icons.keyboard_arrow_down, size: 14, color: AppColors.dark),
      ]),
    );
  }
}

// ══════════════════════════ PRODUCT DETAILS ════════════════════════════════
class ProductDetailsPage extends StatefulWidget {
  const ProductDetailsPage({super.key});

  @override
  State<ProductDetailsPage> createState() => _ProductDetailsPageState();
}

class _ProductDetailsPageState extends State<ProductDetailsPage> {
  String _selectedSize = 'M';
  String _selectedColor = 'Deep Red';

  final List<String> _sizes = ['XS', 'S', 'M', 'L', 'XL', 'XXL'];
  final List<Map<String, dynamic>> _colors = [
    {'name': 'Deep Red', 'color': const Color(0xFF630707)},
    {'name': 'Cream', 'color': const Color(0xFFF4E4C1)},
    {'name': 'Gold', 'color': AppColors.gold},
    {'name': 'Beige', 'color': AppColors.border},
  ];

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments;
    final product = args is Map<String, dynamic> ? args : <String, dynamic>{};
    final hasProduct = product.isNotEmpty;
    final name = (product['name'] ?? 'Silk Evening Dress').toString();
    final category = (product['category'] ?? 'PREMIUM COLLECTION').toString();
    final image = (product['image'] ?? 'assets/images/home9.jpeg').toString();
    final price = _asInt(product['price'], 24300);
    final originalValue = product['originalPrice'] ?? product['original'];
    final originalPrice = originalValue != null
        ? _asInt(originalValue, price)
        : hasProduct
            ? price
            : 30000;
    final rating = _asDouble(product['rating'], 4.8);
    final reviewCount =
        _asInt(product['reviewCount'] ?? product['reviews'], 124);
    final discount = product['discount']?.toString();
    final savingPercent = originalPrice > price
        ? (((originalPrice - price) / originalPrice) * 100).round()
        : 0;

    return Scaffold(
      backgroundColor: AppColors.border,
      body: CustomScrollView(
        slivers: [
          // Image header
          SliverAppBar(
            expandedHeight: 380,
            pinned: true,
            backgroundColor: Colors.white,
            leading: GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                margin: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.8),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                ),
                child: const Icon(Icons.arrow_back_ios_new,
                    size: 16, color: AppColors.dark),
              ),
            ),
            title: Text('Product Details',
                style: AppTextStyles.display(size: 16, letterSpacing: 2)),
            actions: [
              Container(
                margin: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.8),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                ),
                child: IconButton(
                  icon: const Icon(Icons.favorite_outline,
                      size: 18, color: AppColors.dark),
                  onPressed: () async {
                    final user = FirebaseAuth.instance.currentUser;
                    if (user == null) {
                      Navigator.pushNamed(context, '/login');
                      return;
                    }

                    await FirestoreService().addToWishlist(user.uid, {
                      ...product,
                      'name': name,
                      'category': category,
                      'image': image,
                      'price': price,
                      'originalPrice': originalPrice,
                      'rating': rating,
                      'reviewCount': reviewCount,
                    });
                    if (!mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Added to wishlist')),
                    );
                  },
                ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  _ProductHeroImage(image: image),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(colors: [
                        Colors.black.withOpacity(0.2),
                        Colors.transparent
                      ]),
                    ),
                  ),
                  if (discount != null && discount.isNotEmpty)
                    Positioned(
                        top: 100,
                        left: 14,
                        child: DiscountBadge(text: discount)),
                  Positioned(
                    top: 100,
                    left: 100,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                          color: AppColors.gold.withOpacity(0.9),
                          borderRadius: BorderRadius.circular(8)),
                      child: Text('BESTSELLER',
                          style: AppTextStyles.label(
                              color: Colors.white, letterSpacing: 1, size: 10)),
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Details
          SliverToBoxAdapter(
            child: Container(
              color: AppColors.background,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(category.toUpperCase(),
                          style: AppTextStyles.label(letterSpacing: 2)),
                      const SizedBox(height: 4),
                      Text(name,
                          style: AppTextStyles.display(
                              size: 24, letterSpacing: 2)),
                      const SizedBox(height: 8),
                      Row(children: [
                        const Icon(Icons.star, size: 16, color: AppColors.gold),
                        const SizedBox(width: 4),
                        Text(rating.toStringAsFixed(1),
                            style: AppTextStyles.body(
                                weight: FontWeight.w500, size: 13)),
                        Text(' ($reviewCount reviews)',
                            style: AppTextStyles.body(
                                color: AppColors.greyLight, size: 12)),
                      ]),
                      const SizedBox(height: 12),
                      Row(
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            Text('LKR ${_formatPrice(price)}',
                                style: AppTextStyles.price(size: 28)),
                            if (originalPrice > price) ...[
                              const SizedBox(width: 12),
                              Text('LKR ${_formatPrice(originalPrice)}',
                                  style: AppTextStyles.body(
                                          color: AppColors.greyLight, size: 16)
                                      .copyWith(
                                          decoration:
                                              TextDecoration.lineThrough)),
                              const SizedBox(width: 12),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                    color: AppColors.gold.withOpacity(0.15),
                                    borderRadius: BorderRadius.circular(6)),
                                child: Text('Save $savingPercent%',
                                    style: AppTextStyles.label(
                                        color: AppColors.gold,
                                        letterSpacing: 0,
                                        size: 11)),
                              ),
                            ],
                          ]),
                      const SizedBox(height: 20),
                      const Divider(color: AppColors.border),
                      // Size selector
                      const SizedBox(height: 12),
                      Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('SELECT SIZE',
                                style: AppTextStyles.heading(size: 13)),
                            Text('SIZE GUIDE',
                                style: AppTextStyles.label(
                                    color: AppColors.gold,
                                    letterSpacing: 1,
                                    size: 11)),
                          ]),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: _sizes.map((size) {
                          final selected = _selectedSize == size;
                          return GestureDetector(
                            onTap: () => setState(() => _selectedSize = size),
                            child: Container(
                              width: 56,
                              height: 44,
                              decoration: BoxDecoration(
                                color: selected
                                    ? AppColors.gold.withOpacity(0.2)
                                    : AppColors.cardBg,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                    color: selected
                                        ? AppColors.gold
                                        : AppColors.border),
                              ),
                              child: Center(
                                child: Text(size,
                                    style: AppTextStyles.body(
                                        color: selected
                                            ? AppColors.dark
                                            : AppColors.grey,
                                        weight: FontWeight.w500,
                                        size: 13)),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 20),
                      // Color selector
                      Text('SELECT COLOR',
                          style: AppTextStyles.heading(size: 13)),
                      const SizedBox(height: 12),
                      Row(
                        children: _colors.map((c) {
                          final selected = _selectedColor == c['name'];
                          return GestureDetector(
                            onTap: () =>
                                setState(() => _selectedColor = c['name']),
                            child: Column(children: [
                              Container(
                                width: 48,
                                height: 48,
                                margin: const EdgeInsets.only(right: 12),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: selected
                                      ? Border.all(
                                          color: AppColors.gold, width: 2)
                                      : Border.all(color: Colors.transparent),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(4),
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: c['color'],
                                      shape: BoxShape.circle,
                                      border: Border.all(color: Colors.black12),
                                    ),
                                  ),
                                ),
                              ),
                              Text(c['name'],
                                  style: AppTextStyles.label(
                                      color: selected
                                          ? AppColors.dark
                                          : AppColors.grey,
                                      size: 10,
                                      letterSpacing: 0)),
                            ]),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 20),
                      const Divider(color: AppColors.border),
                      // Description
                      const SizedBox(height: 12),
                      Text('DESCRIPTION',
                          style: AppTextStyles.heading(size: 13)),
                      const SizedBox(height: 10),
                      Text(
                        'Indulge in timeless elegance with our exquisite $name. Crafted with luxury materials, this piece features a flattering silhouette and refined finishing. The design showcases meticulous attention to detail for a polished Maison Couture look.',
                        style: AppTextStyles.body(
                                color: AppColors.grey,
                                weight: FontWeight.w300,
                                size: 13)
                            .copyWith(height: 1.62),
                      ),
                      const SizedBox(height: 12),
                      ...[
                        '100% Pure Mulberry Silk',
                        'Hand-finished seams and details',
                        'Dry clean only',
                        'Made in Italy',
                        'Free shipping and returns',
                      ].map((point) => Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Row(children: [
                              const Icon(Icons.check_circle_outline,
                                  size: 16, color: AppColors.gold),
                              const SizedBox(width: 8),
                              Text(point,
                                  style: AppTextStyles.body(
                                      color: AppColors.grey, size: 12)),
                            ]),
                          )),
                      const SizedBox(height: 100),
                    ]),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: const [
            BoxShadow(
                color: Color(0x14000000), blurRadius: 20, offset: Offset(0, -4))
          ],
        ),
        child: GoldButton(
          text: 'ADD TO CART',
          onTap: () async {
            final user = FirebaseAuth.instance.currentUser;
            if (user == null) {
              Navigator.pushNamed(context, '/cart');
              return;
            }

            await FirestoreService().addToCart(user.uid, {
              ...product,
              'name': name,
              'category': category,
              'image': image,
              'price': price,
              'originalPrice': originalPrice,
              'rating': rating,
              'reviewCount': reviewCount,
            });
            if (!mounted) return;
            Navigator.pushNamed(context, '/cart');
          },
          leading: const Icon(Icons.shopping_bag_outlined,
              size: 18, color: AppColors.dark),
        ),
      ),
    );
  }

  int _asInt(dynamic value, int fallback) {
    if (value is int) return value;
    if (value is num) return value.round();
    final text = value?.toString().replaceAll(RegExp(r'[^0-9]'), '') ?? '';
    return int.tryParse(text) ?? fallback;
  }

  double _asDouble(dynamic value, double fallback) {
    if (value is double) return value;
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '') ?? fallback;
  }

  String _formatPrice(int value) {
    final text = value.toString();
    final buffer = StringBuffer();
    for (var i = 0; i < text.length; i++) {
      final position = text.length - i;
      buffer.write(text[i]);
      if (position > 1 && position % 3 == 1) {
        buffer.write(',');
      }
    }
    return buffer.toString();
  }
}

String _priceText(dynamic value) {
  final text = value?.toString() ?? '';
  return text.startsWith('LKR') ? text : 'LKR $text';
}

class _ProductHeroImage extends StatelessWidget {
  final String image;

  const _ProductHeroImage({required this.image});

  @override
  Widget build(BuildContext context) {
    final resolvedImage = _resolveProductImage(image);

    if (resolvedImage == null) {
      return _placeholder();
    }

    if (resolvedImage.startsWith('http')) {
      return Image.network(
        resolvedImage,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _placeholder(),
      );
    }

    return Image.asset(
      resolvedImage,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => _placeholder(),
    );
  }

  String? _resolveProductImage(String value) {
    final image = value.trim().replaceAll('\\', '/');
    if (image.isEmpty) return null;

    final normalized = image.startsWith('/') ? image.substring(1) : image;
    if (normalized.startsWith('http') || normalized.startsWith('assets/')) {
      return normalized;
    }
    if (normalized.startsWith('images/')) {
      return 'assets/$normalized';
    }
    return 'assets/images/$normalized';
  }

  Widget _placeholder() {
    return Container(
      decoration: const BoxDecoration(gradient: AppColors.goldGradient),
    );
  }
}
