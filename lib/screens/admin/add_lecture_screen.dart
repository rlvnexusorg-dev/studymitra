import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/lecture_model.dart';

class AddLectureScreen extends StatefulWidget {
  final String courseId;
  final LectureModel? lecture;

  const AddLectureScreen({super.key, required this.courseId, this.lecture});

  @override
  State<AddLectureScreen> createState() => _AddLectureScreenState();
}

class _AddLectureScreenState extends State<AddLectureScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  final _videoTitleController = TextEditingController();
  final _videoUrlController = TextEditingController();
  final _videoDurationController = TextEditingController();
  final _pdfTitleController = TextEditingController();
  final _pdfUrlController = TextEditingController();

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
        length: 2, vsync: this, initialIndex: _getInitialIndex());

    if (widget.lecture != null) {
      if (widget.lecture!.type == 'video') {
        _videoTitleController.text = widget.lecture!.title;
        _videoUrlController.text = widget.lecture!.videoUrl!;
        _videoDurationController.text = widget.lecture!.duration ?? '';
      } else {
        _pdfTitleController.text = widget.lecture!.title;
        _pdfUrlController.text = widget.lecture!.pdfUrl!;
      }
    }
  }

  int _getInitialIndex() {
    if (widget.lecture == null) return 0;
    return widget.lecture!.type == 'video' ? 0 : 1;
  }

  Future<void> _saveVideoLecture() async {
    if (_videoTitleController.text.isEmpty ||
        _videoUrlController.text.isEmpty) {
      _showSnack("Title aur Video URL zaroori hai!");
      return;
    }

    setState(() => _isLoading = true);

    try {
      final lectureData = {
        'title': _videoTitleController.text.trim(),
        'videoUrl': _videoUrlController.text.trim(),
        'duration': _videoDurationController.text.trim(),
        'type': 'video',
        'createdAt':
            widget.lecture?.createdAt ?? Timestamp.now(), // Preserve original date
      };

      if (widget.lecture != null) {
        await FirebaseFirestore.instance
            .collection('courses')
            .doc(widget.courseId)
            .collection('lectures')
            .doc(widget.lecture!.id)
            .update(lectureData);
      } else {
        final snapshot = await FirebaseFirestore.instance
            .collection('courses')
            .doc(widget.courseId)
            .collection('lectures')
            .get();
        lectureData['order'] = snapshot.docs.length + 1;
        await FirebaseFirestore.instance
            .collection('courses')
            .doc(widget.courseId)
            .collection('lectures')
            .add(lectureData);
      }

      if (mounted) {
        _showSnack(
            "Video lecture ${widget.lecture != null ? 'update' : 'add'} ho gaya! ✅",
            isSuccess: true);
        if (widget.lecture == null) {
          _videoTitleController.clear();
          _videoUrlController.clear();
          _videoDurationController.clear();
        }
        Navigator.pop(context, true); // Go back and indicate success
      }
    } catch (e) {
      _showSnack("Error: $e");
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _savePdfLecture() async {
    if (_pdfTitleController.text.isEmpty || _pdfUrlController.text.isEmpty) {
      _showSnack("Title aur PDF URL zaroori hai!");
      return;
    }

    setState(() => _isLoading = true);

    try {
      final lectureData = {
        'title': _pdfTitleController.text.trim(),
        'pdfUrl': _pdfUrlController.text.trim(),
        'type': 'pdf',
        'createdAt': widget.lecture?.createdAt ?? Timestamp.now(),
      };

      if (widget.lecture != null) {
        await FirebaseFirestore.instance
            .collection('courses')
            .doc(widget.courseId)
            .collection('lectures')
            .doc(widget.lecture!.id)
            .update(lectureData);
      } else {
        final snapshot = await FirebaseFirestore.instance
            .collection('courses')
            .doc(widget.courseId)
            .collection('lectures')
            .get();
        lectureData['order'] = snapshot.docs.length + 1;

        await FirebaseFirestore.instance
            .collection('courses')
            .doc(widget.courseId)
            .collection('lectures')
            .add(lectureData);
      }

      if (mounted) {
        _showSnack(
            "PDF lecture ${widget.lecture != null ? 'update' : 'add'} ho gaya! ✅",
            isSuccess: true);
        if (widget.lecture == null) {
          _pdfTitleController.clear();
          _pdfUrlController.clear();
        }
        Navigator.pop(context, true); // Go back and indicate success
      }
    } catch (e) {
      _showSnack("Error: $e");
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _showSnack(String msg, {bool isSuccess = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: isSuccess ? Colors.green : Colors.red,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    String? hint,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        filled: true,
        fillColor: Colors.white,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEditMode = widget.lecture != null;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        backgroundColor: const Color(0xFF6C63FF),
        iconTheme: const IconThemeData(color: Colors.white),
        title: Text(
          isEditMode ? "Lecture Edit Karo" : "Lecture Add Karo",
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        bottom: TabBar(
          controller: _tabController,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white60,
          indicatorColor: Colors.white,
          tabs: const [
            Tab(icon: Icon(Icons.play_circle), text: "Video"),
            Tab(icon: Icon(Icons.picture_as_pdf), text: "PDF"),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildVideoTab(isEditMode),
          _buildPdfTab(isEditMode),
        ],
      ),
    );
  }

  Widget _buildVideoTab(bool isEditMode) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          const SizedBox(height: 8),
          _buildHintBox(
              "YouTube video ka URL paste karo. Jaise: https://youtube.com/watch?v=xxxxx",
              Colors.blue),
          const SizedBox(height: 16),
          _buildTextField(
            controller: _videoTitleController,
            label: "Lecture Title",
            icon: Icons.title,
            hint: "Jaise: Introduction to Flutter",
          ),
          const SizedBox(height: 12),
          _buildTextField(
            controller: _videoUrlController,
            label: "YouTube Video URL",
            icon: Icons.link,
            hint: "https://youtube.com/watch?v=...",
          ),
          const SizedBox(height: 12),
          _buildTextField(
            controller: _videoDurationController,
            label: "Duration (optional)",
            icon: Icons.timer,
            hint: "Jaise: 12:30",
          ),
          const SizedBox(height: 24),
          _buildSaveButton(
              isEditMode ? "Update Video" : "Save Video Lecture",
              _saveVideoLecture, const Color(0xFF6C63FF)),
        ],
      ),
    );
  }

  Widget _buildPdfTab(bool isEditMode) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          const SizedBox(height: 8),
          _buildHintBox(
              "Google Drive ya kisi bhi hosting se PDF ka direct URL paste karo.",
              Colors.red),
          const SizedBox(height: 16),
          _buildTextField(
            controller: _pdfTitleController,
            label: "PDF Title",
            icon: Icons.title,
            hint: "Jaise: Chapter 1 Notes",
          ),
          const SizedBox(height: 12),
          _buildTextField(
            controller: _pdfUrlController,
            label: "PDF URL",
            icon: Icons.link,
            hint: "https://drive.google.com/...",
          ),
          const SizedBox(height: 24),
          _buildSaveButton(
              isEditMode ? "Update PDF" : "Save PDF Lecture",
              _savePdfLecture, Colors.red),
        ],
      ),
    );
  }

  Widget _buildHintBox(String text, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: TextStyle(color: color, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSaveButton(String text, VoidCallback onPressed, Color color) {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton.icon(
        onPressed: _isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        icon: _isLoading
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              )
            : const Icon(Icons.save),
        label: Text(
          _isLoading ? "Saving..." : text,
          style: const TextStyle(fontSize: 15),
        ),
      ),
    );
  }
}
