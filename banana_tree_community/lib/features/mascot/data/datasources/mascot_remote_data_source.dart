import 'package:cloud_firestore/cloud_firestore.dart';

abstract interface class MascotRemoteDataSource {
  String newMascotId();
  Future<void> saveMascot({
    required String mascotId,
    required Map<String, dynamic> data,
  });
}

class MascotRemoteDataSourceImpl implements MascotRemoteDataSource {
  MascotRemoteDataSourceImpl({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _mascots =>
      _firestore.collection('mascots');

  @override
  String newMascotId() => _mascots.doc().id;

  @override
  Future<void> saveMascot({
    required String mascotId,
    required Map<String, dynamic> data,
  }) => _mascots.doc(mascotId).set(data);
}
