import 'package:cloud_firestore/cloud_firestore.dart';

abstract final class MascotModel {
  static Map<String, dynamic> newMascotDocument({
    required String userId,
    required String imageUrl,
    required String storagePath,
  }) => {
    'userId': userId,
    'imageUrl': imageUrl,
    'storagePath': storagePath,
    'createdAt': FieldValue.serverTimestamp(),
  };
}
