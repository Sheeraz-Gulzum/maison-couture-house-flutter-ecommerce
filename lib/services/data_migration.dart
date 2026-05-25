import 'package:cloud_firestore/cloud_firestore.dart';

class DummyData {
  static final List<Map<String, dynamic>> products = [
    {
      'id': 'cashmere_coat',
      'name': 'Cashmere Coat',
      'price': 'LKR 55,999',
      'original': 'LKR 69,999',
      'discount': '-20%',
      'image': 'assets/images/pl7.jpeg',
      'rating': 4.9,
      'reviews': 234,
      'category': 'Women',
    },
    {
      'id': 'pearl_necklace',
      'name': 'Pearl Necklace',
      'price': 'LKR 15,800',
      'original': null,
      'discount': null,
      'image': 'assets/images/pl8.webp',
      'rating': 3.8,
      'reviews': 278,
      'category': 'Jewelry',
    },
    {
      'id': 'diamond_necklace',
      'name': 'Diamond Necklace',
      'price': 'LKR 55,379',
      'original': 'LKR 70,999',
      'discount': '-17%',
      'image': 'assets/images/pl4.jpeg',
      'rating': 5.0,
      'reviews': 67,
      'category': 'Jewelry',
    },
    {
      'id': 'designer_loafers',
      'name': 'Designer Loafers',
      'price': 'LKR 18,999',
      'original': null,
      'discount': null,
      'image': 'assets/images/pl3.jpeg',
      'rating': 4.7,
      'reviews': 156,
      'category': 'Shoes',
    },
    {
      'id': 'leather_ankle_boots',
      'name': 'Leather Ankle Boots',
      'price': 'LKR 18,199',
      'original': 'LKR 22,999',
      'discount': '-21%',
      'image': 'assets/images/pl5.jpeg',
      'rating': 4.8,
      'reviews': 56,
      'category': 'Shoes',
    },
    {
      'id': 'kids_designer_dress',
      'name': 'Kids Designer Dress',
      'price': 'LKR 11,890',
      'original': null,
      'discount': null,
      'image': 'assets/images/home15.jpeg',
      'rating': 4.8,
      'reviews': 98,
      'category': 'Kids',
    },
    {
      'id': 'designer_tote_bag',
      'name': 'Designer Tote Bag',
      'price': 'LKR 24,999',
      'original': null,
      'discount': null,
      'image': 'assets/images/pl2.jpeg',
      'rating': 3.2,
      'reviews': 167,
      'category': 'Bags',
    },
    {
      'id': 'silk_blouse',
      'name': 'Silk Blouse',
      'price': 'LKR 14,999',
      'original': 'LKR 19,999',
      'discount': '-25%',
      'image': 'assets/images/pl6.jpeg',
      'rating': 4.8,
      'reviews': 189,
      'category': 'Women',
    },
  ];
}

class DataMigration {
  /// One-time data migration function to upload all products 
  /// from DummyData.products to Firestore 'products' collection.
  static Future<void> uploadProductsToFirestore() async {
    print('Starting product migration to Firestore...');
    final firestore = FirebaseFirestore.instance;
    final collection = firestore.collection('products');

    for (var product in DummyData.products) {
      final docId = product['id'] as String;
      try {
        await collection.doc(docId).set(product);
        print('Uploaded: ${product['name']}');
      } catch (e) {
        print('Error uploading ${product['name']}: $e');
      }
    }
    print('Upload complete');
  }
}
