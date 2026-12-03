import 'package:aut_cse464_class_project/models/student_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class StudentManagementProvider with ChangeNotifier {
  StudentManagementProvider({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;
  CollectionReference<Map<String, dynamic>> get _students =>
      _firestore.collection('students');

  Stream<List<StudentModel>> get studentsStream => _students
      .orderBy('id')
      .snapshots()
      .map(
        (snapshot) =>
            snapshot.docs
                .map(
                  (doc) => StudentModel.fromMap(doc.data(), documentId: doc.id),
                )
                .toList(),
      );

  Future<void> addStudent({required StudentModel student}) async {
    await _students.add(student.toMap());
  }

  Future<void> updateStudent({required StudentModel student}) async {
    final documentId = student.documentId;
    if (documentId == null) {
      throw ArgumentError('Student document ID is required for updating.');
    }
    await _students.doc(documentId).update(student.toMap());
  }

  Future<void> deleteStudent({required String documentId}) async {
    await _students.doc(documentId).delete();
  }

  Future<StudentModel?> searchStudentById(int id) async {
    final result = await _students.where('id', isEqualTo: id).limit(1).get();
    if (result.docs.isEmpty) return null;
    final doc = result.docs.first;
    return StudentModel.fromMap(doc.data(), documentId: doc.id);
  }
}
