import 'rental_models.dart';
import 'repair_models.dart';

class WishlistItemModel {
  const WishlistItemModel({
    required this.id,
    required this.itemType,
    this.rentalProduct,
    this.repairService,
  });

  final String id;
  final String itemType;
  final RentalProductModel? rentalProduct;
  final RepairServiceModel? repairService;

  factory WishlistItemModel.fromJson(Map<String, dynamic> json) {
    return WishlistItemModel(
      id: (json['_id'] ?? '').toString(),
      itemType: (json['itemType'] ?? 'rental').toString(),
      rentalProduct: json['rentalProduct'] is Map<String, dynamic>
          ? RentalProductModel.fromJson(json['rentalProduct'] as Map<String, dynamic>)
          : null,
      repairService: json['repairService'] is Map<String, dynamic>
          ? RepairServiceModel.fromJson(json['repairService'] as Map<String, dynamic>)
          : null,
    );
  }
}

class NotificationModel {
  const NotificationModel({
    required this.id,
    required this.title,
    required this.body,
    required this.type,
    this.referenceId,
    required this.isRead,
    required this.createdAt,
  });

  final String id;
  final String title;
  final String body;
  final String type;
  final String? referenceId;
  final bool isRead;
  final DateTime createdAt;

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: (json['_id'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      body: (json['body'] ?? '').toString(),
      type: (json['type'] ?? 'account').toString(),
      referenceId: json['referenceId']?.toString(),
      isRead: json['isRead'] == true,
      createdAt: DateTime.tryParse((json['createdAt'] ?? '').toString()) ?? DateTime.now(),
    );
  }
}

class FaqModel {
  const FaqModel({
    required this.id,
    required this.category,
    required this.question,
    required this.answer,
  });

  final String id;
  final String category;
  final String question;
  final String answer;

  factory FaqModel.fromJson(Map<String, dynamic> json) {
    return FaqModel(
      id: (json['id'] ?? '').toString(),
      category: (json['category'] ?? '').toString(),
      question: (json['question'] ?? '').toString(),
      answer: (json['answer'] ?? '').toString(),
    );
  }
}

class SupportRequestModel {
  const SupportRequestModel({
    required this.id,
    required this.ticketCode,
    required this.subject,
    required this.category,
    this.orderRef,
    required this.message,
    required this.status,
    required this.createdAt,
  });

  final String id;
  final String ticketCode;
  final String subject;
  final String category;
  final String? orderRef;
  final String message;
  final String status;
  final DateTime createdAt;

  factory SupportRequestModel.fromJson(Map<String, dynamic> json) {
    return SupportRequestModel(
      id: (json['_id'] ?? '').toString(),
      ticketCode: (json['ticketCode'] ?? '').toString(),
      subject: (json['subject'] ?? '').toString(),
      category: (json['category'] ?? 'general').toString(),
      orderRef: json['orderRef']?.toString(),
      message: (json['message'] ?? '').toString(),
      status: (json['status'] ?? 'Open').toString(),
      createdAt: DateTime.tryParse((json['createdAt'] ?? '').toString()) ?? DateTime.now(),
    );
  }
}
