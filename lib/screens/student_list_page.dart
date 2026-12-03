import 'package:aut_cse464_class_project/models/student_model.dart';
import 'package:aut_cse464_class_project/provider/student_management_provider.dart';
import 'package:aut_cse464_class_project/screens/add_students_page.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class StudentListPage extends StatefulWidget {
  const StudentListPage({super.key});

  @override
  State<StudentListPage> createState() => _StudentListPageState();
}

class _StudentListPageState extends State<StudentListPage> {
  final _searchController = TextEditingController();
  StudentModel? _searchResult;
  bool _hasSearched = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _search() async {
    final id = int.tryParse(_searchController.text.trim());
    if (id == null) {
      setState(() {
        _hasSearched = true;
        _searchResult = null;
      });
      return;
    }
    try {
      final result = await context
          .read<StudentManagementProvider>()
          .searchStudentById(id);
      if (!mounted) return;
      setState(() {
        _hasSearched = true;
        _searchResult = result;
      });
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Search failed: $error')));
    }
  }

  Future<void> _edit(StudentModel student) async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => AddStudentsPage(student: student)),
    );
  }

  Future<void> _delete(StudentModel student) async {
    final id = student.documentId;
    if (id == null) return;
    try {
      await context.read<StudentManagementProvider>().deleteStudent(
        documentId: id,
      );
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Student deleted')));
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Delete failed: $error')));
      }
    }
  }

  Widget _studentTile(StudentModel student) => Card(
    child: ListTile(
      leading: CircleAvatar(
        backgroundColor: Colors.pink,
        child: Text(
          student.name.isEmpty ? '?' : student.name[0].toUpperCase(),
          style: const TextStyle(color: Colors.white),
        ),
      ),
      title: Text(student.name),
      subtitle: Text(
        'ID: ${student.id} · ${student.department} · CGPA: ${student.cgpa}',
      ),
      onTap: () => _edit(student),
      trailing: IconButton(
        icon: const Icon(Icons.delete_outline),
        onPressed: () => _delete(student),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final provider = context.read<StudentManagementProvider>();
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.pink,
        foregroundColor: Colors.white,
        title: const Text('Student List'),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed:
            () => Navigator.of(
              context,
            ).push(MaterialPageRoute(builder: (_) => const AddStudentsPage())),
        backgroundColor: Colors.pink,
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Search by student ID',
                      border: OutlineInputBorder(),
                    ),
                    onSubmitted: (_) => _search(),
                  ),
                ),
                IconButton(onPressed: _search, icon: const Icon(Icons.search)),
              ],
            ),
          ),
          if (_hasSearched)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child:
                  _searchResult == null
                      ? const Align(
                        alignment: Alignment.centerLeft,
                        child: Text('No student found for that ID.'),
                      )
                      : _studentTile(_searchResult!),
            ),
          Expanded(
            child: StreamBuilder<List<StudentModel>>(
              stream: provider.studentsStream,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(
                    child: Text('Could not load students: ${snapshot.error}'),
                  );
                }
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                final students = snapshot.data ?? [];
                if (students.isEmpty) {
                  return const Center(child: Text('No students found.'));
                }
                return ListView.builder(
                  padding: const EdgeInsets.all(10),
                  itemCount: students.length,
                  itemBuilder:
                      (context, index) => _studentTile(students[index]),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
