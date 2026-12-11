import 'dart:math';

import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class StorageRepository {
  Future<String> uploadImage(XFile image) async {
    final bytes = await image.readAsBytes();

    if (bytes.length > 5 * 1024 * 1024) {
      throw Exception('Максимальний розмір файлу — 5 МБ');
    }

    final extension = image.name.split('.').last.toLowerCase();

    const types = {
      'jpg': 'image/jpeg',
      'jpeg': 'image/jpeg',
      'png': 'image/png',
      'webp': 'image/webp',
    };

    final contentType = types[extension];

    if (contentType == null) {
      throw Exception('Непідтримуваний формат зображення');
    }

    final suffix = Random.secure().nextInt(1 << 32);
    final path =
        'demo/${DateTime.now().microsecondsSinceEpoch}_$suffix.$extension';

    final bucket = Supabase.instance.client.storage.from('project-images');

    await bucket.uploadBinary(
      path,
      bytes,
      fileOptions: FileOptions(contentType: contentType, upsert: false),
    );

    return bucket.getPublicUrl(path);
  }
}
