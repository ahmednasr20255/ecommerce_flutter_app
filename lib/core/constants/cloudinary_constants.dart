/// Cloudinary configuration constants
class CloudinaryConstants {
  // Cloud name - replace with your actual Cloudinary cloud name
  static const String cloudName = 'dpdd1mq8s';

  // Upload preset - replace with your actual unsigned upload preset
  static const String uploadPreset = 'unsigned_preset';

  // API base URL
  static const String baseUrl = 'https://api.cloudinary.com/v1_1';

  // Upload endpoint
  static const String uploadUrl = '$baseUrl/$cloudName/image/upload';

  // Supported image formats
  static const List<String> supportedFormats = [
    'jpg',
    'jpeg',
    'png',
    'gif',
    'bmp',
    'tiff',
    'webp'
  ];

  // Maximum file size (10MB)
  static const int maxFileSizeBytes = 10 * 1024 * 1024;

  // Image quality (0-100)
  static const int defaultQuality = 85;

  // Default folder for profile images
  static const String profileImageFolder = 'profile_images';
}
