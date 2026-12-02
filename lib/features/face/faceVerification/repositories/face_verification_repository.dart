import 'package:get/get.dart';
import 'package:http_parser/http_parser.dart';
import 'package:transportation/core/services/api/api_service.dart';
import 'package:transportation/core/services/api/endpoints.dart';
import 'package:transportation/features/face/shared/models/entity_item_model.dart';

class FaceVerificationRepository {
  final ApiService _apiService;

  FaceVerificationRepository({ApiService? apiService})
      : _apiService = apiService ?? Get.find<ApiService>();

  Future<Map<String, dynamic>?> verifyFace({
    required EntityItemModel entity,
    required String imagePath,
  }) async {
    final fields = {
      'entityId': entity.id,
      'entityType': entity.entityType,
      'code': entity.code,
    };

    final files = [
      MultipartFilePath(
        field: 'file',
        path: imagePath,
        filename: 'face_verify.jpg',
        contentType: MediaType('image', 'jpeg'),
      ),
    ];

    final response = await _apiService.postMultipartFromPaths(
      Endpoints.faceVerify(),
      fields: fields,
      headers: {},
      files: files,
    );

    return response;
  }
}
