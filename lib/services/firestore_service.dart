import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // ─────────────────────────── USER DATA ──────────────────────────────────

  /// Saves or updates user profile data in Firestore.
  Future<void> saveUserData(
      String userId, Map<String, dynamic> userData) async {
    await _db.collection('users').doc(userId).set({
      ...userData,
      'lastUpdated': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  /// Streams user data for the Profile Screen.
  Stream<DocumentSnapshot> getUserDataStream(String userId) {
    return _db.collection('users').doc(userId).snapshots();
  }

  /// Streams user data for the Settings Screen.
  Stream<DocumentSnapshot> getUserSettingsStream(String userId) {
    return getUserDataStream(userId);
  }

  // ─────────────────────────── PRODUCTS ───────────────────────────────────

  /// Streams all products for the Home Screen.
  Stream<QuerySnapshot> getProductsStream() {
    return _db.collection('products').snapshots();
  }

  /// Streams products by category.
  Stream<QuerySnapshot> getProductsByCategoryStream(String category) {
    return _db
        .collection('products')
        .where('category', isEqualTo: category)
        .snapshots();
  }

  // ─────────────────────────── CART ───────────────────────────────────────

  /// Streams the user's cart items in real-time.
  Stream<QuerySnapshot> getCartStream(String userId) {
    return _db.collection('users').doc(userId).collection('cart').snapshots();
  }

  /// Adds a product to the user's cart or increments quantity if it exists.
  Future<void> addToCart(String userId, Map<String, dynamic> product) async {
    final cartRef = _db.collection('users').doc(userId).collection('cart');
    final docId = product['id'] ??
        product['name'].toString().replaceAll(' ', '_').toLowerCase();

    final doc = await cartRef.doc(docId).get();
    if (doc.exists) {
      await cartRef.doc(docId).update({
        'qty': FieldValue.increment(1),
      });
    } else {
      await cartRef.doc(docId).set({
        ...product,
        'qty': 1,
        'addedAt': FieldValue.serverTimestamp(),
      });
    }
  }

  /// Removes an item from the cart.
  Future<void> removeFromCart(String userId, String itemId) async {
    await _db
        .collection('users')
        .doc(userId)
        .collection('cart')
        .doc(itemId)
        .delete();
  }

  /// Updates item quantity in cart.
  Future<void> updateCartQty(String userId, String itemId, int delta) async {
    final docRef =
        _db.collection('users').doc(userId).collection('cart').doc(itemId);
    final doc = await docRef.get();

    if (doc.exists) {
      final newQty = (doc.data()?['qty'] ?? 1) + delta;
      if (newQty <= 0) {
        await docRef.delete();
      } else {
        await docRef.update({'qty': newQty});
      }
    }
  }

  // ─────────────────────────── WISHLIST ─────────────────────────────────────

  /// Streams the user's wishlist items in real-time.
  Stream<QuerySnapshot> getWishlistStream(String userId) {
    return _db
        .collection('users')
        .doc(userId)
        .collection('wishlist')
        .snapshots();
  }

  /// Adds a product to the user's wishlist.
  Future<void> addToWishlist(
      String userId, Map<String, dynamic> product) async {
    final wishlistRef =
        _db.collection('users').doc(userId).collection('wishlist');
    final docId = product['id'] ??
        product['name'].toString().replaceAll(' ', '_').toLowerCase();

    await wishlistRef.doc(docId).set({
      ...product,
      'addedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  /// Removes an item from the wishlist.
  Future<void> removeFromWishlist(String userId, String itemId) async {
    await _db
        .collection('users')
        .doc(userId)
        .collection('wishlist')
        .doc(itemId)
        .delete();
  }

  // ─────────────────────────── NOTIFICATIONS ────────────────────────────────

  /// Streams the user's notifications.
  Stream<QuerySnapshot> getNotificationsStream(String userId) {
    return _db
        .collection('users')
        .doc(userId)
        .collection('notifications')
        .orderBy('timestamp', descending: true)
        .snapshots();
  }

  // ─────────────────────────── ORDERS ─────────────────────────────────────

  /// Streams all orders for the current user.
  Stream<QuerySnapshot> getOrdersStream(String userId) {
    return _db
        .collection('orders')
        .where('userId', isEqualTo: userId)
        .snapshots();
  }

  /// Places a new order and clears the cart.
  Future<String> placeOrder(
    String userId,
    List<Map<String, dynamic>> items,
    double total, {
    Map<String, dynamic>? shippingAddress,
    String? paymentMethod,
  }) async {
    final orderRef = _db.collection('orders').doc();

    await _db.runTransaction((transaction) async {
      // 1. Create Order
      transaction.set(orderRef, {
        'id': orderRef.id,
        'userId': userId,
        'items': items,
        'total': total,
        'shippingAddress': shippingAddress ?? {},
        'paymentMethod': paymentMethod ?? 'Cash on Delivery',
        'status': 'Processing',
        'createdAt': FieldValue.serverTimestamp(),
      });

      // 2. Clear Cart
      final cartSnap =
          await _db.collection('users').doc(userId).collection('cart').get();
      for (var doc in cartSnap.docs) {
        transaction.delete(doc.reference);
      }
    });

    return orderRef.id;
  }

  Future<void> cancelOrder(String orderId) async {
    await _db.collection('orders').doc(orderId).update({
      'status': 'Cancelled',
      'cancelledAt': FieldValue.serverTimestamp(),
    });
  }
}
