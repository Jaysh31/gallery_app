import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../core/constants.dart';

class UploadResult {
  final String url;
  final String publicId;
  UploadResult(this.url, this.publicId);
}

/// Only responsibility: send the file to Cloudinary, return its URL.
class CloudinaryService {
  Future<UploadResult> upload(File file) async {
    final uri = Uri.parse(
        'https://api.cloudinary.com/v1_1/$cloudinaryCloudName/image/upload');

    final request = http.MultipartRequest('POST', uri)
      ..fields['upload_preset'] = cloudinaryUploadPreset
      ..files.add(await http.MultipartFile.fromPath('file', file.path));

    final response = await http.Response.fromStream(await request.send());
    if (response.statusCode != 200) {
      throw Exception('Cloudinary upload failed: ${response.body}');
    }
    final json = jsonDecode(response.body);
    return UploadResult(json['secure_url'], json['public_id']);
  }
}
