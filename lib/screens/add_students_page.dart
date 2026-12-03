import 'package:aut_cse464_class_project/models/student_model.dart';
import 'package:aut_cse464_class_project/provider/student_management_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class AddStudentsPage extends StatefulWidget {
  const AddStudentsPage({super.key, this.student});

  final StudentModel? student;

  @override
  State<AddStudentsPage> createState() => _AddStudentsPageState();
}

class _AddStudentsPageState extends State<AddStudentsPage> {
  final formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final idController = TextEditingController();
  final cgpaController = TextEditingController();
  final disController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final student = widget.student;
    if (student != null) {
      nameController.text = student.name;
      idController.text = student.id.toString();
      cgpaController.text = student.cgpa.toString();
      disController.text = student.department;
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    idController.dispose();
    cgpaController.dispose();
    disController.dispose();
    super.dispose();
  }

  Future<void> _saveStudent() async {
    if (!formKey.currentState!.validate()) return;
    final student = StudentModel(
      documentId: widget.student?.documentId,
      id: int.parse(idController.text),
      name: nameController.text.trim(),
      department: disController.text.trim(),
      cgpa: double.tryParse(cgpaController.text) ?? 0.0,
    );
    final provider = context.read<StudentManagementProvider>();
    try {
      if (widget.student == null) {
        await provider.addStudent(student: student);
      } else {
        await provider.updateStudent(student: student);
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.student == null ? 'Student saved' : 'Student updated',
          ),
        ),
      );
      Navigator.of(context).pop();
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not save student: $error')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.student == null ? 'Add Student' : 'Edit Student'),
        backgroundColor: Colors.pink,
        foregroundColor: Colors.white,
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(20),
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            foregroundColor: Colors.white,
            backgroundColor: Colors.pink,
          ),
          onPressed: _saveStudent,
          child: Text(
            widget.student == null ? 'Save Student' : 'Update Student',
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: formKey,
          child: Column(
            children: [
              TextFormField(
                controller: nameController,
                textInputAction: TextInputAction.next,
                decoration: _decoration('Student Name', Icons.person),
                validator: (value) {
                  if (value == null || value.trim().isEmpty)
                    return 'Name is required';
                  if (value.trim().length < 5)
                    return 'Name must be at least 5 letters';
                  return null;
                },
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: idController,
                textInputAction: TextInputAction.next,
                keyboardType: TextInputType.number,
                decoration: _decoration('Student ID', Icons.badge),
                validator: (value) {
                  if (value == null || int.tryParse(value) == null)
                    return 'Enter a valid ID';
                  if (value.length != 7) return 'ID must be 7 digits';
                  return null;
                },
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: cgpaController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                textInputAction: TextInputAction.next,
                decoration: _decoration('Student CGPA', Icons.numbers),
                validator: (value) {
                  if (value != null &&
                      value.isNotEmpty &&
                      double.tryParse(value) == null) {
                    return 'Enter a valid CGPA';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: disController,
                keyboardType: TextInputType.multiline,
                maxLines: 5,
                decoration: _decoration('Student Info', Icons.school),
              ),
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration _decoration(String label, IconData icon) => InputDecoration(
    label: Text(label),
    prefixIcon: Icon(icon, color: Colors.pink),
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
  );
}
