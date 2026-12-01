import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/dio_client.dart';
import '../../../shared/models/rental_models.dart';

final rentalRepositoryProvider = Provider<RentalRepository>(
  (ref) => RentalRepository(ref.watch(dioProvider)),
);

class RentalFilter {
  const RentalFilter({
    this.query = '',
    this.category = 'All',
    this.occasion = 'All',
    this.sort = 'featured',
  });

  final String query;
  final String category;
  final String occasion;
  final String sort;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RentalFilter &&
          query == other.query &&
          category == other.category &&
          occasion == other.occasion &&
          sort == other.sort;

  @override
  int get hashCode => Object.hash(query, category, occasion, sort);
}

final rentalProductsProvider =
    FutureProvider.family<List<RentalProductModel>, RentalFilter>((ref, filter) async {
  return ref.watch(rentalRepositoryProvider).getRentals(filter: filter);
});

final rentalBookingsProvider = FutureProvider<List<RentalBookingModel>>((ref) async {
  return ref.watch(rentalRepositoryProvider).getMyBookings();
});

class RentalRepository {
  RentalRepository(this._dio);

  final Dio _dio;

  Future<List<RentalProductModel>> getRentals({
    RentalFilter filter = const RentalFilter(),
    bool featured = false,
  }) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        '/rentals',
        queryParameters: {
          if (filter.query.trim().isNotEmpty) 'q': filter.query.trim(),
          if (filter.category != 'All') 'category': filter.category,
          if (filter.occasion != 'All') 'occasion': filter.occasion,
          if (featured) 'featured': 'true',
          'sort': filter.sort,
          'limit': 30,
        },
      );
      final list = res.data!['data'] as List<dynamic>;
      return list.map((e) => RentalProductModel.fromJson(e as Map<String, dynamic>)).toList();
    } catch (e) {
      throw mapDioError(e);
    }
  }

  Future<RentalProductModel> getRentalById(String id) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>('/rentals/$id');
      return RentalProductModel.fromJson(res.data!['data'] as Map<String, dynamic>);
    } catch (e) {
      throw mapDioError(e);
    }
  }

  Future<RentalAvailabilityResult> checkAvailability({
    required String productId,
    required String size,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    try {
      final res = await _dio.post<Map<String, dynamic>>(
        '/rentals/$productId/availability',
        data: {
          'size': size,
          'startDate': startDate.toIso8601String(),
          'endDate': endDate.toIso8601String(),
        },
      );
      return RentalAvailabilityResult.fromJson(res.data!['data'] as Map<String, dynamic>);
    } catch (e) {
      throw mapDioError(e);
    }
  }

  Future<RentalBookingModel> createBooking({
    required String productId,
    required String size,
    required DateTime startDate,
    required DateTime endDate,
    required String addressId,
  }) async {
    try {
      final res = await _dio.post<Map<String, dynamic>>(
        '/bookings',
        data: {
          'productId': productId,
          'size': size,
          'startDate': startDate.toIso8601String(),
          'endDate': endDate.toIso8601String(),
          'addressId': addressId,
          'paymentMethod': 'cash_on_delivery',
        },
      );
      return RentalBookingModel.fromJson(res.data!['data'] as Map<String, dynamic>);
    } catch (e) {
      throw mapDioError(e);
    }
  }

  Future<List<RentalBookingModel>> getMyBookings() async {
    try {
      final res = await _dio.get<Map<String, dynamic>>('/bookings', queryParameters: {'limit': 40});
      final list = res.data!['data'] as List<dynamic>;
      return list.map((e) => RentalBookingModel.fromJson(e as Map<String, dynamic>)).toList();
    } catch (e) {
      throw mapDioError(e);
    }
  }

  Future<RentalBookingModel> getBookingById(String id) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>('/bookings/$id');
      return RentalBookingModel.fromJson(res.data!['data'] as Map<String, dynamic>);
    } catch (e) {
      throw mapDioError(e);
    }
  }

  Future<RentalBookingModel> cancelBooking(String id) async {
    try {
      final res = await _dio.patch<Map<String, dynamic>>('/bookings/$id/cancel');
      return RentalBookingModel.fromJson(res.data!['data'] as Map<String, dynamic>);
    } catch (e) {
      throw mapDioError(e);
    }
  }
}
