import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/network/dio_client.dart';
import '../../../shared/models/address_model.dart';
import '../../../shared/models/misc_models.dart';
import '../../../shared/models/user_model.dart';

final profileRepositoryProvider = Provider<ProfileRepository>(
  (ref) => ProfileRepository(ref.watch(dioProvider)),
);

final addressesProvider = FutureProvider<List<AddressModel>>((ref) async {
  return ref.watch(profileRepositoryProvider).getAddresses();
});

final notificationsProvider =
    FutureProvider<({List<NotificationModel> items, int unreadCount})>((ref) async {
  return ref.watch(profileRepositoryProvider).getNotifications();
});

class ProfileRepository {
  ProfileRepository(this._dio);

  final Dio _dio;

  Future<UserModel> updateProfile({
    required String fullName,
    required String phone,
  }) async {
    try {
      final res = await _dio.put<Map<String, dynamic>>(
        '/users/me',
        data: {'fullName': fullName, 'phone': phone},
      );
      return UserModel.fromJson(res.data!['data'] as Map<String, dynamic>);
    } catch (e) {
      throw mapDioError(e);
    }
  }

  Future<String> uploadAvatar(XFile file) async {
    try {
      final bytes = await file.readAsBytes();
      final formData = FormData.fromMap({
        'avatar': MultipartFile.fromBytes(bytes, filename: file.name),
      });
      final res = await _dio.post<Map<String, dynamic>>(
        '/users/me/avatar',
        data: formData,
        options: Options(contentType: 'multipart/form-data'),
      );
      return (res.data!['data']['avatarUrl'] ?? '').toString();
    } catch (e) {
      throw mapDioError(e);
    }
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      await _dio.put(
        '/users/me/password',
        data: {
          'currentPassword': currentPassword,
          'newPassword': newPassword,
        },
      );
    } catch (e) {
      throw mapDioError(e);
    }
  }

  Future<List<AddressModel>> getAddresses() async {
    try {
      final res = await _dio.get<Map<String, dynamic>>('/addresses');
      final list = res.data!['data'] as List<dynamic>;
      return list.map((e) => AddressModel.fromJson(e as Map<String, dynamic>)).toList();
    } catch (e) {
      throw mapDioError(e);
    }
  }

  Future<AddressModel> saveAddress({
    String? id,
    required String label,
    required String recipientName,
    required String phone,
    required String street,
    required String area,
    required String city,
    String? notes,
    bool isDefault = false,
  }) async {
    try {
      final payload = {
        'label': label,
        'recipientName': recipientName,
        'phone': phone,
        'street': street,
        'area': area,
        'city': city,
        if (notes != null && notes.isNotEmpty) 'notes': notes,
        'isDefault': isDefault,
      };
      final res = id == null
          ? await _dio.post<Map<String, dynamic>>('/addresses', data: payload)
          : await _dio.put<Map<String, dynamic>>('/addresses/$id', data: payload);
      return AddressModel.fromJson(res.data!['data'] as Map<String, dynamic>);
    } catch (e) {
      throw mapDioError(e);
    }
  }

  Future<void> setDefaultAddress(String id) async {
    try {
      await _dio.patch('/addresses/$id/default');
    } catch (e) {
      throw mapDioError(e);
    }
  }

  Future<void> deleteAddress(String id) async {
    try {
      await _dio.delete('/addresses/$id');
    } catch (e) {
      throw mapDioError(e);
    }
  }

  Future<({List<NotificationModel> items, int unreadCount})> getNotifications() async {
    try {
      final res = await _dio.get<Map<String, dynamic>>('/notifications');
      final list = res.data!['data'] as List<dynamic>;
      final meta = res.data!['meta'] as Map<String, dynamic>? ?? {};
      return (
        items: list.map((e) => NotificationModel.fromJson(e as Map<String, dynamic>)).toList(),
        unreadCount: (meta['unreadCount'] as num?)?.toInt() ?? 0,
      );
    } catch (e) {
      throw mapDioError(e);
    }
  }

  Future<void> markNotificationRead(String id) async {
    try {
      await _dio.patch('/notifications/$id/read');
    } catch (e) {
      throw mapDioError(e);
    }
  }

  Future<void> markAllNotificationsRead() async {
    try {
      await _dio.patch('/notifications/read-all');
    } catch (e) {
      throw mapDioError(e);
    }
  }

  Future<List<FaqModel>> getFaqs({String query = ''}) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        '/support/faqs',
        queryParameters: {if (query.trim().isNotEmpty) 'q': query.trim()},
      );
      final list = res.data!['data'] as List<dynamic>;
      return list.map((e) => FaqModel.fromJson(e as Map<String, dynamic>)).toList();
    } catch (e) {
      throw mapDioError(e);
    }
  }

  Future<List<SupportRequestModel>> getSupportRequests() async {
    try {
      final res = await _dio.get<Map<String, dynamic>>('/support/requests');
      final list = res.data!['data'] as List<dynamic>;
      return list.map((e) => SupportRequestModel.fromJson(e as Map<String, dynamic>)).toList();
    } catch (e) {
      throw mapDioError(e);
    }
  }

  Future<SupportRequestModel> submitSupportRequest({
    required String subject,
    required String category,
    String? orderRef,
    required String message,
  }) async {
    try {
      final res = await _dio.post<Map<String, dynamic>>(
        '/support/requests',
        data: {
          'subject': subject,
          'category': category,
          if (orderRef != null && orderRef.trim().isNotEmpty) 'orderRef': orderRef.trim(),
          'message': message,
        },
      );
      return SupportRequestModel.fromJson(res.data!['data'] as Map<String, dynamic>);
    } catch (e) {
      throw mapDioError(e);
    }
  }
}
