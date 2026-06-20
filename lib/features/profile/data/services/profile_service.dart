import '../../../../network/dio_client.dart';
import '../models/profile_model.dart';

class ProfileService {
  Future<ProfileModel> getProfile() async {
    final response = await DioClient.dio.get(
      '/api/v1/auth/me',
    );

    return ProfileModel.fromJson(
      response.data,
    );
  }
}