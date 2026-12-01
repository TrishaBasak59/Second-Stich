import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/network/dio_client.dart';
import '../../../shared/models/repair_models.dart';

final repairRepositoryProvider = Provider<RepairRepository>(
  (ref) => RepairRepository(ref.watch(dioProvider)),
);

final repairServicesProvider =
    FutureProvider.family<List<RepairServiceModel>, String>((ref, query) async {
  return ref.watch(repairRepositoryProvider).getServices(query: query);
});

final repairOrdersProvider = FutureProvider<List<RepairOrderModel>>((ref) async {
  return ref.watch(repairRepositoryProvider).getMyRepairs();
});

class RepairRepository {
  RepairRepository(this._dio);

  final Dio _dio;

  Future<List<RepairServiceModel>> getServices({
    String query = '',
    String category = '',
    String garmentType = '',
    bool featured = false,
  }) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        '/services',
        queryParameters: {
          if (query.trim().isNotEmpty) 'q': query.trim(),
          if (category.isNotEmpty && category != 'All') 'category': category,
          if (garmentType.isNotEmpty && garmentType != 'All') 'garmentType': garmentType,
          if (featured) 'featured': 'true',
          'limit': 30,
        },
      );
      final list = res.data!['data'] as List<dynamic>;
      return list.map((e) => RepairServiceModel.fromJson(e as Map<String, dynamic>)).toList();
    } catch (e) {
      throw mapDioError(e);
    }
  }

  Future<RepairServiceModel> getServiceById(String id) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>('/services/$id');
      return RepairServiceModel.fromJson(res.data!['data'] as Map<String, dynamic>);
    } catch (e) {
      throw mapDioError(e);
    }
  }

  Future<List<String>> uploadGarmentPhotos(List<XFile> files) async {
    if (files.isEmpty) return [];
    try {
      final formData = FormData();
      for (final file in files) {
        final bytes = await file.readAsBytes();
        formData.files.add(
          MapEntry(
            'photos',
            MultipartFile.fromBytes(bytes, filename: file.name),
          ),
        );
      }
      final res = await _dio.post<Map<String, dynamic>>(
        '/repairs/upload',
        data: formData,
        options: Options(contentType: 'multipart/form-data'),
      );
      final urls = res.data!['data']['urls'] as List<dynamic>;
      return urls.map((e) => e.toString()).toList();
    } catch (e) {
      throw mapDioError(e);
    }
  }

  Future<RepairOrderModel> createRepairOrder({
    required String serviceId,
    required String garmentCategory,
    required String garmentTitle,
    required String issueDescription,
    required List<String> garmentPhotos,
    required String addressId,
    required DateTime pickupDate,
    required String pickupTimeSlot,
    String paymentMethod = 'cash_on_pickup',
  }) async {
    try {
      final res = await _dio.post<Map<String, dynamic>>(
        '/repairs',
        data: {
          'serviceId': serviceId,
          'garmentCategory': garmentCategory,
          'garmentTitle': garmentTitle,
          'issueDescription': issueDescription,
          'garmentPhotos': garmentPhotos,
          'addressId': addressId,
          'pickupDate': pickupDate.toIso8601String(),
          'pickupTimeSlot': pickupTimeSlot,
          'paymentMethod': paymentMethod,
        },
      );
      return RepairOrderModel.fromJson(res.data!['data'] as Map<String, dynamic>);
    } catch (e) {
      throw mapDioError(e);
    }
  }

  Future<List<RepairOrderModel>> getMyRepairs({String status = ''}) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        '/repairs',
        queryParameters: {
          if (status.isNotEmpty) 'status': status,
          'limit': 40,
        },
      );
      final list = res.data!['data'] as List<dynamic>;
      return list.map((e) => RepairOrderModel.fromJson(e as Map<String, dynamic>)).toList();
    } catch (e) {
      throw mapDioError(e);
    }
  }

  Future<RepairOrderModel> getRepairById(String id) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>('/repairs/$id');
      return RepairOrderModel.fromJson(res.data!['data'] as Map<String, dynamic>);
    } catch (e) {
      throw mapDioError(e);
    }
  }

  Future<RepairOrderModel> cancelRepair(String id) async {
    try {
      final res = await _dio.patch<Map<String, dynamic>>(
        '/repairs/$id/status',
        data: {'status': 'Cancelled', 'note': 'Cancelled by customer.'},
      );
      return RepairOrderModel.fromJson(res.data!['data'] as Map<String, dynamic>);
    } catch (e) {
      throw mapDioError(e);
    }
  }

  Future<void> submitOrderReview({
    required String repairOrderId,
    required int rating,
    required String comment,
  }) async {
    try {
      await _dio.post(
        '/reviews',
        data: {
          'targetType': 'repair_order',
          'targetId': repairOrderId,
          'rating': rating,
          'comment': comment,
        },
      );
    } catch (e) {
      throw mapDioError(e);
    }
  }
}
