import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:image_picker/image_picker.dart';
import 'package:storage_client/storage_client.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/supabase/supabase_client.dart';

class ListingMediaRepository {
  const ListingMediaRepository();

  static const maxPhotos = 5;
  static const targetKb = 180;

  Future<List<String>> uploadFromXFiles(List<XFile> files) async {
    final uid = supabase.auth.currentUser!.id;
    final urls = <String>[];
    final batch = files.take(maxPhotos).toList();
    for (var i = 0; i < batch.length; i++) {
      final bytes = await _compressFile(batch[i]);
      final path = '$uid/${DateTime.now().millisecondsSinceEpoch}_$i.jpg';
      await supabase.storage.from('listing-images').uploadBinary(
            path,
            bytes,
            fileOptions: const FileOptions(contentType: 'image/jpeg', upsert: true),
          );
      urls.add(supabase.storage.from('listing-images').getPublicUrl(path));
    }
    return urls;
  }

  Future<List<String>> uploadPhotos(List<File> files) async {
    return uploadFromXFiles(files.map((f) => XFile(f.path)).toList());
  }

  Future<Uint8List> _compressFile(XFile file) async {
    if (!kIsWeb) {
      final out = await FlutterImageCompress.compressWithFile(
        file.path,
        minWidth: 960,
        minHeight: 960,
        quality: 68,
      );
      if (out != null && out.length <= targetKb * 1024) return out;
      final out2 = await FlutterImageCompress.compressWithFile(
        file.path,
        minWidth: 800,
        minHeight: 800,
        quality: 52,
      );
      if (out2 != null && out2.length <= targetKb * 1024) return out2;
      if (out2 != null) return out2;
    }

    final raw = await file.readAsBytes();
    var quality = 65;
    Uint8List? compressed;
    while (quality >= 40) {
      compressed = await FlutterImageCompress.compressWithList(
        raw,
        minWidth: 960,
        minHeight: 960,
        quality: quality,
      );
      if (compressed.length <= targetKb * 1024) return compressed;
      quality -= 8;
    }
    return compressed ?? raw;
  }
}
