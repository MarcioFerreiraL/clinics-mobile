import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';

class CatalogExam {
  final String id;
  final String name;
  final String category;

  const CatalogExam({required this.id, required this.name, required this.category});

  factory CatalogExam.fromJson(Map<String, dynamic> json) => CatalogExam(
    id: json['id'] as String,
    name: json['name'] as String,
    category: json['category'] as String,
  );
}

/// Oferta da clínica, inclusive inativa (`GET /clinic/me/exams`).
class ManagedExam {
  final String id;
  final CatalogExam examType;
  final double price;
  final String? description;
  final String? preparation;
  final String? paymentMethods;
  final bool available;

  const ManagedExam({
    required this.id,
    required this.examType,
    required this.price,
    this.description,
    this.preparation,
    this.paymentMethods,
    required this.available,
  });

  factory ManagedExam.fromJson(Map<String, dynamic> json) => ManagedExam(
    id: json['id'] as String,
    examType: CatalogExam.fromJson(json['exam_type'] as Map<String, dynamic>),
    price: (json['price'] as num).toDouble(),
    description: json['description'] as String?,
    preparation: json['preparation'] as String?,
    paymentMethods: json['payment_methods'] as String?,
    available: json['available'] as bool? ?? true,
  );
}

class MyExamsRepository {
  final Dio _dio;

  MyExamsRepository(this._dio);

  Future<List<ManagedExam>> list() async {
    try {
      final res = await _dio.get('/clinic/me/exams');
      return ((res.data as Map<String, dynamic>)['exams'] as List)
          .map((e) => ManagedExam.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  Future<List<CatalogExam>> catalog() async {
    try {
      final res = await _dio.get('/clinic/me/exam-catalog');
      return (res.data as List)
          .map((e) => CatalogExam.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  /// Cria (sem [id]) ou atualiza (com [id]) a oferta.
  Future<void> save({
    String? id,
    required String examTypeId,
    required double price,
    String? description,
    String? preparation,
    String? paymentMethods,
    required bool available,
  }) async {
    String? blank(String? v) => v == null || v.trim().isEmpty ? null : v.trim();
    final body = {
      'exam_type_id': examTypeId,
      'price': price,
      'description': blank(description),
      'preparation': blank(preparation),
      'payment_methods': blank(paymentMethods),
      'available': available,
    };
    try {
      if (id == null) {
        await _dio.post('/clinic/me/exams', data: body);
      } else {
        await _dio.put('/clinic/me/exams/$id', data: body);
      }
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }
}

final myExamsRepositoryProvider = Provider(
  (ref) => MyExamsRepository(ref.watch(dioProvider)),
);

final myExamsProvider = FutureProvider.autoDispose<List<ManagedExam>>(
  (ref) => ref.watch(myExamsRepositoryProvider).list(),
);

final examCatalogProvider = FutureProvider.autoDispose<List<CatalogExam>>(
  (ref) => ref.watch(myExamsRepositoryProvider).catalog(),
);
