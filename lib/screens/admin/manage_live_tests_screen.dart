import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:studymitra/models/live_test_model.dart';
import 'package:studymitra/screens/admin/add_question_screen.dart';
import 'package:studymitra/screens/admin/view_results_screen.dart';

class ManageLiveTestsScreen extends StatefulWidget {
  const ManageLiveTestsScreen({super.key});

  @override
  State<ManageLiveTestsScreen> createState() => _ManageLiveTestsScreenState();
}

class _ManageLiveTestsScreenState extends State<ManageLiveTestsScreen> {
  // Method to show the bottom sheet for adding or editing a test
  void _showAddEditTestSheet({LiveTestModel? test}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _AddEditTestSheet(test: test),
    );
  }

  // Method to show delete confirmation dialog
  void _showDeleteConfirmationDialog(String testId, String testTitle) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Test?'),
        content: Text(
            'Are you sure you want to delete "$testTitle"? This will also delete all its questions and results. This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop(); // Close the dialog
              _deleteTest(testId);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  // Method to delete a test
  Future<void> _deleteTest(String testId) async {
    // This is a simple delete. For a real app, you'd implement a Cloud Function
    // for cascading deletes of questions and results.
    await FirebaseFirestore.instance
        .collection('liveTests')
        .doc(testId)
        .delete();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Test deleted successfully!'),
            backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5), // Light grey background
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('liveTests')
            .orderBy('createdAt', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return _buildEmptyState();
          }

          final tests = snapshot.data!.docs.map((doc) {
            return LiveTestModel.fromMap(
                doc.data() as Map<String, dynamic>, doc.id);
          }).toList();

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: tests.length,
            itemBuilder: (context, index) {
              final test = tests[index];
              return _TestCard(
                test: test,
                onEdit: () => _showAddEditTestSheet(test: test),
                onDelete: () =>
                    _showDeleteConfirmationDialog(test.id, test.title),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddEditTestSheet(),
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Add New Test',
            style: TextStyle(color: Colors.white)),
        backgroundColor: const Color(0xFF6C63FF),
      ),
    );
  }

  // Empty state widget
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.quiz_outlined, size: 80, color: Colors.grey.shade400),
          const SizedBox(height: 20),
          const Text(
            'No Live Tests Found',
            style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.grey),
          ),
          const SizedBox(height: 8),
          Text(
            'Tap the "Add New Test" button to create one.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
          ),
        ],
      ),
    );
  }
}

// Card widget for displaying a single test
class _TestCard extends StatelessWidget {
  final LiveTestModel test;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _TestCard(
      {required this.test, required this.onEdit, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primaryColor = const Color(0xFF6C63FF);

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 4,
      shadowColor: Colors.black.withOpacity(0.1),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header section
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: primaryColor.withOpacity(0.1),
                  child: Icon(Icons.quiz, color: primaryColor),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(test.title,
                          style: theme.textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.bold)),
                      Text(test.subject,
                          style: theme.textTheme.bodyMedium
                              ?.copyWith(color: Colors.grey.shade600)),
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  onSelected: (value) {
                    if (value == 'edit') {
                      onEdit();
                    } else if (value == 'delete') {
                      onDelete();
                    }
                  },
                  itemBuilder: (context) => [
                    const PopupMenuItem(value: 'edit', child: Text('Edit Test')),
                    const PopupMenuItem(
                        value: 'delete',
                        child: Text('Delete Test',
                            style: TextStyle(color: Colors.red))),
                  ],
                ),
              ],
            ),
          ),

          const Divider(height: 1, indent: 16, endIndent: 16),

          // Info section
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _InfoChip(
                    icon: Icons.calendar_today,
                    text: DateFormat.yMMMd().format(test.date)),
                _InfoChip(
                    icon: Icons.timer_outlined,
                    text: '${test.durationInMinutes} mins'),
                _StatusChip(isPublished: test.isPublished),
              ],
            ),
          ),

          // Action buttons footer
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.grey.shade50,
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(15),
                bottomRight: Radius.circular(15),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton.icon(
                  onPressed: () {
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) =>
                                AddQuestionScreen(testId: test.id)));
                  },
                  icon: const Icon(Icons.add_comment_outlined, size: 18),
                  label: const Text('Add Questions'),
                  style: TextButton.styleFrom(foregroundColor: primaryColor),
                ),
                const SizedBox(width: 8),
                TextButton.icon(
                  onPressed: () {
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => ViewResultsScreen(testId: test.id)));
                  },
                  icon: const Icon(Icons.bar_chart_outlined, size: 18),
                  label: const Text('View Results'),
                  style: TextButton.styleFrom(foregroundColor: Colors.green),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String text;
  const _InfoChip({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 16, color: Colors.grey.shade700),
        const SizedBox(width: 6),
        Text(text,
            style: TextStyle(color: Colors.grey.shade800, fontSize: 13)),
      ],
    );
  }
}

class _StatusChip extends StatelessWidget {
  final bool isPublished;
  const _StatusChip({required this.isPublished});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: isPublished
            ? Colors.green.withOpacity(0.1)
            : Colors.orange.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        isPublished ? 'Published' : 'Draft',
        style: TextStyle(
          color:
              isPublished ? Colors.green.shade800 : Colors.orange.shade800,
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
    );
  }
}

// Bottom sheet for adding/editing a test
class _AddEditTestSheet extends StatefulWidget {
  final LiveTestModel? test;
  const _AddEditTestSheet({this.test});

  @override
  State<_AddEditTestSheet> createState() => _AddEditTestSheetState();
}

class _AddEditTestSheetState extends State<_AddEditTestSheet> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _subjectController;
  late TextEditingController _durationController;
  DateTime _selectedDate = DateTime.now();
  bool _isPublished = false;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    final test = widget.test;
    _titleController = TextEditingController(text: test?.title ?? '');
    _subjectController = TextEditingController(text: test?.subject ?? '');
    _durationController =
        TextEditingController(text: test?.durationInMinutes.toString() ?? '');
    _selectedDate = test?.date ?? DateTime.now();
    _isPublished = test?.isPublished ?? false;
  }

  Future<void> _pickDate() async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (pickedDate != null && pickedDate != _selectedDate) {
      setState(() {
        _selectedDate = pickedDate;
      });
    }
  }

  Future<void> _saveTest() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    setState(() => _isLoading = true);

    try {
      final testData = {
        'title': _titleController.text.trim(),
        'subject': _subjectController.text.trim(),
        'date': Timestamp.fromDate(_selectedDate),
        'durationInMinutes': int.parse(_durationController.text.trim()),
        'isPublished': _isPublished,
        'createdAt':
            widget.test?.createdAt ?? Timestamp.now(), // Preserve original or set new
      };

      if (widget.test == null) {
        // Add new test
        await FirebaseFirestore.instance.collection('liveTests').add(testData);
      } else {
        // Update existing test
        await FirebaseFirestore.instance
            .collection('liveTests')
            .doc(widget.test!.id)
            .update(testData);
      }

      if (mounted) {
        Navigator.pop(context); // Close bottom sheet
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(
                  'Test ${widget.test == null ? 'added' : 'updated'} successfully!'),
              backgroundColor: Colors.green),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text('Failed to save test: $e'),
              backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditMode = widget.test != null;
    return Container(
      padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
          left: 16,
          right: 16,
          top: 16),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                  child: Text(isEditMode ? 'Edit Test' : 'Add New Test',
                      style: Theme.of(context)
                          .textTheme
                          .headlineSmall
                          ?.copyWith(fontWeight: FontWeight.bold))),
              const SizedBox(height: 20),
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                    labelText: 'Test Title', border: OutlineInputBorder()),
                validator: (value) =>
                    value == null || value.isEmpty ? 'Please enter a title' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _subjectController,
                decoration: const InputDecoration(
                    labelText: 'Subject', border: OutlineInputBorder()),
                validator: (value) => value == null || value.isEmpty
                    ? 'Please enter a subject'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _durationController,
                decoration: const InputDecoration(
                    labelText: 'Duration (in minutes)',
                    border: OutlineInputBorder()),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a duration.';
                  }
                  if (int.tryParse(value) == null) {
                    return 'Please enter a valid number.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Text(
                        'Test Date: ${DateFormat.yMMMd().format(_selectedDate)}'),
                  ),
                  TextButton.icon(
                    onPressed: _pickDate,
                    icon: const Icon(Icons.calendar_month),
                    label: const Text('Change Date'),
                  ),
                ],
              ),
              SwitchListTile(
                title: const Text('Publish Test'),
                subtitle: const Text('Make this test visible to students.'),
                value: _isPublished,
                onChanged: (value) => setState(() => _isPublished = value),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _saveTest,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF6C63FF),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  child: _isLoading
                      ? const CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation(Colors.white))
                      : Text(isEditMode ? 'Update Test' : 'Save Test',
                          style: const TextStyle(
                              color: Colors.white, fontSize: 16)),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
