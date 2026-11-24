import 'package:cloud_firestore/cloud_firestore.dart';

// 1. NESTED MEASUREMENTS MODEL
class MeasurementModel {
  final int chest;
  final int length;
  final int shoulder;
  final int sleeves;
  final int waist;
  final int inseam;
  final int hips;
  final int height;
  final int width;
  final int depth;

  MeasurementModel({
    this.chest = 0,
    this.length = 0,
    this.shoulder = 0,
    this.sleeves = 0,
    this.waist = 0,
    this.inseam = 0,
    this.hips = 0,
    this.height = 0,
    this.width = 0,
    this.depth = 0,
  });

  // Convert Firestore nested Map to Dart Object safely
  factory MeasurementModel.fromMap(Map<String, dynamic> map) {
    return MeasurementModel(
      chest: map['chest'] ?? 0,
      length: map['length'] ?? 0,
      shoulder: map['shoulder'] ?? 0,
      sleeves: map['sleeves'] ?? 0,
      waist: map['waist'] ?? 0,
      inseam: map['inseam'] ?? 0,
      hips: map['hips'] ?? 0,
      height: map['height'] ?? 0,
      width: map['width'] ?? 0,
      depth: map['depth'] ?? 0,
    );
  }

  // Convert Object back to Map for Database Writes
  Map<String, dynamic> toMap() {
    return {
      'chest': chest,
      'length': length,
      'shoulder': shoulder,
      'sleeves': sleeves,
      'waist': waist,
      'inseam': inseam,
      'hips': hips,
      'height': height,
      'width': width,
      'depth': depth,
    };
  }
}

// 2. MASTER PRODUCT MODEL
class ProductModel {
  final String id;
  final String title;
  final String description;
  final int price;
  final String category;
  final List<String> images;
  final bool isSoldOut;
  final bool isComingSoon;
  final DateTime createdAt;
  final MeasurementModel measurements;

  ProductModel({
    required this.id,
    required this.title,
    required this.description,
    required this.price,
    required this.category,
    required this.images,
    required this.isSoldOut,
    required this.isComingSoon,
    required this.createdAt,
    required this.measurements,
  });

  // factory deserialization to parse Firestore documents flawlessly
  factory ProductModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    
    // Safely parse Firestore Timestamp to native Dart DateTime
    final Timestamp timestamp = data['createdAt'] as Timestamp;
    
    return ProductModel(
      id: doc.id,
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      price: data['price'] ?? 0,
      category: data['category'] ?? '',
      images: List<String>.from(data['images'] ?? []),
      isSoldOut: data['isSoldOut'] ?? false,
      isComingSoon: data['isComingSoon'] ?? false,
      createdAt: timestamp.toDate(),
      measurements: MeasurementModel.fromMap(data['measurements'] ?? {}),
    );
  }

  // serialization mapping to push records into Firebase
  Map<String, dynamic> toFirestore() {
    return {
      'title': title,
      'description': description,
      'price': price,
      'category': category,
      'images': images,
      'isSoldOut': isSoldOut,
      'isComingSoon': isComingSoon,
      'createdAt': Timestamp.fromDate(createdAt),
      'measurements': measurements.toMap(),
    };
  }
}
