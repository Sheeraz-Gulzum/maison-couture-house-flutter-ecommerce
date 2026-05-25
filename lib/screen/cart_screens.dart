import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../theme/app_theme.dart';
import '../widgets/shared_widget.dart';
import '../services/firestore_service.dart';

// ══════════════════════════════ CART PAGE ═════════════════════════════════
class CartPage extends StatefulWidget {
  const CartPage({super.key});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  final _firestoreService = FirestoreService();
  /*int _subtotal() =>
      FirestoreService.fold(0, (s, i) => s + (i['price'] as int) * (i['qty'] as int));

  void _updateQty(int index, int delta) {
    setState(() {
      final newQty = (FirestoreService[index]['qty'] as int) + delta;
      if (newQty < 1) {
       FirestoreService.removeAt(index);
      } else {
        FirestoreService[index]['qty'] = newQty;
      }
    });
  }*/

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      return Scaffold(
        body: Center(
          child: Text('Please login to view your cart',
              style: AppTextStyles.body()),
        ),
      );
    }

    return StreamBuilder<QuerySnapshot>(
      stream: _firestoreService.getCartStream(user.uid),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body:
                Center(child: CircularProgressIndicator(color: AppColors.gold)),
          );
        }

        final cartItems = snapshot.data?.docs ?? [];
        final itemsData =
            cartItems.map((d) => d.data() as Map<String, dynamic>).toList();

        int subtotal = 0;
        int discountSavings = 0;
        for (var item in itemsData) {
          final price = _moneyValue(item['price']);
          final qty = _intValue(item['qty'], 1);
          final original =
              _moneyValue(item['originalPrice'] ?? item['original'], price);
          subtotal += price * qty;
          discountSavings += (original - price) * qty;
        }
        final total = subtotal + 500; // Adding 500 LKR fixed fee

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
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('SHOPPING CART',
                  style: AppTextStyles.heading(size: 20, letterSpacing: 3)),
              const SizedBox(height: 4),
              Text('${cartItems.length} items in your cart',
                  style: AppTextStyles.body(color: AppColors.grey)),
              const SizedBox(height: 16),
              if (cartItems.isEmpty)
                Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 60),
                    child: Column(
                      children: [
                        const Icon(Icons.shopping_bag_outlined,
                            size: 64, color: AppColors.greyLight),
                        const SizedBox(height: 16),
                        Text('Your cart is empty',
                            style: AppTextStyles.body(color: AppColors.grey)),
                      ],
                    ),
                  ),
                )
              else
                ...cartItems.map((doc) {
                  final item = doc.data() as Map<String, dynamic>;
                  final itemId = doc.id;
                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: AppDecorations.card(borderRadius: 20),
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ClipRRect(
                            borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(20)),
                            child: Stack(children: [
                              ((item['image'] ?? '')
                                      .toString()
                                      .startsWith('http'))
                                  ? Image.network(item['image'] ?? '',
                                      height: 180,
                                      width: double.infinity,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, __, ___) => Container(
                                          height: 180,
                                          color: AppColors.cream,
                                          child: const Icon(Icons.image,
                                              color: AppColors.gold, size: 40)))
                                  : Image.asset(item['image'] ?? '',
                                      height: 180,
                                      width: double.infinity,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, __, ___) => Container(
                                          height: 180,
                                          color: AppColors.cream,
                                          child: const Icon(Icons.image,
                                              color: AppColors.gold,
                                              size: 40))),
                              if (item['discount'] != null)
                                Positioned(
                                    top: 12,
                                    left: 12,
                                    child:
                                        DiscountBadge(text: item['discount'])),
                              Positioned(
                                top: 12,
                                right: 12,
                                child: GestureDetector(
                                  onTap: () => _firestoreService.removeFromCart(
                                      user.uid, itemId),
                                  child: Container(
                                      width: 32,
                                      height: 32,
                                      decoration: const BoxDecoration(
                                          color: Color(0xFFD9D9D9),
                                          shape: BoxShape.circle),
                                      child: const Icon(Icons.close,
                                          size: 16, color: AppColors.dark)),
                                ),
                              ),
                            ]),
                          ),
                          // Product info
                          Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(item['name'] ?? '',
                                      style: AppTextStyles.body(
                                          size: 15, weight: FontWeight.w500)),
                                  const SizedBox(height: 4),
                                  Text(item['category'] ?? '',
                                      style: AppTextStyles.body(
                                          color: AppColors.grey, size: 11)),
                                  const SizedBox(height: 12),
                                  Row(children: [
                                    Container(
                                      height: 36,
                                      decoration: BoxDecoration(
                                          color: Colors.white.withOpacity(0.8),
                                          borderRadius:
                                              BorderRadius.circular(10),
                                          border: Border.all(
                                              color: AppColors.border)),
                                      child: Row(children: [
                                        GestureDetector(
                                            onTap: () =>
                                                _firestoreService.updateCartQty(
                                                    user.uid, itemId, -1),
                                            child: const Padding(
                                                padding: EdgeInsets.symmetric(
                                                    horizontal: 10),
                                                child: Icon(Icons.remove,
                                                    size: 16,
                                                    color: AppColors.dark))),
                                        Container(
                                            width: 1,
                                            height: 36,
                                            color: AppColors.border),
                                        SizedBox(
                                            width: 36,
                                            child: Center(
                                                child: Text('${item['qty']}',
                                                    style: AppTextStyles.body(
                                                        weight: FontWeight.w500,
                                                        size: 13)))),
                                        Container(
                                            width: 1,
                                            height: 36,
                                            color: AppColors.border),
                                        GestureDetector(
                                            onTap: () =>
                                                _firestoreService.updateCartQty(
                                                    user.uid, itemId, 1),
                                            child: const Padding(
                                                padding: EdgeInsets.symmetric(
                                                    horizontal: 10),
                                                child: Icon(Icons.add,
                                                    size: 16,
                                                    color: AppColors.dark))),
                                      ]),
                                    ),
                                    const Spacer(),
                                    Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.end,
                                        children: [
                                          Text(
                                              'LKR ${_formatMoney(_moneyValue(item['price']) * _intValue(item['qty'], 1))}',
                                              style: AppTextStyles.price(
                                                  size: 18)),
                                          if (item['originalPrice'] != null ||
                                              item['original'] != null)
                                            Text(
                                                _moneyText(
                                                    item['originalPrice'] ??
                                                        item['original']),
                                                style: AppTextStyles.body(
                                                        color:
                                                            AppColors.greyLight,
                                                        size: 12)
                                                    .copyWith(
                                                        decoration:
                                                            TextDecoration
                                                                .lineThrough)),
                                        ]),
                                  ]),
                                ]),
                          ),
                        ]),
                  );
                }),
              if (cartItems.isNotEmpty) ...[
                const SizedBox(height: 4),
                Container(
                  decoration: AppDecorations.card(borderRadius: 20),
                  padding: const EdgeInsets.all(16),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('ORDER SUMMARY',
                            style: AppTextStyles.heading(
                                size: 13, letterSpacing: 2)),
                        const SizedBox(height: 16),
                        _SummaryRow(label: 'Subtotal', value: 'LKR $subtotal'),
                        const SizedBox(height: 10),
                        _SummaryRow(
                            label: 'Savings',
                            value: '- LKR $discountSavings',
                            valueColor: AppColors.gold,
                            labelColor: AppColors.gold),
                        const SizedBox(height: 10),
                        Row(children: [
                          Text('Delivery Fee',
                              style: AppTextStyles.body(
                                  color: AppColors.grey, size: 13)),
                          const Spacer(),
                          Text('LKR 500',
                              style: AppTextStyles.body(
                                  color: AppColors.gold,
                                  size: 14,
                                  weight: FontWeight.w500)),
                        ]),
                        const SizedBox(height: 12),
                        const Divider(color: AppColors.border),
                        const SizedBox(height: 8),
                        Row(children: [
                          Text('TOTAL',
                              style: AppTextStyles.heading(
                                  size: 16, letterSpacing: 2)),
                          const Spacer(),
                          Text('LKR $total',
                              style: AppTextStyles.price(size: 20)),
                        ]),
                        const SizedBox(height: 24),
                        GoldButton(
                          text: 'PROCEED TO CHECKOUT',
                          height: 56,
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => CheckoutPage(
                                cartItems: itemsData,
                                total: total.toDouble(),
                              ),
                            ),
                          ),
                        ),
                      ]),
                ),
              ],
              const SizedBox(height: 24),
            ]),
          ),
        );
      },
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? labelColor;
  final Color? valueColor;

  const _SummaryRow(
      {required this.label,
      required this.value,
      this.labelColor,
      this.valueColor});

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      Text(label,
          style: AppTextStyles.body(
              color: labelColor ?? AppColors.grey, size: 13)),
      const Spacer(),
      Text(value,
          style: AppTextStyles.body(
              color: valueColor ?? AppColors.dark,
              size: 14,
              weight: FontWeight.w500)),
    ]);
  }
}

int _intValue(dynamic value, [int fallback = 0]) {
  if (value is int) return value;
  if (value is num) return value.round();
  return int.tryParse(value?.toString() ?? '') ?? fallback;
}

int _moneyValue(dynamic value, [int fallback = 0]) {
  if (value == null) return fallback;
  if (value is int) return value;
  if (value is num) return value.round();
  final text = value.toString().replaceAll(RegExp(r'[^0-9]'), '');
  return int.tryParse(text) ?? fallback;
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

String _moneyText(dynamic value) {
  final text = value?.toString() ?? '';
  if (text.startsWith('LKR')) return text;
  return 'LKR ${_formatMoney(_moneyValue(value))}';
}

// ══════════════════════════ CHECKOUT PAGE ═════════════════════════════════
class CheckoutPage extends StatefulWidget {
  final List<Map<String, dynamic>> cartItems;
  final double total;

  const CheckoutPage({super.key, this.cartItems = const [], this.total = 0.0});

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  int _step = 0;
  int _delivery = 0;
  final _nameController = TextEditingController();
  final _addressController = TextEditingController();
  final _cityController = TextEditingController();
  final _postalController = TextEditingController();
  final _phoneController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadProfileDetails();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    _postalController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _loadProfileDetails() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final doc = await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .get();
    final data = doc.data() ?? {};
    final addresses = data['addresses'];
    final address = addresses is List && addresses.isNotEmpty
        ? Map<String, dynamic>.from(addresses.first as Map)
        : <String, dynamic>{};

    if (!mounted) return;
    _nameController.text =
        (address['name'] ?? data['name'] ?? user.displayName ?? '').toString();
    _addressController.text = (address['address'] ?? '').toString();
    _cityController.text = (address['city'] ?? '').toString();
    _phoneController.text =
        (address['phone'] ?? data['phone'] ?? '').toString();
  }

  Map<String, dynamic> _shippingAddress() {
    return {
      'name': _nameController.text.trim(),
      'address': _addressController.text.trim(),
      'city': _cityController.text.trim(),
      'postalCode': _postalController.text.trim(),
      'phone': _phoneController.text.trim(),
      'delivery': _delivery == 0 ? 'Standard Delivery' : 'Express Delivery',
    };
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
        title: Text('CHECKOUT',
            style: AppTextStyles.heading(size: 16, letterSpacing: 2)),
        actions: [const MaisonLogo(), const SizedBox(width: 16)],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(children: [
          // Step indicator
          _StepIndicator(currentStep: _step),
          const SizedBox(height: 24),
          // Shipping Address
          const _SectionTitle(title: 'SHIPPING ADDRESS'),
          //
          const SizedBox(height: 12),
          Container(
            decoration: AppDecorations.card(borderRadius: 16),
            padding: const EdgeInsets.all(16),
            child: Column(children: [
              MaisonInput(
                  label: 'Full Name',
                  hint: 'John Doe',
                  controller: _nameController),
              const SizedBox(height: 12),
              MaisonInput(
                  label: 'Address',
                  hint: '123 Fashion Avenue',
                  controller: _addressController),
              const SizedBox(height: 12),
              Row(children: [
                Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      Text('City', style: AppTextStyles.label()),
                      const SizedBox(height: 6),
                      Container(
                          height: 44,
                          decoration: AppDecorations.inputField(),
                          child: Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 12),
                              child: TextField(
                                  controller: _cityController,
                                  decoration: const InputDecoration(
                                      border: InputBorder.none)))),
                    ])),
                const SizedBox(width: 12),
                Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      Text('Postal Code', style: AppTextStyles.label()),
                      const SizedBox(height: 6),
                      Container(
                          height: 44,
                          decoration: AppDecorations.inputField(),
                          child: Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 12),
                              child: TextField(
                                  controller: _postalController,
                                  decoration: const InputDecoration(
                                      border: InputBorder.none)))),
                    ])),
              ]),
              MaisonInput(
                  label: 'Phone Number',
                  hint: '+94 077 123 4567',
                  controller: _phoneController,
                  keyboardType: TextInputType.phone),
            ]),
          ),
          const SizedBox(height: 20),
          const _SectionTitle(title: 'DELIVERY OPTIONS'),
          const SizedBox(height: 12),
          _DeliveryOption(
              title: 'Standard Delivery',
              subtitle: '3-5 business days',
              price: 'LKR 500',
              selected: _delivery == 0,
              onTap: () => setState(() => _delivery = 0)),
          const SizedBox(height: 8),
          _DeliveryOption(
              title: 'Express Delivery',
              subtitle: 'Delivery in 1-2 business days',
              price: 'LKR 1500',
              selected: _delivery == 1,
              onTap: () => setState(() => _delivery = 1)),
          const SizedBox(height: 24),
          GoldButton(
            text: 'CONTINUE TO PAYMENT',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => PaymentPage(
                  cartItems: widget.cartItems,
                  total: widget.total,
                  shippingAddress: _shippingAddress(),
                ),
              ),
            ),
          ),
          const SizedBox(height: 32),
        ]),
      ),
    );
  }
}

class _StepIndicator extends StatelessWidget {
  final int currentStep;
  const _StepIndicator({required this.currentStep});

  @override
  Widget build(BuildContext context) {
    final steps = ['Shipping', 'Payment', 'Review'];
    return Row(
      children: List.generate(steps.length, (i) {
        final active = i == currentStep;
        return Expanded(
          child: Row(children: [
            if (i > 0)
              Expanded(
                  child: Container(height: 2, color: const Color(0x7FE8E3D8))),
            Column(children: [
              Container(
                width: 27,
                height: 27,
                decoration: BoxDecoration(
                  gradient: active ? AppColors.goldGradient : null,
                  color: active ? null : const Color(0x7FE8E3D8),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Center(
                    child: Text('${i + 1}',
                        style: AppTextStyles.body(
                            size: 13,
                            weight: FontWeight.w600,
                            color: active ? AppColors.dark : AppColors.grey))),
              ),
              const SizedBox(height: 4),
              Text(steps[i],
                  style: AppTextStyles.label(
                      size: 10,
                      color: active ? AppColors.dark : AppColors.grey,
                      letterSpacing: 0)),
            ]),
          ]),
        );
      }),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  final Widget? trailing;
  const _SectionTitle({required this.title, this.trailing});

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      Text(title, style: AppTextStyles.heading(size: 14, letterSpacing: 2)),
      if (trailing != null) ...[const Spacer(), trailing!],
    ]);
  }
}

class _DeliveryOption extends StatelessWidget {
  final String title, subtitle, price;
  final bool selected;
  final VoidCallback onTap;
  const _DeliveryOption(
      {required this.title,
      required this.subtitle,
      required this.price,
      required this.selected,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Opacity(
        opacity: selected ? 1 : 0.5,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color:
                selected ? AppColors.gold.withOpacity(0.2) : AppColors.cardBg,
            borderRadius: BorderRadius.circular(16),
            border:
                Border.all(color: selected ? AppColors.gold : AppColors.border),
          ),
          child: Row(children: [
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.gold),
              ),
              child: selected
                  ? Center(
                      child: Container(
                          width: 10,
                          height: 10,
                          decoration: const BoxDecoration(
                              color: AppColors.gold, shape: BoxShape.circle)))
                  : null,
            ),
            const SizedBox(width: 14),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title,
                  style: AppTextStyles.body(size: 13, weight: FontWeight.w500)),
              Text(subtitle,
                  style: AppTextStyles.body(color: AppColors.grey, size: 11)),
            ]),
            const Spacer(),
            Text(price,
                style: AppTextStyles.body(size: 13, weight: FontWeight.w600)),
          ]),
        ),
      ),
    );
  }
}

// ══════════════════════════ PAYMENT PAGE ══════════════════════════════════
class PaymentPage extends StatefulWidget {
  final List<Map<String, dynamic>> cartItems;
  final double total;
  final Map<String, dynamic> shippingAddress;

  const PaymentPage({
    super.key,
    this.cartItems = const [],
    this.total = 0.0,
    this.shippingAddress = const {},
  });

  @override
  State<PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends State<PaymentPage> {
  int _payMethod = 0;
  bool _isProcessing = false;
  final _cardNumberController = TextEditingController();
  final _cardholderController = TextEditingController();
  final _expiryController = TextEditingController();
  final _cvvController = TextEditingController();

  @override
  void dispose() {
    _cardNumberController.dispose();
    _cardholderController.dispose();
    _expiryController.dispose();
    _cvvController.dispose();
    super.dispose();
  }

  Future<void> _handlePayment() async {
    if (_payMethod == 0 && !_validateCardDetails()) return;

    setState(() => _isProcessing = true);
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      final orderId = await FirestoreService().placeOrder(
        user.uid,
        widget.cartItems,
        widget.total,
        shippingAddress: widget.shippingAddress,
        paymentMethod: _paymentMethodLabel(),
      );
      if (!mounted) return;
      Navigator.pushNamedAndRemoveUntil(
        context,
        '/orderTracking',
        (route) => route.isFirst,
        arguments: {'id': orderId},
      );
    }
    setState(() => _isProcessing = false);
  }

  bool _validateCardDetails() {
    if (_cardNumberController.text.trim().isEmpty ||
        _cardholderController.text.trim().isEmpty ||
        _expiryController.text.trim().isEmpty ||
        _cvvController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter all card details')),
      );
      return false;
    }

    return true;
  }

  String _paymentMethodLabel() {
    switch (_payMethod) {
      case 1:
        return 'Cash on Delivery';
      case 2:
        return 'Digital Wallet';
      default:
        return 'Credit / Debit Card';
    }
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
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('SECURE PAYMENT',
              style: AppTextStyles.heading(size: 20, letterSpacing: 3)),
          const SizedBox(height: 4),
          Text('Complete your order securely',
              style: AppTextStyles.body(color: AppColors.grey)),
          const SizedBox(height: 12),
          const _PaymentBrandStrip(),
          const SizedBox(height: 16),
          // Payment methods
          Container(
            decoration: AppDecorations.card(borderRadius: 20),
            padding: const EdgeInsets.all(16),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Text('PAYMENT METHOD',
                    style: AppTextStyles.heading(size: 13, letterSpacing: 2)),
                const Spacer(),
                const Icon(Icons.lock_outline, size: 14, color: AppColors.gold),
                const SizedBox(width: 4),
                Text('SSL Secured',
                    style:
                        AppTextStyles.label(color: AppColors.gold, size: 10)),
              ]),
              const SizedBox(height: 8),
              _PayMethod(
                  index: 0,
                  current: _payMethod,
                  title: 'Credit / Debit Card',
                  subtitle: 'Visa, Mastercard',
                  icon: Icons.credit_card,
                  onTap: (i) => setState(() => _payMethod = i)),
              const SizedBox(height: 8),
              _PayMethod(
                  index: 1,
                  current: _payMethod,
                  title: 'Cash on Delivery',
                  subtitle: 'Pay when you receive',
                  icon: Icons.money_outlined,
                  onTap: (i) => setState(() => _payMethod = i)),
              const SizedBox(height: 8),
              _PayMethod(
                  index: 2,
                  current: _payMethod,
                  title: 'Digital Wallet',
                  subtitle: 'Apple Pay, Google Pay, PayPal',
                  icon: Icons.account_balance_wallet_outlined,
                  onTap: (i) => setState(() => _payMethod = i)),
            ]),
          ),
          // Card details
          if (_payMethod == 0) ...[
            const SizedBox(height: 16),
            Container(
              decoration: AppDecorations.card(borderRadius: 20),
              padding: const EdgeInsets.all(16),
              child: Column(children: [
                Text('CARD DETAILS',
                    style: AppTextStyles.heading(size: 13, letterSpacing: 2)),
                const SizedBox(height: 16),
                MaisonInput(
                  label: 'Card Number',
                  hint: '1234 5678 9012 3456',
                  controller: _cardNumberController,
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 12),
                MaisonInput(
                  label: 'Cardholder Name',
                  hint: 'Name on card',
                  controller: _cardholderController,
                ),
                const SizedBox(height: 12),
                Row(children: [
                  Expanded(
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                        MaisonInput(
                          label: 'Expiry Date',
                          hint: 'MM/YY',
                          controller: _expiryController,
                          keyboardType: TextInputType.datetime,
                        ),
                      ])),
                  const SizedBox(width: 12),
                  Expanded(
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                        MaisonInput(
                          label: 'CVV',
                          hint: '123',
                          controller: _cvvController,
                          obscure: true,
                          keyboardType: TextInputType.number,
                        ),
                        /*
                        Row(children: [
                          Text('CVV', style: AppTextStyles.label()),
                          const SizedBox(width: 6),
                          const Icon(Icons.help_outline,
                              size: 14, color: AppColors.grey),
                        ]),
                        const SizedBox(height: 8),
                        Container(
                          height: 45,
                          decoration: AppDecorations.inputField(),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Row(children: [
                              const Icon(Icons.lock_outline,
                                  size: 18, color: AppColors.grey),
                              const SizedBox(width: 8),
                              Text('• • •', style: AppTextStyles.body()),
                            ]),
                          ),
                        ),
                        */
                      ])),
                ]),
              ]),
            ),
          ],
          const SizedBox(height: 24),
          _isProcessing
              ? const Center(
                  child: CircularProgressIndicator(color: AppColors.gold))
              : GoldButton(
                  text: 'CONFIRM PAYMENT',
                  onTap: _handlePayment,
                ),
        ]),
      ),
    );
  }
}

// ─────────────────────────── HELPER WIDGETS ───────────────────────────────
class _PayMethod extends StatelessWidget {
  final int index, current;
  final String title, subtitle;
  final IconData icon;
  final Function(int) onTap;
  const _PayMethod(
      {required this.index,
      required this.current,
      required this.title,
      required this.subtitle,
      required this.icon,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    final selected = index == current;
    return GestureDetector(
      onTap: () => onTap(index),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: selected ? AppColors.gold.withOpacity(0.1) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border:
              Border.all(color: selected ? AppColors.gold : AppColors.border),
        ),
        child: Row(children: [
          _PaymentMethodIcon(index: index, icon: icon),
          const SizedBox(width: 12),
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title,
                  style: AppTextStyles.body(size: 13, weight: FontWeight.w500)),
              Text(subtitle,
                  style: AppTextStyles.body(color: AppColors.grey, size: 10)),
            ]),
          ),
        ]),
      ),
    );
  }
}

class _PaymentBrandStrip extends StatelessWidget {
  const _PaymentBrandStrip();

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: const [
        _PaymentBadge(label: 'VISA', color: Color(0xFF1A1F71)),
        _PaymentBadge(
            label: 'MC', color: Color(0xFFEB001B), accent: Color(0xFFF79E1B)),
        _PaymentBadge(label: 'PayPal', color: Color(0xFF003087)),
        _PaymentBadge(
            label: 'G Pay',
            color: Color(0xFF4285F4),
            accent: Color(0xFF34A853)),
        _PaymentBadge(label: 'Apple Pay', color: Colors.black),
      ],
    );
  }
}

class _PaymentBadge extends StatelessWidget {
  final String label;
  final Color color;
  final Color? accent;

  const _PaymentBadge({
    required this.label,
    required this.color,
    this.accent,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 30,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        if (accent != null) ...[
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          Transform.translate(
            offset: const Offset(-5, 0),
            child: Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(color: accent, shape: BoxShape.circle),
            ),
          ),
        ],
        Text(
          label,
          style: AppTextStyles.body(
            color: color,
            size: 11,
            weight: FontWeight.w700,
          ),
        ),
      ]),
    );
  }
}

class _PaymentMethodIcon extends StatelessWidget {
  final int index;
  final IconData icon;

  const _PaymentMethodIcon({required this.index, required this.icon});

  @override
  Widget build(BuildContext context) {
    final colors = [
      const Color(0xFF1A1F71),
      const Color(0xFF16A34A),
      const Color(0xFF003087),
    ];

    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: colors[index].withOpacity(0.1),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(icon, size: 20, color: colors[index]),
    );
  }
}
