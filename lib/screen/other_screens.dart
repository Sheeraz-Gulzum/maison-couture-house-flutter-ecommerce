import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../theme/app_theme.dart';
import '../widgets/shared_widget.dart';
import '../services/auth_service.dart';
import '../services/data_migration.dart';
import '../services/firestore_service.dart';

// ══════════════════════════════ WISHLIST ══════════════════════════════════
class WishlistPage extends StatefulWidget {
  const WishlistPage({super.key});

  @override
  State<WishlistPage> createState() => _WishlistPageState();
}

class _WishlistPageState extends State<WishlistPage> {
  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final firestoreService = FirestoreService();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white.withOpacity(0.95),
        elevation: 0,
        leading: GestureDetector(
          onTap: () => Navigator.pop(context),
          child: Container(
            margin: const EdgeInsets.all(8),
            decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.8),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border)),
            child: const Icon(Icons.arrow_back_ios_new,
                size: 16, color: AppColors.dark),
          ),
        ),
        title: const MaisonLogo(),
      ),
      body: user == null
          ? Center(
              child: Text('Please login to view wishlist',
                  style: AppTextStyles.body()))
          : StreamBuilder<QuerySnapshot>(
              stream: firestoreService.getWishlistStream(user.uid),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                      child: CircularProgressIndicator(color: AppColors.gold));
                }

                final docs = snapshot.data?.docs ?? [];
                final _items = docs
                    .map((d) =>
                        {'id': d.id, ...d.data() as Map<String, dynamic>})
                    .toList();

                return SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('MY WISHLIST',
                            style: AppTextStyles.heading(
                                size: 20, letterSpacing: 3)),
                        const SizedBox(height: 4),
                        Row(children: [
                          Text('${_items.length} items saved',
                              style: AppTextStyles.body(color: AppColors.grey)),
                          const SizedBox(width: 12),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                                color: AppColors.gold.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(6)),
                            child: Text('Save LKR 23,000',
                                style: AppTextStyles.label(
                                    color: AppColors.gold,
                                    letterSpacing: 0,
                                    size: 10,
                                    weight: FontWeight.w500)),
                          ),
                        ]),
                        const SizedBox(height: 8),
                        Row(children: [
                          const Icon(Icons.local_offer_outlined,
                              size: 18, color: AppColors.gold),
                          const SizedBox(width: 8),
                          Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Limited Time Offers!',
                                    style: AppTextStyles.body(
                                        color: AppColors.gold,
                                        size: 11,
                                        weight: FontWeight.w500)),
                                Text('Some items have special discounts',
                                    style: AppTextStyles.label(
                                        color: AppColors.gold,
                                        size: 9,
                                        letterSpacing: 0)),
                              ]),
                        ]),
                        const SizedBox(height: 16),
                        GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            mainAxisSpacing: 10,
                            crossAxisSpacing: 10,
                            childAspectRatio: 0.52,
                          ),
                          itemCount: _items.length,
                          itemBuilder: (context, i) {
                            final item = _items[i];
                            return Container(
                              decoration: AppDecorations.card(borderRadius: 16),
                              child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Stack(children: [
                                      ClipRRect(
                                        borderRadius:
                                            const BorderRadius.vertical(
                                                top: Radius.circular(16)),
                                        child: ((item['image'] ?? '')
                                                .toString()
                                                .startsWith('http'))
                                            ? Image.network(item['image'] ?? '',
                                                height: 170,
                                                width: double.infinity,
                                                fit: BoxFit.cover,
                                                errorBuilder: (_, __, ___) =>
                                                    Container(
                                                        height: 170,
                                                        color: AppColors.cream))
                                            : Image.asset(item['image'] ?? '',
                                                height: 170,
                                                width: double.infinity,
                                                fit: BoxFit.cover,
                                                errorBuilder: (_, __, ___) =>
                                                    Container(
                                                        height: 170,
                                                        color:
                                                            AppColors.cream)),
                                      ),
                                      if (item['outOfStock'] == true)
                                        Positioned(
                                            bottom: 8,
                                            left: 8,
                                            right: 8,
                                            child: Container(
                                              height: 24,
                                              decoration: BoxDecoration(
                                                  color:
                                                      const Color(0xD81A1A1A),
                                                  borderRadius:
                                                      BorderRadius.circular(8)),
                                              child: Center(
                                                  child: Text('OUT OF STOCK',
                                                      style:
                                                          AppTextStyles.label(
                                                              color:
                                                                  Colors.white,
                                                              letterSpacing: 1,
                                                              size: 9,
                                                              weight: FontWeight
                                                                  .w500))),
                                            )),
                                      if (item['discount'] != null)
                                        Positioned(
                                            top: 12,
                                            left: 12,
                                            child: DiscountBadge(
                                                text: item['discount'])),
                                      Positioned(
                                        top: 12,
                                        right: 12,
                                        child: GestureDetector(
                                          onTap: () {
                                            firestoreService.removeFromWishlist(
                                                user.uid, item['id']);
                                          },
                                          child: Container(
                                            width: 32,
                                            height: 32,
                                            decoration: BoxDecoration(
                                                color: Colors.white
                                                    .withOpacity(0.95),
                                                shape: BoxShape.circle,
                                                boxShadow: const [
                                                  BoxShadow(
                                                      color: Color(0x19000000),
                                                      blurRadius: 8,
                                                      offset: Offset(0, 2))
                                                ]),
                                            child: const Icon(Icons.favorite,
                                                size: 16, color: Colors.red),
                                          ),
                                        ),
                                      ),
                                    ]),
                                    Padding(
                                      padding: const EdgeInsets.all(10),
                                      child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(item['name'],
                                                style: AppTextStyles.body(
                                                    size: 13,
                                                    weight: FontWeight.w500),
                                                maxLines: 1,
                                                overflow:
                                                    TextOverflow.ellipsis),
                                            Text(item['category'],
                                                style: AppTextStyles.label(
                                                    size: 10,
                                                    letterSpacing: 0)),
                                            Text(
                                                'Size: ${item['size']}  Color: ${item['color']}',
                                                style: AppTextStyles.label(
                                                    size: 9, letterSpacing: 0)),
                                            const SizedBox(height: 6),
                                            Row(children: [
                                              Text(item['price'],
                                                  style: AppTextStyles.price(
                                                      size: 13)),
                                              if (item['original'] != null) ...[
                                                const SizedBox(width: 4),
                                                Text(item['original'],
                                                    style: AppTextStyles.body(
                                                            color: AppColors
                                                                .greyLight,
                                                            size: 10)
                                                        .copyWith(
                                                            decoration:
                                                                TextDecoration
                                                                    .lineThrough)),
                                              ],
                                            ]),
                                            const SizedBox(height: 8),
                                            Opacity(
                                              opacity:
                                                  item['outOfStock'] == true
                                                      ? 0.5
                                                      : 1,
                                              child: GestureDetector(
                                                onTap: () {
                                                  if (item['outOfStock'] !=
                                                      true) {
                                                    firestoreService.addToCart(
                                                        user.uid, item);
                                                    ScaffoldMessenger.of(
                                                            context)
                                                        .showSnackBar(SnackBar(
                                                            content: const Text(
                                                                'Added to cart'),
                                                            backgroundColor:
                                                                AppColors.gold,
                                                            duration:
                                                                const Duration(
                                                                    seconds:
                                                                        1)));
                                                  }
                                                },
                                                child: Container(
                                                  height: 36,
                                                  decoration: BoxDecoration(
                                                      gradient: AppColors
                                                          .goldGradientReverse,
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              8),
                                                      boxShadow: const [
                                                        BoxShadow(
                                                            color: Color(
                                                                0x66D4AF37),
                                                            blurRadius: 12,
                                                            offset:
                                                                Offset(0, 4))
                                                      ]),
                                                  child: Row(
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .center,
                                                      children: [
                                                        const Icon(
                                                            Icons
                                                                .shopping_bag_outlined,
                                                            size: 14,
                                                            color:
                                                                AppColors.dark),
                                                        const SizedBox(
                                                            width: 6),
                                                        Text('MOVE TO CART',
                                                            style: AppTextStyles.label(
                                                                size: 11,
                                                                letterSpacing:
                                                                    1,
                                                                weight:
                                                                    FontWeight
                                                                        .w500,
                                                                color: AppColors
                                                                    .dark)),
                                                      ]),
                                                ),
                                              ),
                                            ),
                                          ]),
                                    ),
                                  ]),
                            );
                          },
                        ),
                        const SizedBox(height: 24),
                      ]),
                );
              },
            ),
      bottomNavigationBar: MaisonBottomNav(
        currentIndex: 2,
        onTap: (i) {
          switch (i) {
            case 0:
              Navigator.pushReplacementNamed(context, '/home');
              break;
            case 1:
              Navigator.pushReplacementNamed(context, '/category');
              break;
            case 3:
              Navigator.pushNamed(context, '/profile');
              break;
          }
        },
      ),
    );
  }
}

/*
// -------------------- PROFILE --------------------
class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final _firestoreService = FirestoreService();

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const MaisonAppBar(title: 'PROFILE', showLogo: false),
      body: user == null
          ? Center(
              child: Text('Please login to view your profile',
                  style: AppTextStyles.body()))
          : StreamBuilder<DocumentSnapshot>(
              stream: _firestoreService.getUserDataStream(user.uid),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                      child: CircularProgressIndicator(color: AppColors.gold));
                }

                final userData =
                    snapshot.data?.data() as Map<String, dynamic>? ?? {};
                final name =
                    (userData['name'] ?? user.displayName ?? '').toString();
                final email = user.email ?? '';
                final phone = (userData['phone'] ?? '').toString();
                final addresses = _addressesFromData(userData, name, phone);

                return SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _ProfileSection(
                        title: 'Personal Information',
                        trailing: _TextAction(
                          text: 'Edit',
                          onTap: () => _showPersonalInfoDialog(
                            context,
                            user.uid,
                            name,
                            phone,
                          ),
                        ),
                        items: [
                          _ProfileField(label: 'Name', value: name),
                          _ProfileField(label: 'Email', value: email),
                          _ProfileField(label: 'Phone', value: phone),
                        ],
                      ),
                      const SizedBox(height: 24),
                      Row(children: [
                        Text('Shipping Address',
                            style: AppTextStyles.heading(size: 16)),
                        const Spacer(),
                        _TextAction(
                          text: 'Add',
                          onTap: () => _showAddressDialog(
                            context,
                            user.uid,
                            addresses,
                          ),
                        ),
                      ]),
                      const SizedBox(height: 16),
                      ...addresses.asMap().entries.map((entry) {
                        final index = entry.key;
                        final address = entry.value;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: _AddressCard(
                            label: (address['label'] ?? 'HOME').toString(),
                            name: (address['name'] ?? name).toString(),
                            address: (address['address'] ?? '').toString(),
                            city: (address['city'] ?? '').toString(),
                            phone: (address['phone'] ?? phone).toString(),
                            isDefault: address['isDefault'] == true,
                            onEdit: () => _showAddressDialog(
                              context,
                              user.uid,
                              addresses,
                              index: index,
                            ),
                            onDelete: addresses.length > 1
                                ? () => _deleteAddress(
                                      context,
                                      user.uid,
                                      addresses,
                                      index,
                                    )
                                                            duration:
                                                                const Duration(
                                                                    seconds:
                                                                        1)));
                                                  }
                                                },
                                                child: Container(
                                                  height: 36,
                                                  decoration: BoxDecoration(
                                                      gradient: AppColors
                                                          .goldGradientReverse,
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              8),
                                                      boxShadow: const [
                                                        BoxShadow(
                                                            color: Color(
                                                                0x66D4AF37),
                                                            blurRadius: 12,
                                                            offset:
                                                                Offset(0, 4))
                                                      ]),
                                                  child: Row(
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .center,
                                                      children: [
                                                        const Icon(
                                                            Icons
                                                                .shopping_bag_outlined,
                                                            size: 14,
                                                            color:
                                                                AppColors.dark),
                                                        const SizedBox(
                                                            width: 6),
                                                        Text('MOVE TO CART',
                                                            style: AppTextStyles.label(
                                                                size: 11,
                                                                letterSpacing:
                                                                    1,
                                                                weight:
                                                                    FontWeight
                                                                        .w500,
                                                                color: AppColors
                                                                    .dark)),
                                                      ]),
                                                ),
                                              ),
                                            ),
                                          ]),
                                    ),
                                  ]),
                            );
                          },
                        ),
                        const SizedBox(height: 24),
                      ]),
                );
              },
            ),
      bottomNavigationBar: MaisonBottomNav(
        currentIndex: 2,
        onTap: (i) {
          switch (i) {
            case 0:
              Navigator.pushReplacementNamed(context, '/home');
              break;
            case 1:
              Navigator.pushReplacementNamed(context, '/category');
              break;
            case 3:
              Navigator.pushNamed(context, '/profile');
              break;
          }
        },
      ),
    );
  }
}

*/
// -------------------- PROFILE --------------------
class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final _firestoreService = FirestoreService();

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const MaisonAppBar(title: 'PROFILE', showLogo: false),
      body: user == null
          ? Center(
              child: Text('Please login to view your profile',
                  style: AppTextStyles.body()))
          : StreamBuilder<DocumentSnapshot>(
              stream: _firestoreService.getUserDataStream(user.uid),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                      child: CircularProgressIndicator(color: AppColors.gold));
                }

                final userData =
                    snapshot.data?.data() as Map<String, dynamic>? ?? {};
                final name =
                    (userData['name'] ?? user.displayName ?? '').toString();
                final email = user.email ?? '';
                final phone = (userData['phone'] ?? '').toString();
                final addresses = _addressesFromData(userData, name, phone);
                final paymentCard = _paymentCardFromData(userData);

                return SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _ProfileSection(
                        title: 'Personal Information',
                        trailing: _TextAction(
                          text: 'Edit',
                          onTap: () => _showPersonalInfoDialog(
                            context,
                            user.uid,
                            name,
                            phone,
                          ),
                        ),
                        items: [
                          _ProfileField(label: 'Name', value: name),
                          _ProfileField(label: 'Email', value: email),
                          _ProfileField(label: 'Phone', value: phone),
                        ],
                      ),
                      const SizedBox(height: 24),
                      Row(children: [
                        Text('Shipping Address',
                            style: AppTextStyles.heading(size: 16)),
                        const Spacer(),
                        _TextAction(
                          text: 'Add',
                          onTap: () => _showAddressDialog(
                            context,
                            user.uid,
                            addresses,
                          ),
                        ),
                      ]),
                      const SizedBox(height: 16),
                      ...addresses.asMap().entries.map((entry) {
                        final index = entry.key;
                        final address = entry.value;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: _AddressCard(
                            label: (address['label'] ?? 'HOME').toString(),
                            name: (address['name'] ?? name).toString(),
                            address: (address['address'] ?? '').toString(),
                            city: (address['city'] ?? '').toString(),
                            phone: (address['phone'] ?? phone).toString(),
                            isDefault: address['isDefault'] == true,
                            onEdit: () => _showAddressDialog(
                              context,
                              user.uid,
                              addresses,
                              index: index,
                            ),
                            onDelete: addresses.length > 1
                                ? () => _deleteAddress(
                                      context,
                                      user.uid,
                                      addresses,
                                      index,
                                    )
                                : null,
                          ),
                        );
                      }),
                      const SizedBox(height: 24),
                      Text('Payment Methods',
                          style: AppTextStyles.heading(size: 16)),
                      const SizedBox(height: 16),
                      _PaymentCard(
                        brand: paymentCard['brand']!,
                        last4: paymentCard['last4']!,
                        expiry: paymentCard['expiry']!,
                        isDefault: paymentCard['isDefault'] == 'true',
                      ),
                      const SizedBox(height: 16),
                      _buildMenuOption(context, 'Settings',
                          Icons.settings_outlined, '/settings'),
                      const SizedBox(height: 12),
                      _buildMenuOption(context, 'My Orders',
                          Icons.shopping_bag_outlined, '/orders'),
                      const SizedBox(height: 12),
                      _buildMenuOption(context, 'Order Tracking',
                          Icons.local_shipping_outlined, '/orderTracking'),
                      const SizedBox(height: 32),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () => _showSignOutDialog(context),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                                side: const BorderSide(color: AppColors.gold)),
                          ),
                          child: Text('SIGN OUT',
                              style: AppTextStyles.button(
                                  color: AppColors.gold, size: 12)),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
      bottomNavigationBar: MaisonBottomNav(
        currentIndex: 3,
        onTap: (i) {
          switch (i) {
            case 0:
              Navigator.pushReplacementNamed(context, '/home');
              break;
            case 1:
              Navigator.pushReplacementNamed(context, '/category');
              break;
            case 2:
              Navigator.pushNamed(context, '/wishlist');
              break;
          }
        },
      ),
    );
  }

  List<Map<String, dynamic>> _addressesFromData(
    Map<String, dynamic> userData,
    String name,
    String phone,
  ) {
    final raw = userData['addresses'];
    if (raw is List && raw.isNotEmpty) {
      return raw
          .whereType<Map>()
          .map((item) => Map<String, dynamic>.from(item))
          .toList();
    }

    return [
      {
        'label': 'HOME',
        'name': name,
        'address': '123 Fashion Ave, Apt 4B',
        'city': 'New York, NY 10001',
        'phone': phone,
        'isDefault': true,
      }
    ];
  }

  Map<String, String> _paymentCardFromData(Map<String, dynamic> userData) {
    final raw = userData['paymentCard'];
    final card = raw is Map ? Map<String, dynamic>.from(raw) : {};

    return {
      'brand': (card['brand'] ?? 'Visa').toString(),
      'last4': (card['last4'] ?? '4242').toString(),
      'expiry': (card['expiry'] ?? '12/25').toString(),
      'isDefault': (card['isDefault'] ?? true).toString(),
    };
  }

  Future<void> _showPersonalInfoDialog(
    BuildContext context,
    String userId,
    String name,
    String phone,
  ) async {
    final nameController = TextEditingController(text: name);
    final phoneController = TextEditingController(text: phone);

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Edit Personal Information',
            style: AppTextStyles.heading(size: 18)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            MaisonInput(
              label: 'Name',
              hint: 'Your name',
              controller: nameController,
            ),
            const SizedBox(height: 12),
            MaisonInput(
              label: 'Phone',
              hint: 'Phone number',
              controller: phoneController,
              keyboardType: TextInputType.phone,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text('CANCEL',
                style: AppTextStyles.button(color: AppColors.grey, size: 12)),
          ),
          ElevatedButton(
            onPressed: () async {
              await _firestoreService.saveUserData(userId, {
                'name': nameController.text.trim(),
                'phone': phoneController.text.trim(),
              });
              if (dialogContext.mounted) Navigator.pop(dialogContext);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.gold,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
            ),
            child: Text('SAVE',
                style: AppTextStyles.button(color: Colors.white, size: 12)),
          ),
        ],
      ),
    );

    nameController.dispose();
    phoneController.dispose();
  }

  Future<void> _showAddressDialog(
    BuildContext context,
    String userId,
    List<Map<String, dynamic>> addresses, {
    int? index,
  }) async {
    final existing = index == null ? <String, dynamic>{} : addresses[index];
    final labelController =
        TextEditingController(text: existing['label']?.toString() ?? 'HOME');
    final nameController =
        TextEditingController(text: existing['name']?.toString() ?? '');
    final addressController =
        TextEditingController(text: existing['address']?.toString() ?? '');
    final cityController =
        TextEditingController(text: existing['city']?.toString() ?? '');
    final phoneController =
        TextEditingController(text: existing['phone']?.toString() ?? '');

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
            index == null ? 'Add Shipping Address' : 'Edit Shipping Address',
            style: AppTextStyles.heading(size: 18)),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              MaisonInput(
                  label: 'Label', hint: 'HOME', controller: labelController),
              const SizedBox(height: 12),
              MaisonInput(
                  label: 'Name',
                  hint: 'Receiver name',
                  controller: nameController),
              const SizedBox(height: 12),
              MaisonInput(
                  label: 'Address',
                  hint: 'Street address',
                  controller: addressController),
              const SizedBox(height: 12),
              MaisonInput(
                  label: 'City',
                  hint: 'City / postal code',
                  controller: cityController),
              const SizedBox(height: 12),
              MaisonInput(
                label: 'Phone',
                hint: 'Phone number',
                controller: phoneController,
                keyboardType: TextInputType.phone,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text('CANCEL',
                style: AppTextStyles.button(color: AppColors.grey, size: 12)),
          ),
          ElevatedButton(
            onPressed: () async {
              final updated = addresses
                  .map((address) => Map<String, dynamic>.from(address))
                  .toList();
              final savedAddress = {
                'label': labelController.text.trim().isEmpty
                    ? 'HOME'
                    : labelController.text.trim().toUpperCase(),
                'name': nameController.text.trim(),
                'address': addressController.text.trim(),
                'city': cityController.text.trim(),
                'phone': phoneController.text.trim(),
                'isDefault': existing['isDefault'] == true || updated.isEmpty,
              };

              if (index == null) {
                updated.add(savedAddress);
              } else {
                updated[index] = savedAddress;
              }

              await _firestoreService.saveUserData(userId, {
                'addresses': updated,
              });
              if (dialogContext.mounted) Navigator.pop(dialogContext);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.gold,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
            ),
            child: Text('SAVE',
                style: AppTextStyles.button(color: Colors.white, size: 12)),
          ),
        ],
      ),
    );

    labelController.dispose();
    nameController.dispose();
    addressController.dispose();
    cityController.dispose();
    phoneController.dispose();
  }

/*
  Future<void> _showEditCardDialog(
    BuildContext context,
    String userId,
    Map<String, String> paymentCard,
  ) async {
    final brandController =
        TextEditingController(text: paymentCard['brand'] ?? 'Visa');
    final numberController =
        TextEditingController(text: paymentCard['last4'] ?? '4242');
    final expiryController =
        TextEditingController(text: paymentCard['expiry'] ?? '12/25');
    final cvvController = TextEditingController();

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Edit Card Details',
            style: AppTextStyles.heading(size: 18)),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              MaisonInput(
                label: 'Card Type',
                hint: 'Visa / Mastercard / Amex',
                controller: brandController,
              ),
              const SizedBox(height: 12),
              MaisonInput(
                label: 'Last 4 Digits',
                hint: '4242',
                controller: numberController,
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 12),
              MaisonInput(
                label: 'Expiry Date',
                hint: 'MM/YY',
                controller: expiryController,
                keyboardType: TextInputType.datetime,
              ),
              const SizedBox(height: 12),
              MaisonInput(
                label: 'CVV',
                hint: '•••',
                controller: cvvController,
                obscure: true,
                keyboardType: TextInputType.number,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text('CANCEL',
                style: AppTextStyles.button(color: AppColors.grey, size: 12)),
          ),
          ElevatedButton(
            onPressed: () async {
              await _firestoreService.saveUserData(userId, {
                'paymentCard': {
                  'brand': brandController.text.trim().isEmpty
                      ? 'Visa'
                      : brandController.text.trim(),
                  'last4': numberController.text.trim().isEmpty
                      ? '4242'
                      : numberController.text.trim(),
                  'expiry': expiryController.text.trim().isEmpty
                      ? '12/25'
                      : expiryController.text.trim(),
                  'isDefault': true,
                },
              });
              if (!dialogContext.mounted) return;
              Navigator.pop(dialogContext);
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: const Text('Card details updated'),
                  backgroundColor: AppColors.gold,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  margin: const EdgeInsets.all(16),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.gold,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
            ),
            child: Text('SAVE',
                style: AppTextStyles.button(color: Colors.white, size: 12)),
          ),
        ],
      ),
    );

    brandController.dispose();
    numberController.dispose();
    expiryController.dispose();
    cvvController.dispose();
  }

*/
  Future<void> _deleteAddress(
    BuildContext context,
    String userId,
    List<Map<String, dynamic>> addresses,
    int index,
  ) async {
    final updated =
        addresses.map((address) => Map<String, dynamic>.from(address)).toList();
    updated.removeAt(index);
    if (updated.isNotEmpty &&
        !updated.any((item) => item['isDefault'] == true)) {
      updated.first['isDefault'] = true;
    }

    await _firestoreService.saveUserData(userId, {'addresses': updated});
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Address deleted')),
    );
  }

  Widget _buildMenuOption(
      BuildContext context, String title, IconData icon, String route) {
    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, route),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.8),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Icon(icon, color: AppColors.dark, size: 20),
            const SizedBox(width: 12),
            Text(title,
                style: AppTextStyles.body(size: 14, weight: FontWeight.w500)),
            const Spacer(),
            const Icon(Icons.arrow_forward_ios,
                size: 14, color: AppColors.grey),
          ],
        ),
      ),
    );
  }

  void _showSignOutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          'Sign Out',
          style: AppTextStyles.heading(size: 18),
        ),
        content: Text(
          'Are you sure you want to sign out?',
          style: AppTextStyles.body(color: AppColors.grey),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'CANCEL',
              style: AppTextStyles.button(color: AppColors.grey, size: 12),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context); // Close dialog

              // Show loading overlay (optional, but good practice)
              showDialog(
                context: context,
                barrierDismissible: false,
                builder: (context) => const Center(
                  child: CircularProgressIndicator(color: AppColors.gold),
                ),
              );

              try {
                await AuthService().signOut();
                if (!context.mounted) return;
                // Close loading overlay
                Navigator.pop(context);

                // Navigate to Signup and clear stack
                Navigator.pushNamedAndRemoveUntil(
                  context,
                  '/signup',
                  (route) => false,
                );
              } catch (e) {
                if (!context.mounted) return;
                Navigator.pop(context); // Close loading overlay
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: const Text('Error signing out. Please try again.'),
                    backgroundColor: Colors.red.shade700,
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red.shade400,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            ),
            child: Text(
              'SIGN OUT',
              style: AppTextStyles.button(color: Colors.white, size: 12),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileSection extends StatelessWidget {
  final String title;
  final List<Widget> items;
  final Widget? trailing;
  const _ProfileSection(
      {required this.title, required this.items, this.trailing});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: AppDecorations.card(borderRadius: 12),
      padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Text(title,
              style: AppTextStyles.body(size: 18, weight: FontWeight.w700)),
          if (trailing != null) ...[const Spacer(), trailing!],
        ]),
        const SizedBox(height: 16),
        ...items,
      ]),
    );
  }
}

class _ProfileField extends StatelessWidget {
  final String label, value;
  const _ProfileField({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: AppTextStyles.label(size: 12, letterSpacing: 0)),
        const SizedBox(height: 4),
        Text(value, style: AppTextStyles.body(size: 14)),
      ]),
    );
  }
}

class _TextAction extends StatelessWidget {
  final String text;
  final VoidCallback onTap;

  const _TextAction({required this.text, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Text(
        text,
        style: AppTextStyles.body(
          color: AppColors.gold,
          size: 13,
          weight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _AddressCard extends StatelessWidget {
  final String label, name, address, city, phone;
  final bool isDefault;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const _AddressCard(
      {required this.label,
      required this.name,
      required this.address,
      required this.city,
      required this.phone,
      required this.isDefault,
      this.onEdit,
      this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.8),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.border)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Text(label,
              style: AppTextStyles.body(size: 14, weight: FontWeight.w700)),
          if (isDefault) ...[
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                  gradient: AppColors.goldGradient,
                  borderRadius: BorderRadius.circular(4)),
              child: Text('Default',
                  style: AppTextStyles.label(
                      size: 10,
                      letterSpacing: 0,
                      weight: FontWeight.w500,
                      color: AppColors.dark)),
            ),
          ],
          const Spacer(),
          if (onEdit != null)
            GestureDetector(
              onTap: onEdit,
              child: const Icon(Icons.edit_outlined,
                  size: 18, color: AppColors.gold),
            ),
          if (onDelete != null) ...[
            const SizedBox(width: 12),
            GestureDetector(
              onTap: onDelete,
              child: Icon(Icons.delete_outline,
                  size: 18, color: Colors.red.shade400),
            ),
          ],
        ]),
        const SizedBox(height: 8),
        Text(name, style: AppTextStyles.body(size: 13)),
        Text(address,
            style: AppTextStyles.body(color: AppColors.grey, size: 14)),
        Text(city, style: AppTextStyles.body(color: AppColors.grey, size: 14)),
        Text(phone, style: AppTextStyles.body(color: AppColors.grey, size: 14)),
        if (!isDefault) ...[
          const SizedBox(height: 8),
          Text('Set as Default',
              style: AppTextStyles.body(size: 14, weight: FontWeight.w500)),
        ],
      ]),
    );
  }
}

class _PaymentCard extends StatelessWidget {
  final String brand, last4, expiry;
  final bool isDefault;
  const _PaymentCard(
      {required this.brand,
      required this.last4,
      required this.expiry,
      required this.isDefault});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.8),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.border)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Icon(Icons.credit_card, size: 28, color: AppColors.dark),
          const SizedBox(width: 8),
          if (isDefault)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                  gradient: AppColors.goldGradient,
                  borderRadius: BorderRadius.circular(4)),
              child: Text('Default',
                  style: AppTextStyles.label(
                      size: 10,
                      letterSpacing: 0,
                      weight: FontWeight.w500,
                      color: AppColors.dark)),
            ),
          const Spacer(),
        ]),
        const SizedBox(height: 8),
        Text('$brand  ••••  $last4', style: AppTextStyles.body(size: 14)),
        Text('Expires $expiry',
            style: AppTextStyles.body(color: AppColors.grey, size: 14)),
        if (!isDefault) ...[
          const SizedBox(height: 8),
          Text('Set as Default',
              style: AppTextStyles.body(size: 14, weight: FontWeight.w500)),
        ],
      ]),
    );
  }
}

// ══════════════════════════ NOTIFICATIONS ════════════════════════════════
class NotificationsPage extends StatelessWidget {
  const NotificationsPage({super.key});

  final List<Map<String, dynamic>> _notifications = const [
    {
      'title': 'Order Shipped',
      'body': 'Your order #2847 has been shipped and is on its way!',
      'time': '2 min ago',
      'unread': true,
      'icon': Icons.local_shipping_outlined
    },
    {
      'title': '30% Off Flash Sale',
      'body': 'Limited time offer on selected items. Shop now!',
      'time': '1 hour ago',
      'unread': true,
      'icon': Icons.local_offer_outlined
    },
    {
      'title': 'Price Drop Alert',
      'body': 'Leather Ankle Boots is now LKR 18,199 (was LKR 22,999)',
      'time': '3 hours ago',
      'unread': true,
      'icon': Icons.trending_down
    },
    {
      'title': 'New Arrivals',
      'body': 'Check out our latest collection of summer dresses',
      'time': '5 hours ago',
      'unread': false,
      'icon': Icons.new_releases_outlined
    },
    {
      'title': 'Order Delivered',
      'body': 'Your order #2834 has been delivered successfully',
      'time': 'Yesterday',
      'unread': false,
      'icon': Icons.check_circle_outline
    },
    {
      'title': 'Exclusive Offer',
      'body': 'Get 20% off on your next purchase with code SAVE20',
      'time': 'Yesterday',
      'unread': false,
      'icon': Icons.star_outline
    },
    {
      'title': 'Price Drop Alert',
      'body': 'Classic Denim Jacket is now LKR 7,999 (was LKR 8,999)',
      'time': '2 days ago',
      'unread': false,
      'icon': Icons.trending_down
    },
    {
      'title': 'New Collection',
      'body': 'Explore our new Fall/Winter collection now available',
      'time': '2 days ago',
      'unread': false,
      'icon': Icons.collections_outlined
    },
    {
      'title': 'Order Confirmed',
      'body': 'Your order #2821 has been confirmed and is being processed',
      'time': '3 days ago',
      'unread': false,
      'icon': Icons.check_circle_outline
    },
    {
      'title': 'Weekend Sale',
      'body': 'Up to 50% off on selected categories this weekend',
      'time': '4 days ago',
      'unread': false,
      'icon': Icons.local_offer_outlined
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(children: [
        Container(
          decoration: const BoxDecoration(gradient: AppColors.goldGradient),
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(children: [
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.1),
                        shape: BoxShape.circle),
                    child: const Icon(Icons.arrow_back_ios_new,
                        size: 16, color: Colors.black),
                  ),
                ),
                const SizedBox(width: 12),
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Notifications',
                      style: AppTextStyles.body(
                          size: 18,
                          weight: FontWeight.w700,
                          color: Colors.black)),
                  Text('3 unread',
                      style: AppTextStyles.body(size: 12, color: Colors.black)),
                ]),
                const Spacer(),
                GestureDetector(
                  onTap: () => Navigator.pushNamed(context, '/settings'),
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.1),
                        shape: BoxShape.circle),
                    child: const Icon(Icons.settings_outlined,
                        size: 18, color: Colors.black),
                  ),
                ),
              ]),
            ),
          ),
        ),
        // Filter tabs
        Container(
          color: AppColors.background,
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Row(children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              decoration: BoxDecoration(
                  gradient: AppColors.goldGradient,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.border)),
              child: Text('All',
                  style: AppTextStyles.body(
                      size: 14, weight: FontWeight.w500, color: Colors.black)),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                  color: AppColors.goldLight,
                  borderRadius: BorderRadius.circular(8)),
              child: Row(children: [
                Text('Unread',
                    style:
                        AppTextStyles.body(size: 14, weight: FontWeight.w500)),
                const SizedBox(width: 6),
                Container(
                  width: 20,
                  height: 20,
                  decoration: const BoxDecoration(
                      color: AppColors.gold, shape: BoxShape.circle),
                  child: Center(
                      child: Text('3',
                          style: AppTextStyles.label(
                              size: 10,
                              weight: FontWeight.w700,
                              letterSpacing: 0,
                              color: Colors.black))),
                ),
              ]),
            ),
          ]),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: _notifications.length,
            itemBuilder: (context, i) {
              final n = _notifications[i];
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                decoration: BoxDecoration(
                  color: n['unread'] ? const Color(0xFFFAFAFA) : Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border, width: 2),
                ),
                padding: const EdgeInsets.all(14),
                child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                            color: const Color(0x191A1A1A),
                            shape: BoxShape.circle),
                        child: Icon(n['icon'] as IconData,
                            size: 22, color: AppColors.dark),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                            Text(n['title'] as String,
                                style: AppTextStyles.body(
                                    size: 14, weight: FontWeight.w600)),
                            const SizedBox(height: 4),
                            Text(n['body'] as String,
                                style: AppTextStyles.body(
                                    color: const Color(0xFF6B7280), size: 13)),
                            const SizedBox(height: 6),
                            Row(children: [
                              const Icon(Icons.access_time,
                                  size: 12, color: Color(0xFF9CA3AF)),
                              const SizedBox(width: 4),
                              Text(n['time'] as String,
                                  style: AppTextStyles.body(
                                      color: const Color(0xFF9CA3AF),
                                      size: 12)),
                            ]),
                          ])),
                      if (n['unread'] == true)
                        Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                                color: AppColors.gold, shape: BoxShape.circle)),
                    ]),
              );
            },
          ),
        ),
      ]),
    );
  }
}

// ════════════════════════════ SETTINGS ════════════════════════════════════
class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool pushNotif = true, emailNotif = true, smsNotif = false;
  bool orderUpdates = true,
      promotions = true,
      newArrivals = false,
      priceDrops = true;
  bool biometric = true, faceId = false;

  final _firestoreService = FirestoreService();

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      body: user == null
          ? const Center(child: Text('Please log in'))
          : StreamBuilder<DocumentSnapshot>(
              stream: _firestoreService.getUserSettingsStream(user.uid),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                      child: CircularProgressIndicator(color: AppColors.gold));
                }
                final data =
                    snapshot.data?.data() as Map<String, dynamic>? ?? {};
                final name =
                    (data['name'] ?? user.displayName ?? '').toString();
                final email = (data['email'] ?? user.email ?? '').toString();
                final phone = (data['phone'] ?? '').toString();

                // Update local states from Firestore data if available
                if (data.containsKey('pushNotif')) {
                  pushNotif = data['pushNotif'] ?? true;
                  emailNotif = data['emailNotif'] ?? true;
                  smsNotif = data['smsNotif'] ?? false;
                  orderUpdates = data['orderUpdates'] ?? true;
                  promotions = data['promotions'] ?? true;
                  newArrivals = data['newArrivals'] ?? false;
                  priceDrops = data['priceDrops'] ?? true;
                  biometric = data['biometric'] ?? true;
                  faceId = data['faceId'] ?? false;
                }

                return CustomScrollView(
                  slivers: [
                    SliverToBoxAdapter(
                      child: Container(
                        decoration: const BoxDecoration(
                            gradient: AppColors.goldGradient),
                        child: SafeArea(
                          bottom: false,
                          child: Column(children: [
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 10),
                              child: Row(children: [
                                GestureDetector(
                                  onTap: () => Navigator.pop(context),
                                  child: Container(
                                    width: 40,
                                    height: 40,
                                    decoration: BoxDecoration(
                                        color: AppColors.goldLight,
                                        shape: BoxShape.circle),
                                    child: const Icon(Icons.arrow_back_ios_new,
                                        size: 16, color: Colors.black),
                                  ),
                                ),
                                const Expanded(
                                    child: Center(
                                        child: Text('Settings',
                                            style: TextStyle(
                                                fontFamily: 'Inter',
                                                fontSize: 20,
                                                fontWeight: FontWeight.w700,
                                                color: Colors.black)))),
                              ]),
                            ),
                          ]),
                        ),
                      ),
                    ),
                    SliverToBoxAdapter(
                      child: Container(
                        decoration: const BoxDecoration(
                            color: AppColors.background,
                            borderRadius: BorderRadius.vertical(
                                top: Radius.circular(32))),
                        padding: const EdgeInsets.all(20),
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('PERSONAL INFORMATION',
                                  style: AppTextStyles.label(
                                      color: const Color(0xFF9CA3AF),
                                      letterSpacing: 0.5)),
                              const SizedBox(height: 8),
                              _ProfileSection(
                                title: 'Account Details',
                                items: [
                                  _ProfileField(label: 'Name', value: name),
                                  _ProfileField(label: 'Email', value: email),
                                  _ProfileField(label: 'Phone', value: phone),
                                ],
                              ),
                              const SizedBox(height: 20),
                              Text('NOTIFICATIONS',
                                  style: AppTextStyles.label(
                                      color: const Color(0xFF9CA3AF),
                                      letterSpacing: 0.5)),
                              const SizedBox(height: 8),
                              Container(
                                decoration:
                                    AppDecorations.card(borderRadius: 12),
                                child: Column(children: [
                                  _ToggleItem(
                                      icon: Icons.notifications_outlined,
                                      title: 'Push Notifications',
                                      subtitle: 'Receive app notifications',
                                      value: pushNotif,
                                      onChanged: (v) =>
                                          _updateSetting('pushNotif', v)),
                                  const Divider(
                                      color: AppColors.border, height: 1),
                                  _ToggleItem(
                                      icon: Icons.email_outlined,
                                      title: 'Email Notifications',
                                      subtitle: 'Receive email updates',
                                      value: emailNotif,
                                      onChanged: (v) =>
                                          _updateSetting('emailNotif', v)),
                                  const Divider(
                                      color: AppColors.border, height: 1),
                                  _ToggleItem(
                                      icon: Icons.sms_outlined,
                                      title: 'SMS Notifications',
                                      subtitle: 'Receive text messages',
                                      value: smsNotif,
                                      onChanged: (v) =>
                                          _updateSetting('smsNotif', v)),
                                  const Divider(
                                      color: AppColors.border, height: 1),
                                  _ToggleItem(
                                      icon: Icons.local_shipping_outlined,
                                      title: 'Order Updates',
                                      subtitle: 'Track your orders',
                                      value: orderUpdates,
                                      onChanged: (v) =>
                                          _updateSetting('orderUpdates', v)),
                                  const Divider(
                                      color: AppColors.border, height: 1),
                                  _ToggleItem(
                                      icon: Icons.local_offer_outlined,
                                      title: 'Promotions & Offers',
                                      subtitle: 'Special deals and discounts',
                                      value: promotions,
                                      onChanged: (v) =>
                                          _updateSetting('promotions', v)),
                                  const Divider(
                                      color: AppColors.border, height: 1),
                                  _ToggleItem(
                                      icon: Icons.new_releases_outlined,
                                      title: 'New Arrivals',
                                      subtitle: 'Latest fashion updates',
                                      value: newArrivals,
                                      onChanged: (v) =>
                                          _updateSetting('newArrivals', v)),
                                  const Divider(
                                      color: AppColors.border, height: 1),
                                  _ToggleItem(
                                      icon: Icons.trending_down,
                                      title: 'Price Drops',
                                      subtitle: 'Wishlist item discounts',
                                      value: priceDrops,
                                      onChanged: (v) =>
                                          _updateSetting('priceDrops', v)),
                                ]),
                              ),
                            ]),
                      ),
                    ),
                  ],
                );
              }),
    );
  }

  void _updateSetting(String key, bool value) {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      _firestoreService.saveUserData(user.uid, {key: value});
    }
  }
}

class _SettingItem extends StatelessWidget {
  final IconData icon;
  final String title, subtitle;
  const _SettingItem(
      {required this.icon, required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(children: [
        Container(
          width: 40,
          height: 40,
          decoration: const BoxDecoration(
              color: Color(0xFFF3F4F6), shape: BoxShape.circle),
          child: Icon(icon, size: 20, color: AppColors.dark),
        ),
        const SizedBox(width: 14),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title,
              style: AppTextStyles.body(size: 14, weight: FontWeight.w500)),
          Text(subtitle,
              style:
                  AppTextStyles.body(color: const Color(0xFF6B7280), size: 12)),
        ]),
        const Spacer(),
        const Icon(Icons.arrow_forward_ios, size: 14, color: AppColors.grey),
      ]),
    );
  }
}

class _ToggleItem extends StatelessWidget {
  final IconData icon;
  final String title, subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;
  const _ToggleItem(
      {required this.icon,
      required this.title,
      required this.subtitle,
      required this.value,
      required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(children: [
        Container(
          width: 40,
          height: 40,
          decoration: const BoxDecoration(
              color: Color(0xFFF3F4F6), shape: BoxShape.circle),
          child: Icon(icon, size: 20, color: AppColors.dark),
        ),
        const SizedBox(width: 14),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title,
              style: AppTextStyles.body(size: 14, weight: FontWeight.w500)),
          Text(subtitle,
              style:
                  AppTextStyles.body(color: const Color(0xFF6B7280), size: 12)),
        ]),
        const Spacer(),
        GestureDetector(
          onTap: () => onChanged(!value),
          child: Container(
            width: 48,
            height: 28,
            decoration: BoxDecoration(
                color: value ? AppColors.gold : AppColors.goldLight,
                borderRadius: BorderRadius.circular(14)),
            child: AnimatedAlign(
              duration: const Duration(milliseconds: 200),
              alignment: value ? Alignment.centerRight : Alignment.centerLeft,
              child: Container(
                margin: const EdgeInsets.all(2),
                width: 24,
                height: 24,
                decoration: const BoxDecoration(
                    color: Colors.white, shape: BoxShape.circle),
              ),
            ),
          ),
        ),
      ]),
    );
  }
}

// ═══════════════════════════ SEARCH PAGE ══════════════════════════════════
class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final _searchController = TextEditingController();
  String _query = '';
  final List<String> _recentSearches = [
    'Cashmere coat',
    'Pearl necklace',
    'Designer tote'
  ];
  final List<String> _suggestions = [
    'Silk blouse',
    'Leather boots',
    'Kids dress',
    'Loafers'
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white.withOpacity(0.95),
        elevation: 0,
        leading: GestureDetector(
          onTap: () => Navigator.pop(context),
          child: Container(
            margin: const EdgeInsets.all(8),
            decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.8),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border)),
            child: const Icon(Icons.arrow_back_ios_new,
                size: 16, color: AppColors.dark),
          ),
        ),
        title: const MaisonLogo(),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(56),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
            child: Row(children: [
              Expanded(
                child: Container(
                  height: 48,
                  decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.8),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.border)),
                  child: Row(children: [
                    const SizedBox(width: 12),
                    const Icon(Icons.search, color: AppColors.grey, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: _searchController,
                        autofocus: true,
                        onChanged: (value) =>
                            setState(() => _query = value.trim()),
                        onSubmitted: _saveSearch,
                        style: AppTextStyles.body(color: Colors.black),
                        decoration: InputDecoration(
                          border: InputBorder.none,
                          hintText: 'Search luxury fashion...',
                          hintStyle: AppTextStyles.body(color: AppColors.grey),
                        ),
                      ),
                    ),
                    if (_query.isNotEmpty)
                      GestureDetector(
                        onTap: () {
                          _searchController.clear();
                          setState(() => _query = '');
                        },
                        child: const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 12),
                          child: Icon(Icons.close,
                              size: 18, color: AppColors.grey),
                        ),
                      ),
                  ]),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                height: 40,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                    gradient: AppColors.goldGradient,
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: const [
                      BoxShadow(
                          color: Color(0x66D4AF37),
                          blurRadius: 12,
                          offset: Offset(0, 4))
                    ]),
                child: Row(children: [
                  const Icon(Icons.tune, size: 18, color: AppColors.dark),
                  const SizedBox(width: 6),
                  Text('FILTERS', style: AppTextStyles.button(size: 12)),
                ]),
              ),
            ]),
          ),
        ),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirestoreService().getProductsStream(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
                child: CircularProgressIndicator(color: AppColors.gold));
          }

          final docs = snapshot.data?.docs ?? [];
          final allProducts = docs.isEmpty
              ? DummyData.products
                  .map((product) => Map<String, dynamic>.from(product))
                  .toList()
              : docs.map((doc) {
                  final product = doc.data() as Map<String, dynamic>;
                  return {'id': doc.id, ...product};
                }).toList();
          final products = allProducts.where((product) {
            if (_query.isEmpty) return true;
            final query = _query.toLowerCase();
            final name = (product['name'] ?? '').toString().toLowerCase();
            final category =
                (product['category'] ?? '').toString().toLowerCase();
            return name.contains(query) || category.contains(query);
          }).toList();

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              if (_query.isEmpty) ...[
                _SearchChipSection(
                  title: 'RECENT SEARCH',
                  items: _recentSearches,
                  icon: Icons.history,
                  onTap: _applySearch,
                ),
                const SizedBox(height: 18),
                _SearchChipSection(
                  title: 'SUGGEST FOR YOU',
                  items: _suggestions,
                  icon: Icons.auto_awesome_outlined,
                  onTap: _applySearch,
                ),
                const SizedBox(height: 18),
              ],
              SectionHeader(
                title: _query.isEmpty ? 'POPULAR ITEMS' : 'SEARCH RESULTS',
                actionText: _query.isEmpty ? 'View All' : null,
                onAction: () => Navigator.pushNamed(context, '/productListing'),
              ),
              const SizedBox(height: 12),
              if (products.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 60),
                  child: Center(
                    child: Text('No products found',
                        style: AppTextStyles.body(color: AppColors.grey)),
                  ),
                )
              else
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: 0.56,
                  ),
                  itemCount: products.length,
                  itemBuilder: (context, index) {
                    final product = products[index];
                    final original =
                        product['originalPrice'] ?? product['original'];
                    return ProductCard(
                      name: (product['name'] ?? '').toString(),
                      price: _priceText(product['price']),
                      originalPrice:
                          original == null ? null : _priceText(original),
                      discount: product['discount']?.toString(),
                      imageUrl: product['image']?.toString(),
                      rating: _doubleValue(product['rating'], 0),
                      reviewCount: _intValue(
                          product['reviewCount'] ?? product['reviews']),
                      onTap: () => Navigator.pushNamed(
                        context,
                        '/productDetails',
                        arguments: product,
                      ),
                      onAddToCart: () => _addToCart(context, product),
                      onAddToWishlist: () => _addToWishlist(context, product),
                    );
                  },
                ),
              const SizedBox(height: 24),
            ]),
          );
        },
      ),
    );
  }

  Future<void> _addToCart(
      BuildContext context, Map<String, dynamic> product) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      Navigator.pushNamed(context, '/login');
      return;
    }

    await FirestoreService().addToCart(user.uid, product);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Added to cart'),
        backgroundColor: AppColors.gold,
        action: SnackBarAction(
          label: 'VIEW CART',
          textColor: Colors.black,
          onPressed: () => Navigator.pushNamed(context, '/cart'),
        ),
      ),
    );
  }

  Future<void> _addToWishlist(
      BuildContext context, Map<String, dynamic> product) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      Navigator.pushNamed(context, '/login');
      return;
    }

    await FirestoreService().addToWishlist(user.uid, product);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Added to wishlist')),
    );
  }

  void _applySearch(String value) {
    _searchController.text = value;
    _searchController.selection =
        TextSelection.collapsed(offset: _searchController.text.length);
    _saveSearch(value);
    setState(() => _query = value.trim());
  }

  void _saveSearch(String value) {
    final text = value.trim();
    if (text.isEmpty) return;
    setState(() {
      _recentSearches
          .removeWhere((item) => item.toLowerCase() == text.toLowerCase());
      _recentSearches.insert(0, text);
      if (_recentSearches.length > 5) {
        _recentSearches.removeLast();
      }
      _query = text;
    });
  }
}

class _SearchChipSection extends StatelessWidget {
  final String title;
  final List<String> items;
  final IconData icon;
  final ValueChanged<String> onTap;

  const _SearchChipSection({
    required this.title,
    required this.items,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: AppTextStyles.heading(size: 13, letterSpacing: 2)),
      const SizedBox(height: 10),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: items
            .map(
              (item) => GestureDetector(
                onTap: () => onTap(item),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.9),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Icon(icon, size: 15, color: AppColors.gold),
                    const SizedBox(width: 6),
                    Text(item,
                        style: AppTextStyles.body(
                            color: AppColors.dark, size: 12)),
                  ]),
                ),
              ),
            )
            .toList(),
      ),
    ]);
  }
}

String _priceText(dynamic value) {
  if (value is int) return 'LKR ${_formatMoney(value)}';
  if (value is num) return 'LKR ${_formatMoney(value.round())}';
  final text = value?.toString() ?? '';
  return text.startsWith('LKR') ? text : 'LKR $text';
}

String _formatMoney(int value) {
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

int _intValue(dynamic value, [int fallback = 0]) {
  if (value is int) return value;
  if (value is num) return value.round();
  return int.tryParse(value?.toString() ?? '') ?? fallback;
}

double _doubleValue(dynamic value, [double fallback = 0]) {
  if (value is double) return value;
  if (value is num) return value.toDouble();
  return double.tryParse(value?.toString() ?? '') ?? fallback;
}

// ══════════════════════════════ MY ORDERS ══════════════════════════════════
class OrdersPage extends StatelessWidget {
  const OrdersPage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final firestoreService = FirestoreService();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.white.withOpacity(0.95),
        elevation: 0,
        leading: GestureDetector(
          onTap: () => Navigator.pop(context),
          child: Container(
            margin: const EdgeInsets.all(8),
            decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.8),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border)),
            child: const Icon(Icons.arrow_back_ios_new,
                size: 16, color: AppColors.dark),
          ),
        ),
        title: const MaisonLogo(),
      ),
      body: user == null
          ? const Center(child: Text('Please login to view orders'))
          : StreamBuilder<QuerySnapshot>(
              stream: firestoreService.getOrdersStream(user.uid),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                      child: CircularProgressIndicator(color: AppColors.gold));
                }

                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.shopping_bag_outlined,
                            size: 64, color: AppColors.greyLight),
                        const SizedBox(height: 16),
                        Text('No orders yet',
                            style: AppTextStyles.body(color: AppColors.grey)),
                      ],
                    ),
                  );
                }

                final orders = [...snapshot.data!.docs];
                orders.sort((a, b) {
                  final aData = a.data() as Map<String, dynamic>;
                  final bData = b.data() as Map<String, dynamic>;
                  final aDate = (aData['createdAt'] as Timestamp?)?.toDate();
                  final bDate = (bData['createdAt'] as Timestamp?)?.toDate();
                  if (aDate == null && bDate == null) return 0;
                  if (aDate == null) return 1;
                  if (bDate == null) return -1;
                  return bDate.compareTo(aDate);
                });

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: orders.length,
                  itemBuilder: (context, index) {
                    final order = orders[index].data() as Map<String, dynamic>;
                    final date = (order['createdAt'] as Timestamp?)?.toDate();
                    final items = (order['items'] as List?) ?? [];

                    return GestureDetector(
                        onTap: () => Navigator.pushNamed(
                              context,
                              '/orderTracking',
                              arguments: {
                                'id': orders[index].id,
                                'order': order
                              },
                            ),
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 16),
                          padding: const EdgeInsets.all(16),
                          decoration: AppDecorations.card(borderRadius: 16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                      'Order #${orders[index].id.substring(0, 8).toUpperCase()}',
                                      style: AppTextStyles.body(
                                          weight: FontWeight.w600)),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: AppColors.gold.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(order['status'] ?? 'Processing',
                                        style: AppTextStyles.label(
                                            color: AppColors.gold, size: 10)),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                  date != null
                                      ? 'Placed on ${date.day}/${date.month}/${date.year}'
                                      : 'Processing date...',
                                  style: AppTextStyles.body(
                                      color: AppColors.grey, size: 12)),
                              const SizedBox(height: 12),
                              const Divider(color: AppColors.border),
                              const SizedBox(height: 12),
                              Text('${items.length} items',
                                  style: AppTextStyles.body(
                                      color: AppColors.grey, size: 12)),
                              const SizedBox(height: 6),
                              Text('Total: ${_priceText(order['total'])}',
                                  style: AppTextStyles.price(size: 16)),
                            ],
                          ),
                        ));
                  },
                );
              },
            ),
    );
  }
}

// ═══════════════════════ ORDER TRACKING PAGE ══════════════════════════════
class OrderTrackingPage extends StatelessWidget {
  const OrderTrackingPage({super.key});

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments;
    final argMap = args is Map ? Map<String, dynamic>.from(args) : {};
    final orderId = (argMap['id'] ?? '').toString();
    final passedOrder = argMap['order'] is Map
        ? Map<String, dynamic>.from(argMap['order'] as Map)
        : null;

    if (passedOrder != null) {
      return _OrderTrackingView(orderId: orderId, order: passedOrder);
    }

    if (orderId.isEmpty) {
      return const _OrderTrackingView(orderId: '', order: {});
    }

    return FutureBuilder<DocumentSnapshot>(
      future:
          FirebaseFirestore.instance.collection('orders').doc(orderId).get(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body:
                Center(child: CircularProgressIndicator(color: AppColors.gold)),
          );
        }

        final order = snapshot.data?.data() as Map<String, dynamic>? ?? {};
        return _OrderTrackingView(orderId: orderId, order: order);
      },
    );
  }
}

class _OrderTrackingView extends StatelessWidget {
  final String orderId;
  final Map<String, dynamic> order;

  const _OrderTrackingView({required this.orderId, required this.order});

  @override
  Widget build(BuildContext context) {
    final status = (order['status'] ?? 'Processing').toString();
    final canCancel =
        orderId.isNotEmpty && !['Cancelled', 'Delivered'].contains(status);
    final items = (order['items'] as List?) ?? [];
    final total = order['total'] ?? 0;
    final shipping = order['shippingAddress'] is Map
        ? Map<String, dynamic>.from(order['shippingAddress'] as Map)
        : <String, dynamic>{};
    final createdAt = (order['createdAt'] as Timestamp?)?.toDate();
    final dateText = createdAt == null
        ? 'Processing date'
        : '${createdAt.day}/${createdAt.month}/${createdAt.year}';
    final shortId = orderId.isEmpty
        ? 'PENDING'
        : orderId
            .substring(0, orderId.length < 8 ? orderId.length : 8)
            .toUpperCase();

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Container(
              decoration: const BoxDecoration(gradient: AppColors.goldGradient),
              child: SafeArea(
                bottom: false,
                child: Column(children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 10),
                    child: Row(children: [
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                              color: AppColors.goldLight,
                              shape: BoxShape.circle),
                          child: const Icon(Icons.arrow_back_ios_new,
                              size: 16, color: Colors.black),
                        ),
                      ),
                      const Expanded(
                          child: Center(
                              child: Text('Track Order',
                                  style: TextStyle(
                                      fontFamily: 'Inter',
                                      fontSize: 18,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.black)))),
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                            color: const Color(0xFFF8EBCF),
                            shape: BoxShape.circle),
                        child: const Icon(Icons.share_outlined,
                            size: 18, color: Colors.black),
                      ),
                    ]),
                  ),
                  const SizedBox(height: 8),
                  Text('Order ID',
                      style: AppTextStyles.body(color: Colors.black, size: 14)),
                  const SizedBox(height: 4),
                  Text('#$shortId',
                      style: AppTextStyles.body(
                          color: Colors.black,
                          size: 20,
                          weight: FontWeight.w700)),
                  const SizedBox(height: 12),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                        color: AppColors.goldLight,
                        borderRadius: BorderRadius.circular(20)),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      const Icon(Icons.local_shipping_outlined,
                          size: 16, color: Colors.black),
                      const SizedBox(width: 8),
                      Text(status,
                          style: AppTextStyles.body(
                              color: Colors.black,
                              size: 14,
                              weight: FontWeight.w500)),
                    ]),
                  ),
                  const SizedBox(height: 16),
                  // Delivery info banner
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                          color: AppColors.goldLight,
                          borderRadius: BorderRadius.circular(16),
                          border:
                              Border.all(color: Colors.white.withOpacity(0.2))),
                      child: Row(children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: const BoxDecoration(
                              color: Colors.white, shape: BoxShape.circle),
                          child: const Icon(Icons.calendar_today_outlined,
                              size: 22, color: Colors.black),
                        ),
                        const SizedBox(width: 12),
                        Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Placed On',
                                  style: AppTextStyles.body(
                                      color: Colors.black, size: 12)),
                              Text(dateText,
                                  style: AppTextStyles.body(
                                      color: Colors.black,
                                      size: 16,
                                      weight: FontWeight.w700)),
                            ]),
                        const Spacer(),
                        Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text('${items.length}',
                                  style: AppTextStyles.body(
                                      color: Colors.black,
                                      size: 24,
                                      weight: FontWeight.w700)),
                              Text('Items',
                                  style: AppTextStyles.body(
                                      color: Colors.black, size: 12)),
                            ]),
                      ]),
                    ),
                  ),
                ]),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Container(
              margin: const EdgeInsets.only(top: 1),
              decoration: const BoxDecoration(
                  color: AppColors.background,
                  borderRadius:
                      BorderRadius.vertical(top: Radius.circular(32))),
              padding: const EdgeInsets.all(16),
              child: Column(children: [
                Text('Order Timeline',
                    style:
                        AppTextStyles.body(size: 18, weight: FontWeight.w700)),
                const SizedBox(height: 16),
                // Timeline
                ...[
                  {
                    'title': 'Order Confirmed',
                    'subtitle': 'Jan 15, 2025 • 10:30 AM',
                    'done': true
                  },
                  {
                    'title': 'Processing',
                    'subtitle': 'Jan 16, 2025 • 2:00 PM',
                    'done': true
                  },
                  {
                    'title': 'Shipped',
                    'subtitle': 'Jan 17, 2025 • 9:00 AM',
                    'done': true
                  },
                  {
                    'title': 'Out for Delivery',
                    'subtitle': 'Expected Jan 20, 2025',
                    'done': false
                  },
                  {'title': 'Delivered', 'subtitle': 'Pending', 'done': false},
                ].asMap().entries.map((e) {
                  final step = e.value;
                  final isDone = step['done'] as bool;
                  return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Column(children: [
                          Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              gradient: isDone ? AppColors.goldGradient : null,
                              color: isDone ? null : AppColors.border,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                                isDone
                                    ? Icons.check
                                    : Icons.radio_button_unchecked,
                                size: 16,
                                color:
                                    isDone ? AppColors.dark : AppColors.grey),
                          ),
                          if (e.key < 4)
                            Container(
                                width: 2,
                                height: 32,
                                color:
                                    isDone ? AppColors.gold : AppColors.border),
                        ]),
                        const SizedBox(width: 14),
                        Padding(
                          padding: const EdgeInsets.only(top: 6, bottom: 16),
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(step['title'] as String,
                                    style: AppTextStyles.body(
                                        size: 14,
                                        weight: isDone
                                            ? FontWeight.w600
                                            : FontWeight.w400,
                                        color: isDone
                                            ? AppColors.dark
                                            : AppColors.grey)),
                                Text(
                                    e.key == 0
                                        ? dateText
                                        : step['subtitle'] as String,
                                    style: AppTextStyles.label(
                                        size: 11,
                                        letterSpacing: 0,
                                        color: isDone
                                            ? AppColors.grey
                                            : AppColors.greyLight)),
                              ]),
                        ),
                      ]);
                }),
                if (shipping.isNotEmpty) ...[
                  Container(
                    width: double.infinity,
                    decoration: AppDecorations.card(borderRadius: 12),
                    padding: const EdgeInsets.all(16),
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Shipping Address',
                              style: AppTextStyles.body(
                                  size: 16, weight: FontWeight.w700)),
                          const SizedBox(height: 10),
                          Text((shipping['name'] ?? '').toString(),
                              style: AppTextStyles.body(size: 14)),
                          Text((shipping['address'] ?? '').toString(),
                              style: AppTextStyles.body(
                                  color: AppColors.grey, size: 13)),
                          Text(
                              '${shipping['city'] ?? ''} ${shipping['postalCode'] ?? ''}',
                              style: AppTextStyles.body(
                                  color: AppColors.grey, size: 13)),
                          Text((shipping['phone'] ?? '').toString(),
                              style: AppTextStyles.body(
                                  color: AppColors.grey, size: 13)),
                        ]),
                  ),
                  const SizedBox(height: 16),
                ],
                Container(
                  width: double.infinity,
                  decoration: AppDecorations.card(borderRadius: 12),
                  padding: const EdgeInsets.all(16),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Order Items',
                            style: AppTextStyles.body(
                                size: 16, weight: FontWeight.w700)),
                        const SizedBox(height: 12),
                        if (items.isEmpty)
                          Text('No item details available',
                              style: AppTextStyles.body(
                                  color: AppColors.grey, size: 13))
                        else
                          ...items.map((rawItem) {
                            final item = rawItem is Map
                                ? Map<String, dynamic>.from(rawItem)
                                : <String, dynamic>{};
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: Row(children: [
                                Expanded(
                                  child: Text(
                                    (item['name'] ?? 'Product').toString(),
                                    style: AppTextStyles.body(size: 13),
                                  ),
                                ),
                                Text('x${item['qty'] ?? 1}',
                                    style: AppTextStyles.body(
                                        color: AppColors.grey, size: 12)),
                                const SizedBox(width: 12),
                                Text(_priceText(item['price']),
                                    style: AppTextStyles.body(
                                        size: 13, weight: FontWeight.w600)),
                              ]),
                            );
                          }),
                      ]),
                ),
                const SizedBox(height: 16),
                // Order summary
                Container(
                  decoration: AppDecorations.card(borderRadius: 12),
                  padding: const EdgeInsets.all(16),
                  child: Column(children: [
                    Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Subtotal',
                              style: AppTextStyles.body(
                                  color: const Color(0xFF6B7280), size: 14)),
                          Text(_priceText(total),
                              style: AppTextStyles.body(
                                  size: 14, weight: FontWeight.w500)),
                        ]),
                    const SizedBox(height: 10),
                    Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Delivery Fee',
                              style: AppTextStyles.body(
                                  color: const Color(0xFF6B7280), size: 14)),
                          Row(children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                  color: AppColors.gold.withOpacity(0.4),
                                  borderRadius: BorderRadius.circular(2)),
                              child: Text('Free',
                                  style: AppTextStyles.body(
                                      color: AppColors.gold,
                                      size: 14,
                                      weight: FontWeight.w500)),
                            ),
                          ]),
                        ]),
                    const SizedBox(height: 10),
                    const Divider(color: AppColors.border),
                    Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Total',
                              style: AppTextStyles.body(
                                  size: 16, weight: FontWeight.w700)),
                          Text(_priceText(total),
                              style: AppTextStyles.body(
                                  size: 18, weight: FontWeight.w700)),
                        ]),
                  ]),
                ),
                const SizedBox(height: 16),
                // Help
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                      color: const Color(0xFFFEF3C7),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFFCD34D))),
                  child: Column(children: [
                    Row(children: [
                      const Icon(Icons.help_outline,
                          size: 20, color: Color(0xFF92400E)),
                      const SizedBox(width: 8),
                      Text('Need Help?',
                          style: AppTextStyles.body(
                              color: const Color(0xFF92400E),
                              size: 14,
                              weight: FontWeight.w500)),
                    ]),
                    const SizedBox(height: 8),
                    Text(
                        'Contact our support team if you have any questions about your order.',
                        style: AppTextStyles.body(
                            color: const Color(0xFF78350F), size: 12)),
                  ]),
                ),
                const SizedBox(height: 16),
                Row(children: [
                  Expanded(
                      child: Container(
                    height: 48,
                    decoration: BoxDecoration(
                        color: AppColors.border,
                        borderRadius: BorderRadius.circular(12)),
                    child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.headset_mic_outlined,
                              size: 18, color: AppColors.dark),
                          const SizedBox(width: 8),
                          Text('Contact Support',
                              style: AppTextStyles.body(
                                  size: 14, weight: FontWeight.w500)),
                        ]),
                  )),
                  const SizedBox(width: 12),
                  Expanded(
                      child: Container(
                    height: 48,
                    decoration: BoxDecoration(
                        color: AppColors.goldLight,
                        borderRadius: BorderRadius.circular(12)),
                    child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.download_outlined,
                              size: 18, color: Colors.black),
                          const SizedBox(width: 8),
                          Text('Download Invoice',
                              style: AppTextStyles.body(
                                  size: 14,
                                  weight: FontWeight.w500,
                                  color: Colors.black)),
                        ]),
                  )),
                ]),
                if (canCancel) ...[
                  const SizedBox(height: 12),
                  GestureDetector(
                    onTap: () => _showCancelOrderDialog(context),
                    child: Container(
                      height: 48,
                      decoration: BoxDecoration(
                        color: const Color(0xFFFEE2E2),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFFCA5A5)),
                      ),
                      child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.cancel_outlined,
                                size: 18, color: Color(0xFFB91C1C)),
                            const SizedBox(width: 8),
                            Text('Cancel Order',
                                style: AppTextStyles.body(
                                  size: 14,
                                  weight: FontWeight.w600,
                                  color: const Color(0xFFB91C1C),
                                )),
                          ]),
                    ),
                  ),
                ],
                const SizedBox(height: 32),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showCancelOrderDialog(BuildContext context) async {
    final shouldCancel = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Cancel Order'),
        content: const Text('Are you sure you want to cancel this order?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('No'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text(
              'Cancel Order',
              style: TextStyle(color: Color(0xFFB91C1C)),
            ),
          ),
        ],
      ),
    );

    if (shouldCancel != true) return;

    await FirestoreService().cancelOrder(orderId);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Order cancelled')),
    );
    Navigator.pushReplacementNamed(
      context,
      '/orderTracking',
      arguments: {'id': orderId},
    );
  }
}
