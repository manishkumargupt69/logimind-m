import 'package:get/get.dart';
import 'package:http_parser/http_parser.dart';
import 'package:transportation/core/services/api/api_service.dart';
import 'package:transportation/core/services/api/endpoints.dart';
import 'package:transportation/features/face/shared/models/entity_item_model.dart';

class FaceRegistrationRepository {
  final ApiService _apiService;

  FaceRegistrationRepository({ApiService? apiService})
      : _apiService = apiService ?? Get.find<ApiService>();

  Future<Map<String, dynamic>?> registerFace({
    required EntityItemModel entity,
    required String frontPath,
    required String leftPath,
    required String rightPath,
    required bool isReRegister,
  }) async {
    final uri = isReRegister ? Endpoints.faceReRegister() : Endpoints.faceRegister();

    final fields = {
      'entityId': entity.id,
      'entityType': entity.entityType,
      'name': entity.name,
      'code': entity.code,
      'isExternal': entity.isExternal ? 'true' : 'false',
    };

    final files = [
      MultipartFilePath(
        field: 'left',
        path: leftPath,
        filename: 'face_left.jpg',
        contentType: MediaType('image', 'jpeg'),
      ),
      MultipartFilePath(
        field: 'right',
        path: rightPath,
        filename: 'face_right.jpg',
        contentType: MediaType('image', 'jpeg'),
      ),
      MultipartFilePath(
        field: 'front',
        path: frontPath,
        filename: 'face_front.jpg',
        contentType: MediaType('image', 'jpeg'),
      ),
    ];

    final response = await _apiService.postMultipartFromPaths(
      uri,
      fields: fields,
      headers: {},
      files: files,
    );

    return response;
  }
}
