import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'data.dart';

// All the Firestore calls for medications live here.
// Path: users/{uid}/medications/{id}
class MedicationService {
  // each user only gets their own medications collection
  CollectionReference<Map<String, dynamic>> get collection {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    return FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('medications');
  }

  // Read: live list, sorted by name
  Stream<List<Medication>> getMedications() {
    return collection.snapshots().map((snapshot) {
      final meds = snapshot.docs
          .map((doc) => Medication.fromMap(doc.data(), id: doc.id))
          .toList();
      meds.sort(
        (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
      );
      return meds;
    });
  }

  // Create
  Future<void> addMedication(Medication med) {
    return collection.add(med.toMap());
  }

  // Update
  Future<void> updateMedication(Medication med) {
    return collection.doc(med.id).update(med.toMap());
  }

  // Delete
  Future<void> deleteMedication(Medication med) {
    return collection.doc(med.id).delete();
  }

  // Used by the UNDO button after a delete
  Future<void> restoreMedication(Medication med) {
    return collection.doc(med.id).set(med.toMap());
  }
}