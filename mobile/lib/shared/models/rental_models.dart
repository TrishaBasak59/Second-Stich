class ReviewModel {
  const ReviewModel({
    required this.id,
    required this.authorName,
    required this.rating,
    required this.comment,
    required this.createdAt,
  });

  final String id;
  final String authorName;
  final int rating;
  final String comment;
  final DateTime createdAt;

  factory ReviewModel.fromJson(Map<String, dynamic> json) {
    final userObj = json['user'];
    final author = userObj is Map ? (userObj['fullName'] ?? 'Customer').toString() : 'Customer';
    return ReviewModel(
      id: (json['_id'] ?? '').toString(),
      authorName: author,
      rating: (json['rating'] as num?)?.toInt() ?? 5,
      comment: (json['comment'] ?? '').toString(),
      createdAt: DateTime.tryParse((json['createdAt'] ?? '').toString()) ?? DateTime.now(),
    );
  }
}

class RentalProductModel {
  const RentalProductModel({
    required this.id,
    required this.title,
    required this.slug,
    required this.brand,
    required this.category,
    required this.occasion,
    required this.condition,
    required this.description,
    required this.careNotes,
    required this.images,
    required this.sizes,
    required this.pricePerPeriod,
    required this.periodDays,
    required this.cleaningFee,
    required this.securityDeposit,
    this.isFeatured = false,
    this.ratingAverage = 4.8,
    this.reviewCount = 0,
    this.reviews = const [],
  });

  final String id;
  final String title;
  final String slug;
  final String brand;
  final String category;
  final String occasion;
  final String condition;
  final String description;
  final String careNotes;
  final List<String> images;
  final List<String> sizes;
  final num pricePerPeriod;
  final int periodDays;
  final num cleaningFee;
  final num securityDeposit;
  final bool isFeatured;
  final double ratingAverage;
  final int reviewCount;
  final List<ReviewModel> reviews;

  String get primaryImage => images.isNotEmpty ? images.first : '';

  factory RentalProductModel.fromJson(Map<String, dynamic> json) {
    return RentalProductModel(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      slug: (json['slug'] ?? '').toString(),
      brand: (json['brand'] ?? 'SecondStitch Studio').toString(),
      category: (json['category'] ?? '').toString(),
      occasion: (json['occasion'] ?? '').toString(),
      condition: (json['condition'] ?? 'VERY GOOD').toString(),
      description: (json['description'] ?? '').toString(),
      careNotes: (json['careNotes'] ?? '').toString(),
      images: (json['images'] as List<dynamic>? ?? []).map((e) => e.toString()).toList(),
      sizes: (json['sizes'] as List<dynamic>? ?? ['M']).map((e) => e.toString()).toList(),
      pricePerPeriod: (json['pricePerPeriod'] as num?) ?? 0,
      periodDays: (json['periodDays'] as num?)?.toInt() ?? 3,
      cleaningFee: (json['cleaningFee'] as num?) ?? 0,
      securityDeposit: (json['securityDeposit'] as num?) ?? 500,
      isFeatured: json['isFeatured'] == true,
      ratingAverage: (json['ratingAverage'] as num?)?.toDouble() ?? 4.8,
      reviewCount: (json['reviewCount'] as num?)?.toInt() ?? 0,
      reviews: (json['reviews'] as List<dynamic>? ?? [])
          .map((e) => ReviewModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class RentalAvailabilityResult {
  const RentalAvailabilityResult({
    required this.available,
    required this.durationDays,
    required this.rentalSubtotal,
    required this.deliveryFee,
    required this.cleaningFee,
    required this.securityDeposit,
    required this.totalAmount,
  });

  final bool available;
  final int durationDays;
  final num rentalSubtotal;
  final num deliveryFee;
  final num cleaningFee;
  final num securityDeposit;
  final num totalAmount;

  factory RentalAvailabilityResult.fromJson(Map<String, dynamic> json) {
    return RentalAvailabilityResult(
      available: json['available'] == true,
      durationDays: (json['durationDays'] as num?)?.toInt() ?? 3,
      rentalSubtotal: (json['rentalSubtotal'] as num?) ?? 0,
      deliveryFee: (json['deliveryFee'] as num?) ?? 80,
      cleaningFee: (json['cleaningFee'] as num?) ?? 0,
      securityDeposit: (json['securityDeposit'] as num?) ?? 0,
      totalAmount: (json['totalAmount'] as num?) ?? 0,
    );
  }
}

class RentalBookingModel {
  const RentalBookingModel({
    required this.id,
    required this.bookingCode,
    required this.productId,
    required this.productTitle,
    required this.productImage,
    required this.size,
    required this.startDate,
    required this.endDate,
    required this.durationDays,
    required this.rentalSubtotal,
    required this.deliveryFee,
    required this.cleaningFee,
    required this.securityDeposit,
    required this.totalAmount,
    required this.deliveryAddressLabel,
    required this.deliveryAddressSummary,
    required this.returnInstructions,
    required this.status,
    required this.createdAt,
  });

  final String id;
  final String bookingCode;
  final String productId;
  final String productTitle;
  final String productImage;
  final String size;
  final DateTime startDate;
  final DateTime endDate;
  final int durationDays;
  final num rentalSubtotal;
  final num deliveryFee;
  final num cleaningFee;
  final num securityDeposit;
  final num totalAmount;
  final String deliveryAddressLabel;
  final String deliveryAddressSummary;
  final String returnInstructions;
  final String status;
  final DateTime createdAt;

  bool get isCompleted => status == 'Completed' || status == 'Returned';
  bool get isCancelled => status == 'Cancelled';
  bool get isActive => !isCompleted && !isCancelled;

  factory RentalBookingModel.fromJson(Map<String, dynamic> json) {
    final prod = json['product'];
    final prodId = prod is Map ? (prod['_id'] ?? '').toString() : (prod ?? '').toString();
    final addr = json['deliveryAddress'] as Map<String, dynamic>? ?? {};
    final street = (addr['street'] ?? '').toString();
    final area = (addr['area'] ?? '').toString();
    final city = (addr['city'] ?? '').toString();

    return RentalBookingModel(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      bookingCode: (json['bookingCode'] ?? '').toString(),
      productId: prodId,
      productTitle: (json['productTitleSnapshot'] ?? '').toString(),
      productImage: (json['productImageSnapshot'] ?? '').toString(),
      size: (json['size'] ?? '').toString(),
      startDate: DateTime.tryParse((json['startDate'] ?? '').toString()) ?? DateTime.now(),
      endDate: DateTime.tryParse((json['endDate'] ?? '').toString()) ?? DateTime.now(),
      durationDays: (json['durationDays'] as num?)?.toInt() ?? 3,
      rentalSubtotal: (json['rentalSubtotal'] as num?) ?? 0,
      deliveryFee: (json['deliveryFee'] as num?) ?? 80,
      cleaningFee: (json['cleaningFee'] as num?) ?? 0,
      securityDeposit: (json['securityDeposit'] as num?) ?? 0,
      totalAmount: (json['totalAmount'] as num?) ?? 0,
      deliveryAddressLabel: (addr['label'] ?? 'Home').toString(),
      deliveryAddressSummary: [street, area, city].where((e) => e.isNotEmpty).join(', '),
      returnInstructions: (json['returnInstructions'] ?? '').toString(),
      status: (json['status'] ?? 'Confirmed').toString(),
      createdAt: DateTime.tryParse((json['createdAt'] ?? '').toString()) ?? DateTime.now(),
    );
  }
}
