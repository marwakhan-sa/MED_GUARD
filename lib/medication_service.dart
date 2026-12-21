import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'data.dart';

class MedicationService {
  CollectionReference<Map<String, dynamic>> get collection {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    return FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('medications');
  }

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

  Future<void> addMedication(Medication med) {
    return collection.add(med.toMap());
  }

  Future<void> updateMedication(Medication med) {
    return collection.doc(med.id).update(med.toMap());
  }

  Future<void> deleteMedication(Medication med) {
    return collection.doc(med.id).delete();
  }

  Future<void> restoreMedication(Medication med) {
    return collection.doc(med.id).set(med.toMap());
  }
}