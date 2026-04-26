import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/constants/cloudinary_constants.dart';

/// Cloudinary upload response model
class CloudinaryUploadResponse {
  final String secureUrl;
  final String publicId;
  final String format;
  final int bytes;
  final int? width;
  final int? height;

  CloudinaryUploadResponse({
    required this.secureUrl,
    required this.publicId,
    required this.format,
    required this.bytes,
    this.width,
    this.height,
  });

  factory CloudinaryUploadResponse.fromJson(Map<String, dynamic> json) {
    return CloudinaryUploadResponse(
      secureUrl: json['secure_url'] as String,
      publicId: json['public_id'] as String,
      format: json['format'] as String,
      bytes: json['bytes'] as int,
      width: json['width'] as int?,
      height: json['height'] as int?,
    );
  }
}

/// Cloudinary service for image upload operations
class CloudinaryService {
  static final Dio _dio = Dio();

  /// Upload image to Cloudinary using unsigned upload preset
  static Future<CloudinaryUploadResponse> uploadImage({
    required XFile imageFile,
    String folder = CloudinaryConstants.profileImageFolder,
    int quality = CloudinaryConstants.defaultQuality,
  }) async {
    try {
      // Production-safe validation - only check for null or empty values
      if (CloudinaryConstants.cloudName.isEmpty || 
          CloudinaryConstants.uploadPreset.isEmpty) {
        throw Exception(
          'Cloudinary configuration missing. Please ensure cloudName and uploadPreset '
          'are properly configured in lib/core/constants/cloudinary_constants.dart'
        );
      }

      debugPrint('📤 Uploading image to Cloudinary...');
      debugPrint('📁 File path: ${imageFile.path}');
      debugPrint('📁 File name: ${imageFile.name}');
      debugPrint('📁 File size: ${await imageFile.length()} bytes');

      // Validate file size
      final fileSize = await imageFile.length();
      if (fileSize > CloudinaryConstants.maxFileSizeBytes) {
        throw Exception('File size exceeds maximum allowed size of ${CloudinaryConstants.maxFileSizeBytes / (1024 * 1024)}MB');
      }

      // Validate file format
      final fileExtension = imageFile.name.split('.').last.toLowerCase();
      if (!CloudinaryConstants.supportedFormats.contains(fileExtension)) {
        throw Exception('Unsupported file format: $fileExtension');
      }

      // Create multipart request
      final formData = FormData.fromMap({
        'file': await MultipartFile.fromFile(
          imageFile.path,
          filename: imageFile.name,
        ),
        'upload_preset': CloudinaryConstants.uploadPreset,
        'folder': folder,
        'quality': quality.toString(),
        'resource_type': 'image',
      });

      // Make API request
      final response = await _dio.post<Map<String, dynamic>>(
        CloudinaryConstants.uploadUrl,
        data: formData,
        options: Options(
          headers: {
            'Content-Type': 'multipart/form-data',
          },
        ),
      );

      if (response.statusCode == 200 && response.data != null) {
        final uploadResponse = CloudinaryUploadResponse.fromJson(response.data!);
        debugPrint('✅ Image uploaded successfully to Cloudinary');
        debugPrint('🔗 Secure URL: ${uploadResponse.secureUrl}');
        debugPrint('🆔 Public ID: ${uploadResponse.publicId}');
        return uploadResponse;
      } else {
        throw Exception('Failed to upload image: ${response.statusCode}');
      }
    } on DioException catch (e) {
      debugPrint('❌ Dio error uploading image to Cloudinary: $e');
      debugPrint('❌ Response: ${e.response?.data}');
      throw Exception('Network error: ${e.message}');
    } catch (e) {
      debugPrint('❌ Error uploading image to Cloudinary: $e');
      rethrow;
    }
  }

  /// Delete image from Cloudinary
  static Future<bool> deleteImage(String publicId) async {
    try {
      debugPrint('🗑️ Deleting image from Cloudinary: $publicId');

      final formData = FormData.fromMap({
        'public_id': publicId,
        'invalidate': 'true',
      });

      final response = await _dio.post<Map<String, dynamic>>(
        '${CloudinaryConstants.baseUrl}/${CloudinaryConstants.cloudName}/image/destroy',
        data: formData,
      );

      if (response.statusCode == 200 && response.data != null) {
        final result = response.data!['result'] as String?;
        final success = result == 'ok';
        
        if (success) {
          debugPrint('✅ Image deleted successfully from Cloudinary');
        } else {
          debugPrint('❌ Failed to delete image from Cloudinary: $result');
        }
        
        return success;
      } else {
        throw Exception('Failed to delete image: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('❌ Error deleting image from Cloudinary: $e');
      return false;
    }
  }

  /// Get image info from Cloudinary
  static Future<CloudinaryUploadResponse?> getImageInfo(String publicId) async {
    try {
      debugPrint('🔍 Getting image info from Cloudinary: $publicId');

      final response = await _dio.get<Map<String, dynamic>>(
        '${CloudinaryConstants.baseUrl}/${CloudinaryConstants.cloudName}/image/upload/$publicId',
      );

      if (response.statusCode == 200 && response.data != null) {
        final imageInfo = CloudinaryUploadResponse.fromJson(response.data!);
        debugPrint('✅ Image info retrieved successfully');
        return imageInfo;
      } else {
        debugPrint('❌ Failed to get image info: ${response.statusCode}');
        return null;
      }
    } catch (e) {
      debugPrint('❌ Error getting image info from Cloudinary: $e');
      return null;
    }
  }
}
