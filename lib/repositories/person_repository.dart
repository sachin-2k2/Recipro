import 'package:expense/models/person_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:expense/repositories/auth_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

//Abstract Interfaces
abstract class PersonRepository {
  Stream<List<PersonModel>> watchAll();

  Future<String> add(PersonModel person);
  Future<void> update(PersonModel person);
  Future<void> delete(String id);
}

//Firebase Implementation
class FirebasePersonRepository implements PersonRepository {
  FirebasePersonRepository(this._firestore, this._uid);

  final FirebaseFirestore _firestore;
  final String _uid;

  //each user has their own persons collection
  //path: users/{uid}/person
  CollectionReference<Map<String, dynamic>> get _col =>
      _firestore.collection('users').doc(_uid).collection('persons');

  @override
  Stream<List<PersonModel>> watchAll() {
    return _col
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => PersonModel.fromMap(doc.data(), doc.id))
              .toList(),
        );
  }

  @override
  Future<String> add(PersonModel person) async {
    final doc = await _col.add(person.toMap());
    return doc.id;
  }

  @override
  Future<void> update(PersonModel person) async {
    await _col.doc(person.id).update(person.toMap());
  }

  @override
  Future<void> delete(String id) async {
    await _col.doc(id).delete();
  }
}

//Riverpod provider
final personRepositoryProvider = Provider<PersonRepository>((ref) {
  //get current logged in user uid
  final authRepo = ref.watch(authRepositoryProvider);
  final uid = authRepo.currentUser?.uid;

  if (uid == null) throw Exception('User Not Logged In');
  return FirebasePersonRepository(FirebaseFirestore.instance, uid);
});
