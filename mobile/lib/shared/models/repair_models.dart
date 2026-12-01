class RepairServiceModel {
  const RepairServiceModel({
    required this.id,
    required this.title,
    required this.slug,
    required this.category,
    required this.garmentTypes,
    required this.description,
    required this.whatsIncluded,
    required this.basePrice,
    required this.estimatedDays,
    required this.imageUrl,
    this.isFeatured = false,
  });

  final String id;
  final String title;
  final String slug;
  final String category;
  final List<String> garmentTypes;
  final String description;
  final List<String> whatsIncluded;
  final num basePrice;
  final int estimatedDays;
  final String imageUrl;
  final bool isFeatured;

  factory RepairServiceModel.fromJson(Map<String, dynamic> json) {
    return RepairServiceModel(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      slug: (json['slug'] ?? '').toString(),
      category: (json['category'] ?? '').toString(),
      garmentTypes: (json['garmentTypes'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
      description: (json['description'] ?? '').toString(),
      whatsIncluded: (json['whatsIncluded'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
      basePrice: (json['basePrice'] as num?) ?? 0,
      estimatedDays: (json['estimatedDays'] as num?)?.toInt() ?? 3,
      imageUrl: (json['imageUrl'] ?? '').toString(),
      isFeatured: json['isFeatured'] == true,
    );
  }
}

class RepairTimelineEntry {
  const RepairTimelineEntry({
    required this.status,
    required this.title,
    required this.note,
    required this.timestamp,
  });

  final String status;
  final String title;
  final String note;
  final DateTime timestamp;

  factory RepairTimelineEntry.fromJson(Map<String, dynamic> json) {
    return RepairTimelineEntry(
      status: (json['status'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      note: (json['note'] ?? '').toString(),
      timestamp: DateTime.tryParse((json['timestamp'] ?? '').toString()) ?? DateTime.now(),
    );
  }
}

class RepairOrderModel {
  const RepairOrderModel({
    required this.id,
    required this.orderCode,
    required this.serviceId,
    required this.serviceTitle,
    required this.garmentCategory,
    required this.garmentTitle,
    required this.issueDescription,
    required this.garmentPhotos,
    required this.pickupAddressLabel,
    required this.pickupAddressSummary,
    required this.pickupDate,
    required this.pickupTimeSlot,
    required this.estimatedPrice,
    required this.pickupFee,
    required this.totalPrice,
    required this.status,
    required this.timeline,
    required this.paymentMethod,
    this.reviewSubmitted = false,
    this.serviceImageUrl = '',
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String orderCode;
  final String serviceId;
  final String serviceTitle;
  final String garmentCategory;
  final String garmentTitle;
  final String issueDescription;
  final List<String> garmentPhotos;
  final String pickupAddressLabel;
  final String pickupAddressSummary;
  final DateTime pickupDate;
  final String pickupTimeSlot;
  final num estimatedPrice;
  final num pickupFee;
  final num totalPrice;
  final String status;
  final List<RepairTimelineEntry> timeline;
  final String paymentMethod;
  final bool reviewSubmitted;
  final String serviceImageUrl;
  final DateTime createdAt;
  final DateTime updatedAt;

  bool get isCompleted => status == 'Completed';
  bool get isCancelled => status == 'Cancelled';
  bool get isActive => !isCompleted && !isCancelled;

  factory RepairOrderModel.fromJson(Map<String, dynamic> json) {
    final serviceField = json['service'];
    final String parsedServiceId = serviceField is Map
        ? (serviceField['_id'] ?? '').toString()
        : (serviceField ?? '').toString();
    final String parsedServiceImage = serviceField is Map
        ? (serviceField['imageUrl'] ?? '').toString()
        : '';

    final addr = json['pickupAddress'] as Map<String, dynamic>? ?? {};
    final street = (addr['street'] ?? '').toString();
    final area = (addr['area'] ?? '').toString();
    final city = (addr['city'] ?? '').toString();
    final photos = (json['garmentPhotos'] as List<dynamic>? ?? [])
        .map((e) => e.toString())
        .toList();

    return RepairOrderModel(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      orderCode: (json['orderCode'] ?? '').toString(),
      serviceId: parsedServiceId,
      serviceTitle: (json['serviceTitleSnapshot'] ?? '').toString(),
      garmentCategory: (json['garmentCategory'] ?? '').toString(),
      garmentTitle: (json['garmentTitle'] ?? '').toString(),
      issueDescription: (json['issueDescription'] ?? '').toString(),
      garmentPhotos: photos,
      pickupAddressLabel: (addr['label'] ?? 'Home').toString(),
      pickupAddressSummary: [street, area, city].where((e) => e.isNotEmpty).join(', '),
      pickupDate: DateTime.tryParse((json['pickupDate'] ?? '').toString()) ?? DateTime.now(),
      pickupTimeSlot: (json['pickupTimeSlot'] ?? '').toString(),
      estimatedPrice: (json['estimatedPrice'] as num?) ?? 0,
      pickupFee: (json['pickupFee'] as num?) ?? 80,
      totalPrice: (json['totalPrice'] as num?) ?? 0,
      status: (json['status'] ?? 'Pending').toString(),
      timeline: (json['timeline'] as List<dynamic>? ?? [])
          .map((e) => RepairTimelineEntry.fromJson(e as Map<String, dynamic>))
          .toList(),
      paymentMethod: (json['paymentMethod'] ?? 'cash_on_pickup').toString(),
      reviewSubmitted: json['reviewSubmitted'] == true,
      serviceImageUrl: photos.isNotEmpty ? photos.first : parsedServiceImage,
      createdAt: DateTime.tryParse((json['createdAt'] ?? '').toString()) ?? DateTime.now(),
      updatedAt: DateTime.tryParse((json['updatedAt'] ?? json['createdAt'] ?? '').toString()) ??
          DateTime.now(),
    );
  }
}
