import '../../../../network/dio_client.dart';

import '../models/memory_model.dart';

class MemoryService {
  Future<List<MemoryModel>>
      getMemories() async {
    final response =
        await DioClient.dio.get(
      '/api/v1/memories',
    );

    return (response.data as List)
        .map(
          (e) => MemoryModel.fromJson(e),
        )
        .toList();
  }

  Future<void> addMemory(
    String value,
  ) async {
    await DioClient.dio.post(
      '/api/v1/memories',
      data: {
        'memory_type':
            'PREFERENCE',
        'memory_value': value,
        'importance_score': 5,
        'source': 'USER',
      },
    );
  }

  Future<void> deleteMemory(
    String id,
  ) async {
    await DioClient.dio.delete(
      '/api/v1/memories/$id',
    );
  }
}