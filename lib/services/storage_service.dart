// ignore_for_file: prefer_initializing_formals

import 'dart:typed_data';

import 'package:firebase_storage/firebase_storage.dart';

class StorageService {
  StorageService({FirebaseStorage? storage}) : _storage = storage;

  final FirebaseStorage? _storage;

  Future<String> uploadSubmissionMetadata({
    required String studentId,
    required String assignmentId,
    required String fileName,
    required String note,
  }) async {
    final Reference reference = (_storage ?? FirebaseStorage.instance).ref(
      'submissions/$studentId/$assignmentId/$fileName.txt',
    );
    final UploadTask task = reference.putString(
      note,
      format: PutStringFormat.raw,
      metadata: SettableMetadata(contentType: 'text/plain'),
    );
    await task;
    return reference.getDownloadURL();
  }

  Future<String> uploadFileBytes({
    required String path,
    required Uint8List bytes,
    required String contentType,
  }) async {
    final Reference reference = (_storage ?? FirebaseStorage.instance).ref(
      path,
    );
    await reference.putData(bytes, SettableMetadata(contentType: contentType));
    return reference.getDownloadURL();
  }
}
