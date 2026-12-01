import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/dio_client.dart';
import '../../../shared/models/misc_models.dart';

final wishlistRepositoryProvider = Provider<WishlistRepository>(
  (ref) => WishlistRepository(ref.watch(dioProvider)),
);

final wishlistProvider = FutureProvider<List<WishlistItemModel>>((ref) async {
  return ref.watch(wishlistRepositoryProvider).getWishlist();
});

class WishlistRepository {
  WishlistRepository(this._dio);

  final Dio _dio;

  Future<List<WishlistItemModel>> getWishlist({String itemType = ''}) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        '/wishlist',
        queryParameters: {if (itemType.isNotEmpty) 'itemType': itemType},
      );
      final list = res.data!['data'] as List<dynamic>;
      return list.map((e) => WishlistItemModel.fromJson(e as Map<String, dynamic>)).toList();
    } catch (e) {
      throw mapDioError(e);
    }
  }

  Future<bool> toggleRental(String rentalProductId) async {
    try {
      final res = await _dio.post<Map<String, dynamic>>(
        '/wishlist/toggle',
        data: {'itemType': 'rental', 'rentalProductId': rentalProductId},
      );
      return res.data!['data']['saved'] == true;
    } catch (e) {
      throw mapDioError(e);
    }
  }

  Future<bool> toggleService(String repairServiceId) async {
    try {
      final res = await _dio.post<Map<String, dynamic>>(
        '/wishlist/toggle',
        data: {'itemType': 'service', 'repairServiceId': repairServiceId},
      );
      return res.data!['data']['saved'] == true;
    } catch (e) {
      throw mapDioError(e);
    }
  }

  Future<void> removeItem(String wishlistId) async {
    try {
      await _dio.delete('/wishlist/$wishlistId');
    } catch (e) {
      throw mapDioError(e);
    }
  }
}
