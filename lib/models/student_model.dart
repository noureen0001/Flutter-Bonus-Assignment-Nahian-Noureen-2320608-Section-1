class StudentModel {
  final String? documentId;
  final int id;
  final String name;
  final String department;
  final double cgpa;

  const StudentModel({
    this.documentId,
    required this.id,
    required this.name,
    required this.department,
    required this.cgpa,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'department': department,
    'cgpa': cgpa,
  };

  factory StudentModel.fromMap(Map<String, dynamic> map, {String? documentId}) {
    return StudentModel(
      documentId: documentId,
      id: (map['id'] as num).toInt(),
      name: map['name'] as String? ?? '',
      department: map['department'] as String? ?? '',
      cgpa: (map['cgpa'] as num?)?.toDouble() ?? 0.0,
    );
  }

  @override
  String toString() =>
      'ID: $id, name: $name, department: $department, CGPA: $cgpa';
}
