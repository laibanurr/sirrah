import 'package:cloud_firestore/cloud_firestore.dart';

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

  factory MeasurementModel.fromMap(Map<String, dynamic> map) {
    int toInt(dynamic val) => (val is num) ? val.toInt() : 0;
    return MeasurementModel(
      chest: toInt(map['chest']),
      length: toInt(map['length']),
      shoulder: toInt(map['shoulder']),
      sleeves: toInt(map['sleeves']),
      waist: toInt(map['waist']),
      inseam: toInt(map['inseam']),
      hips: toInt(map['hips']),
      height: toInt(map['height']),
      width: toInt(map['width']),
      depth: toInt(map['depth']),
    );
  }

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

class ProductModel {
  final String id;
  final String title;
  final String description;
  final String category;
  final int price;
  final int originalPrice;
  final String condition;
  final List<String> images;
  final bool isSoldOut;
  final bool isComingSoon;
  final DateTime createdAt;
  final MeasurementModel measurements;

  ProductModel({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.price,
    required this.originalPrice,
    required this.condition,
    required this.images,
    required this.isSoldOut,
    required this.isComingSoon,
    required this.createdAt,
    required this.measurements,
  });

  factory ProductModel.fromFirestore(
    Map<String, dynamic> data,
    String documentId,
  ) {
    return ProductModel(
      id: documentId,
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      category: data['category'] ?? '',
      price: (data['price'] is num) ? (data['price'] as num).toInt() : 0,
      originalPrice: (data['originalPrice'] is num)
          ? (data['originalPrice'] as num).toInt()
          : 0,
      condition: data['condition'] ?? '10/10',
      images: List<String>.from(data['images'] ?? []),
      isSoldOut: data['isSoldOut'] ?? false,
      isComingSoon: data['isComingSoon'] ?? false,
      createdAt: (data['createdAt'] is Timestamp)
          ? (data['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
      measurements: MeasurementModel.fromMap(
        Map<String, dynamic>.from(data['measurements'] ?? {}),
      ),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'title': title,
      'description': description,
      'price': price,
      'originalPrice': originalPrice,
      'category': category,
      'condition': condition,
      'images': images,
      'isSoldOut': isSoldOut,
      'isComingSoon': isComingSoon,
      'createdAt': Timestamp.fromDate(createdAt),
      'measurements': measurements.toMap(),
    };
  }
}
