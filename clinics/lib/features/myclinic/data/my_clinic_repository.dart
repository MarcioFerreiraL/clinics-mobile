import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';

/// Dados da clínica da conta interna (`GET/PUT /clinic/me`).
class MyClinic {
  final String id;
  final String name;
  final String? description;
  final String address;
  final String? neighborhood;
  final String? phoneNumber;
  final String whatsappNumber;

  const MyClinic({
    required this.id,
    required this.name,
    this.description,
    required this.address,
    this.neighborhood,
    this.phoneNumber,
    required this.whatsappNumber,
  });

  factory MyClinic.fromJson(Map<String, dynamic> json) => MyClinic(
    id: json['id'] as String,
    name: json['name'] as String,
    description: json['description'] as String?,
    address: json['address'] as String,
    neighborhood: json['neighborhood'] as String?,
    phoneNumber: json['phone_number'] as String?,
    whatsappNumber: json['whatsapp_number'] as String,
  );
}

class MyClinicRepository {
  final Dio _dio;

  MyClinicRepository(this._dio);

  Future<MyClinic> load() async {
    try {
      final res = await _dio.get('/clinic/me');
      return MyClinic.fromJson(res.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<MyClinic> save({
    required String name,
    required String address,
    required String whatsapp,
    String? description,
    String? neighborhood,
    String? phone,
  }) async {
    String? blank(String? v) => v == null || v.trim().isEmpty ? null : v.trim();
    try {
      final res = await _dio.put(
        '/clinic/me',
        data: {
          'name': name.trim(),
          'address': address.trim(),
          'whatsapp_number': whatsapp,
          'description': blank(description),
          'neighborhood': blank(neighborhood),
          'phone_number': blank(phone),
        },
      );
      return MyClinic.fromJson(res.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }
}

final myClinicRepositoryProvider = Provider(
  (ref) => MyClinicRepository(ref.watch(dioProvider)),
);

final myClinicProvider = FutureProvider.autoDispose<MyClinic>(
  (ref) => ref.watch(myClinicRepositoryProvider).load(),
);
