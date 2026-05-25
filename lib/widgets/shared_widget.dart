import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

// ─────────────────────────── LOGO WIDGET ──────────────────────────────────
class MaisonLogo extends StatelessWidget {
  final double size;
  const MaisonLogo({super.key, this.size = 1.0});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox(
          width: 34 * size,
          height: 34 * size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Transform.translate(
                offset: Offset(0, -4 * size),
                child: Text('M',
                    style: TextStyle(
                        fontFamily: 'Cormorant Garamond',
                        fontSize: 11 * size,
                        color: AppColors.dark,
                        fontWeight: FontWeight.w400)),
              ),
              Transform.translate(
                offset: Offset(0, 4 * size),
                child: Text('C',
                    style: TextStyle(
                        fontFamily: 'Cormorant Garamond',
                        fontSize: 11 * size,
                        color: AppColors.dark,
                        fontWeight: FontWeight.w400)),
              ),
            ],
          ),
        ),
        const SizedBox(width: 4),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('MAISON',
                style:
                    AppTextStyles.display(size: 16 * size, letterSpacing: 3)),
            Text('COUTURE HOUSE',
                style: AppTextStyles.label(size: 9 * size, letterSpacing: 2)),
          ],
        ),
      ],
    );
  }
}

// ─────────────────────────── APP BAR ──────────────────────────────────────
class MaisonAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String? title;
  final bool showLogo;
  final bool showBack;
  final bool showCart;
  final bool showSearch;
  final VoidCallback? onCartTap;
  final VoidCallback? onBackTap;

  const MaisonAppBar({
    super.key,
    this.title,
    this.showLogo = true,
    this.showBack = false,
    this.showCart = true,
    this.showSearch = true,
    this.onCartTap,
    this.onBackTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.95),
        border:
            Border(bottom: BorderSide(color: AppColors.border, width: 0.74)),
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                children: [
                  if (showBack)
                    _IconBtn(
                      icon: Icons.arrow_back_ios_new,
                      onTap: onBackTap ?? () => Navigator.pop(context),
                    ),
                  if (showLogo && !showBack) const MaisonLogo(),
                  if (title != null && !showLogo)
                    Text(title!,
                        style:
                            AppTextStyles.heading(size: 16, letterSpacing: 2)),
                  const Spacer(),
                  if (showCart)
                    _IconBtn(
                      icon: Icons.shopping_bag_outlined,
                      onTap: onCartTap ?? () => Navigator.pushNamed(context, '/cart'),
                    ),
                  if (showSearch)
                    Stack(
                      children: [
                        _IconBtn(
                          icon: Icons.notifications_outlined,
                          onTap: () => Navigator.pushNamed(
                            context,
                            '/notifications',
                          ),
                        ),
                        Positioned(
                          right: 6,
                          top: 6,
                          child: Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: AppColors.gold,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
            // Search bar
            Padding(
              padding: const EdgeInsets.only(left: 12, right: 12, bottom: 10),
              child: GestureDetector(
                onTap: () => Navigator.pushNamed(context, '/search'),
                child: Container(
                  height: 44,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.8),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    children: [
                      const SizedBox(width: 12),
                      const Icon(Icons.search, color: AppColors.grey, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Search luxury fashion...',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.body(color: AppColors.grey),
                        ),
                      ),
                      const SizedBox(width: 12),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(116);
}

class _IconBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;

  const _IconBtn({required this.icon, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        margin: const EdgeInsets.only(left: 4),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.8),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Center(child: Icon(icon, size: 18, color: AppColors.dark)),
      ),
    );
  }
}

// ─────────────────────────── BOTTOM NAV BAR ───────────────────────────────
class MaisonBottomNav extends StatelessWidget {
  final int currentIndex;
  final Function(int) onTap;

  const MaisonBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final items = [
      _NavItem(icon: Icons.home_outlined, label: 'Home'),
      _NavItem(icon: Icons.grid_view_outlined, label: 'Categories'),
      _NavItem(icon: Icons.favorite_outline, label: 'Wishlist'),
      _NavItem(icon: Icons.person_outline, label: 'Profile'),
    ];

    return Container(
      height: 70,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.95),
        border: Border(top: BorderSide(color: AppColors.border, width: 0.74)),
      ),
      child: Row(
        children: List.generate(
          items.length,
          (i) => Expanded(
            child: GestureDetector(
              onTap: () => onTap(i),
              behavior: HitTestBehavior.opaque,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    items[i].icon,
                    size: 22,
                    color: currentIndex == i ? AppColors.gold : AppColors.grey,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    items[i].label,
                    style: AppTextStyles.label(
                      color:
                          currentIndex == i ? AppColors.gold : AppColors.grey,
                      size: 10,
                      letterSpacing: 1,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem {
  final IconData icon;
  final String label;
  _NavItem({required this.icon, required this.label});
}

// ─────────────────────────── GOLD BUTTON ──────────────────────────────────
class GoldButton extends StatelessWidget {
  final String text;
  final VoidCallback? onTap;
  final double height;
  final Widget? leading;

  const GoldButton({
    super.key,
    required this.text,
    this.onTap,
    this.height = 52,
    this.leading,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        height: height,
        decoration: AppDecorations.goldButton(),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (leading != null) ...[leading!, const SizedBox(width: 8)],
            Text(text, style: AppTextStyles.button()),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────── DISCOUNT BADGE ───────────────────────────────
class DiscountBadge extends StatelessWidget {
  final String text;
  const DiscountBadge({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        gradient: AppColors.goldGradient,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(text,
          style: AppTextStyles.body(size: 10, weight: FontWeight.w600)),
    );
  }
}

// ─────────────────────────── PRODUCT CARD ─────────────────────────────────
class ProductCard extends StatelessWidget {
  final String name;
  final String price;
  final String? originalPrice;
  final String? discount;
  final String? imageUrl;
  final double rating;
  final int reviewCount;
  final VoidCallback? onTap;
  final VoidCallback? onAddToCart;
  final VoidCallback? onAddToWishlist;

  const ProductCard({
    super.key,
    required this.name,
    required this.price,
    this.imageUrl,
    this.originalPrice,
    this.discount,
    this.rating = 4.5,
    this.reviewCount = 100,
    this.onTap,
    this.onAddToCart,
    this.onAddToWishlist,
  });

  @override
  Widget build(BuildContext context) {
    final resolvedImageUrl = _resolveProductImage(imageUrl);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: AppDecorations.card(borderRadius: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image section
            Stack(
              children: [
                ClipRRect(
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(16)),
                  child: Container(
                    height: 190,
                    width: double.infinity,
                    color: AppColors.border,
                    child: resolvedImageUrl == null
                        ? Container(
                            color: AppColors.cream,
                            child: const Icon(Icons.image, color: AppColors.grey),
                          )
                        : (resolvedImageUrl.startsWith('http')
                            ? Image.network(
                                resolvedImageUrl,
                                fit: BoxFit.cover,
                                alignment: Alignment.topCenter,
                                errorBuilder: (_, __, ___) => Container(
                                  color: AppColors.cream,
                                  child: const Icon(Icons.image, color: AppColors.grey),
                                ),
                              )
                            : Image.asset(
                                resolvedImageUrl,
                                fit: BoxFit.cover,
                                alignment: Alignment.topCenter,
                                errorBuilder: (_, __, ___) => Container(
                                  color: AppColors.cream,
                                  child: const Icon(Icons.image, color: AppColors.grey),
                                ),
                              )),
                  ),
                ),
                if (discount != null)
                  Positioned(
                    top: 12,
                    left: 12,
                    child: DiscountBadge(text: discount!),
                  ),
                Positioned(
                  top: 12,
                  right: 12,
                  child: GestureDetector(
                    onTap: onAddToWishlist,
                    child: Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.9),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.favorite_outline,
                          size: 16, color: AppColors.dark),
                    ),
                  ),
                ),
              ],
            ),
            // Info section
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name,
                      style:
                          AppTextStyles.body(size: 13, weight: FontWeight.w500),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.star, size: 12, color: AppColors.gold),
                      const SizedBox(width: 3),
                      Text('$rating',
                          style: AppTextStyles.body(
                              size: 11, weight: FontWeight.w500)),
                      Text(' ($reviewCount)',
                          style: AppTextStyles.body(
                              size: 10, color: AppColors.greyLight)),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(price, style: AppTextStyles.price(size: 15)),
                      if (originalPrice != null) ...[
                        const SizedBox(width: 6),
                        Text(
                          originalPrice!,
                          style: AppTextStyles.body(
                            size: 11,
                            color: AppColors.greyLight,
                          ).copyWith(
                            decoration: TextDecoration.lineThrough,
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 8),
                  GestureDetector(
                    onTap: onAddToCart,
                    child: Container(
                      height: 36,
                      decoration: BoxDecoration(
                        gradient: AppColors.goldGradientReverse,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Center(
                        child: Text('ADD TO CART',
                            style: AppTextStyles.button(size: 11)),
                      ),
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

  String? _resolveProductImage(String? value) {
    final image = value?.trim().replaceAll('\\', '/');
    if (image == null || image.isEmpty) return null;

    final normalized = image.startsWith('/') ? image.substring(1) : image;
    if (normalized.startsWith('http') || normalized.startsWith('assets/')) {
      return normalized;
    }
    if (normalized.startsWith('images/')) {
      return 'assets/$normalized';
    }
    return 'assets/images/$normalized';
  }
}

// ─────────────────────────── INPUT FIELD ──────────────────────────────────
class MaisonInput extends StatelessWidget {
  final String label;
  final String hint;
  final TextEditingController? controller;
  final bool obscure;
  final Widget? suffix;
  final TextInputType keyboardType;

  const MaisonInput({
    super.key,
    required this.label,
    required this.hint,
    this.controller,
    this.obscure = false,
    this.suffix,
    this.keyboardType = TextInputType.text,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextStyles.label()),
        const SizedBox(height: 8),
        Container(
          height: 52,
          decoration: AppDecorations.inputField(),
          child: TextField(
            controller: controller,
            obscureText: obscure,
            keyboardType: keyboardType,
            style: AppTextStyles.body(),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: AppTextStyles.body(color: AppColors.grey),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(horizontal: 16),
              suffixIcon: suffix,
            ),
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────── SECTION HEADER ───────────────────────────────
class SectionHeader extends StatelessWidget {
  final String title;
  final String? actionText;
  final VoidCallback? onAction;

  const SectionHeader({
    super.key,
    required this.title,
    this.actionText,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: AppTextStyles.heading(size: 14)),
        if (actionText != null)
          GestureDetector(
            onTap: onAction,
            child: Text(actionText!,
                style: AppTextStyles.body(color: AppColors.gold, size: 12)),
          ),
      ],
    );
  }
}
