import 'dart:io';
import 'package:dio/dio.dart';
import '../core/network/dio_client.dart';
import '../core/errors/exceptions.dart';

class StorageService {
  final Dio _dio = DioClient.instance;

  /// Upload image via backend presigned URL flow.
  /// Backend generates an AWS S3 presigned URL and returns the final URL.
  Future<String> uploadImage(File file, String folder) async {
    try {
      // Step 1: Get presigned URL from backend
      final presignedRes = await _dio.post('/upload/presigned-url', data: {
        'folder': folder,
        'filename': file.path.split('/').last,
        'content_type': 'image/jpeg',
      });
      final presignedUrl = presignedRes.data['presigned_url'] as String;
      final finalUrl = presignedRes.data['final_url'] as String;

      // Step 2: Upload directly to S3
      await Dio().put(
        presignedUrl,
        data: file.openRead(),
        options: Options(
          headers: {
            'Content-Type': 'image/jpeg',
            'Content-Length': file.lengthSync(),
          },
        ),
      );

      return finalUrl;
    } on DioException catch (e) {
      throw handleDioException(e);
    }
  }
}
