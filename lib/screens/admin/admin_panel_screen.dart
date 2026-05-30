import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:studymitra/models/live_test_model.dart';
import 'package:studymitra/screens/admin/manage_live_tests_screen.dart';
import 'package:studymitra/screens/admin/manage_shorts_screen.dart';
import 'package:studymitra/screens/admin/manage_slider_screen.dart';
import 'admin_course_detail_screen.dart';

class AdminPanelScreen extends StatefulWidget {
  const AdminPanelScreen({super.key});

  @override
  State<AdminPanelScreen> createState() => _AdminPanelScreenState();
}

class _AdminPanelScreenState extends State<AdminPanelScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        backgroundColor: const Color(0xFF6C63FF),
        title: const Text(
          "Admin Panel",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
        bottom: TabBar(
          controller: _tabController,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white60,
          indicatorColor: Colors.white,
          isScrollable: true,
          tabs: const [
            Tab(icon: Icon(Icons.book), text: "Courses"),
            Tab(icon: Icon(Icons.live_tv), text: "Live Tests"),
            Tab(icon: Icon(Icons.people), text: "Users"),
            Tab(icon: Icon(Icons.bar_chart), text: "Stats"),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: const [
          _CoursesTab(),
          _LiveTestsTab(),
          _UsersTab(),
          _StatsTab()
        ],
      ),
      floatingActionButton: ListenableBuilder(
        listenable: _tabController,
        builder: (context, _) {
          if (_tabController.index != 0) return const SizedBox();
          return FloatingActionButton.extended(
            backgroundColor: const Color(0xFF6C63FF),
            onPressed: () {
              showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                backgroundColor: Colors.transparent,
                builder: (_) => const _AddCourseSheet(),
              );
            },
            icon: const Icon(Icons.add, color: Colors.white),
            label: const Text(
              "Course Add Karo",
              style: TextStyle(color: Colors.white),
            ),
          );
        },
      ),
    );
  }
}

// ─── Courses Tab ───────────────────────────────────────────
class _CoursesTab extends StatelessWidget {
  const _CoursesTab();

  Future<void> _deleteCourse(String courseId) async {
    await FirebaseFirestore.instance
        .collection('courses')
        .doc(courseId)
        .delete();
  }

  void _showDeleteDialog(BuildContext context, String courseId) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Course Delete Karo?"),
        content: const Text(
          "Kya aap sure hain? Yeh action undo nahi ho sakta!",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () {
              _deleteCourse(courseId);
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text("Delete", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Widget _placeholderThumb() {
    return Container(
      width: 60,
      height: 60,
      color: const Color(0xFF6C63FF).withOpacity(0.1),
      child: const Icon(Icons.book, color: Color(0xFF6C63FF)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const ManageSliderScreen(),
                      ),
                    );
                  },
                  icon: const Icon(Icons.image, color: Colors.white),
                  label: const Text(
                    "Manage Slider",
                    style: TextStyle(color: Colors.white),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF6C63FF),
                    minimumSize: const Size(double.infinity, 50),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const ManageShortsScreen(),
                      ),
                    );
                  },
                  icon: const Icon(Icons.video_library, color: Colors.white),
                  label: const Text(
                    "Manage Shorts",
                    style: TextStyle(color: Colors.white),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF6C63FF),
                    minimumSize: const Size(double.infinity, 50),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('courses')
                .orderBy('createdAt', descending: true)
                .snapshots(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.book_outlined,
                          size: 80, color: Colors.grey),
                      const SizedBox(height: 16),
                      const Text(
                        "Koi course nahi hai Naya course add karo!",
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.grey),
                      ),
                      const SizedBox(height: 24),
                      ElevatedButton.icon(
                        onPressed: () {
                          showModalBottomSheet(
                            context: context,
                            isScrollControlled: true,
                            backgroundColor: Colors.transparent,
                            builder: (_) => const _AddCourseSheet(),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF6C63FF),
                          foregroundColor: Colors.white,
                        ),
                        icon: const Icon(Icons.add),
                        label: const Text("Course Add Karo"),
                      ),
                    ],
                  ),
                );
              }

              final courses = snapshot.data!.docs;

              return ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: courses.length,
                itemBuilder: (context, index) {
                  final data = courses[index].data() as Map<String, dynamic>;
                  final courseId = courses[index].id;
                  final enrolledCount =
                      (data['enrolledUsers'] as List?)?.length ?? 0;

                  return GestureDetector(
                    // ✅ Course pe click karne se andar jayenge
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => AdminCourseDetailScreen(
                            courseId: courseId,
                            courseTitle: data['title'] ?? '',
                          ),
                        ),
                      );
                    },
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          ListTile(
                            contentPadding: const EdgeInsets.all(12),
                            leading: ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: data['thumbnail'] != null &&
                                      data['thumbnail'].toString().isNotEmpty
                                  ? Image.network(
                                      data['thumbnail'],
                                      width: 60,
                                      height: 60,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, __, ___) =>
                                          _placeholderThumb(),
                                    )
                                  : _placeholderThumb(),
                            ),
                            title: Text(
                              data['title'] ?? '',
                              style:
                                  const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(data['category'] ?? ''),
                                Text(
                                  data['isFree'] == true
                                      ? "FREE"
                                      : "₹${data['price'] ?? 0}",
                                  style: TextStyle(
                                    color: data['isFree'] == true
                                        ? Colors.green
                                        : const Color(0xFF6C63FF),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                            trailing: PopupMenuButton(
                              itemBuilder: (_) => [
                                const PopupMenuItem(
                                  value: 'content',
                                  child: Row(
                                    children: [
                                      Icon(
                                        Icons.add_circle,
                                        color: Color(0xFF6C63FF),
                                      ),
                                      SizedBox(width: 8),
                                      Text("Content Add Karo"),
                                    ],
                                  ),
                                ),
                                const PopupMenuItem(
                                  value: 'edit',
                                  child: Row(
                                    children: [
                                      Icon(Icons.edit, color: Colors.orange),
                                      SizedBox(width: 8),
                                      Text("Edit"),
                                    ],
                                  ),
                                ),
                                const PopupMenuItem(
                                  value: 'delete',
                                  child: Row(
                                    children: [
                                      Icon(Icons.delete, color: Colors.red),
                                      SizedBox(width: 8),
                                      Text("Delete"),
                                    ],
                                  ),
                                ),
                              ],
                              onSelected: (value) {
                                if (value == 'content') {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => AdminCourseDetailScreen(
                                        courseId: courseId,
                                        courseTitle: data['title'] ?? '',
                                      ),
                                    ),
                                  );
                                } else if (value == 'edit') {
                                  showModalBottomSheet(
                                    context: context,
                                    isScrollControlled: true,
                                    backgroundColor: Colors.transparent,
                                    builder: (_) => _AddCourseSheet(
                                      courseId: courseId,
                                      existingData: data,
                                    ),
                                  );
                                } else if (value == 'delete') {
                                  _showDeleteDialog(context, courseId);
                                }
                              },
                            ),
                          ),

                          // ✅ Bottom stats bar
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFF6C63FF).withOpacity(0.04),
                              borderRadius: const BorderRadius.only(
                                bottomLeft: Radius.circular(16),
                                bottomRight: Radius.circular(16),
                              ),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.people,
                                  size: 14,
                                  color: Colors.grey,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  "$enrolledCount Enrolled",
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey,
                                  ),
                                ),
                                const Spacer(),
                                const Icon(
                                  Icons.touch_app,
                                  size: 14,
                                  color: Color(0xFF6C63FF),
                                ),
                                const SizedBox(width: 4),
                                const Text(
                                  "Tap karo content add karne ke liye",
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Color(0xFF6C63FF),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

// ─── Live Tests Tab ────────────────────────────────────────
class _LiveTestsTab extends StatelessWidget {
  const _LiveTestsTab();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: ElevatedButton.icon(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const ManageLiveTestsScreen(),
                ),
              );
            },
            icon: const Icon(Icons.add, color: Colors.white),
            label: const Text(
              "Manage Live Tests",
              style: TextStyle(color: Colors.white),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF6C63FF),
              minimumSize: const Size(double.infinity, 50),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
        Expanded(
          child: StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('liveTests')
                .orderBy('createdAt', descending: true)
                .snapshots(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                return const Center(
                  child: Text(
                    'No live tests found.Add one to get started!',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey),
                  ),
                );
              }
              final tests = snapshot.data!.docs
                  .map((doc) => LiveTestModel.fromMap(
                      doc.data() as Map<String, dynamic>, doc.id))
                  .toList();

              return ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: tests.length,
                itemBuilder: (context, index) {
                  final test = tests[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    child: ListTile(
                      contentPadding: const EdgeInsets.all(16),
                      title: Text(test.title,
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(test.subject),
                          const SizedBox(height: 4),
                          Text(
                              'Date: ${DateFormat.yMMMd().format(test.date)}'),
                          Text('Duration: ${test.durationInMinutes} mins'),
                        ],
                      ),
                      trailing: Icon(
                        test.isPublished
                            ? Icons.check_circle
                            : Icons.unpublished,
                        color:
                            test.isPublished ? Colors.green : Colors.orange,
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

// ─── Add / Edit Course Sheet ────────────────────────────────
class _AddCourseSheet extends StatefulWidget {
  final String? courseId;
  final Map<String, dynamic>? existingData;

  const _AddCourseSheet({this.courseId, this.existingData});

  @override
  State<_AddCourseSheet> createState() => _AddCourseSheetState();
}

class _AddCourseSheetState extends State<_AddCourseSheet> {
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _instructorController = TextEditingController();
  final _priceController = TextEditingController();
  final _thumbnailUrlController = TextEditingController();

  String _selectedCategory = 'Science';
  bool _isFree = true;
  bool _isLoading = false;

  final List<String> _categories = [
    'Science',
    'Maths',
    'English',
    'Computer',
    'History',
  ];

  @override
  void initState() {
    super.initState();
    if (widget.existingData != null) {
      _titleController.text = widget.existingData!['title'] ?? '';
      _descController.text = widget.existingData!['description'] ?? '';
      _instructorController.text =
          widget.existingData!['instructorName'] ?? '';
      _priceController.text =
          widget.existingData!['price']?.toString() ?? '0';
      _selectedCategory = widget.existingData!['category'] ?? 'Science';
      _isFree = widget.existingData!['isFree'] ?? true;
      _thumbnailUrlController.text = widget.existingData!['thumbnail'] ?? '';
    }
  }

  Future<void> _saveCourse() async {
    if (_titleController.text.isEmpty ||
        _descController.text.isEmpty ||
        _instructorController.text.isEmpty) {
      _showSnack("Sab fields bharo!");
      return;
    }

    setState(() => _isLoading = true);

    try {
      final courseData = {
        'title': _titleController.text.trim(),
        'description': _descController.text.trim(),
        'instructorName': _instructorController.text.trim(),
        'category': _selectedCategory,
        'isFree': _isFree,
        'price': _isFree ? 0 : double.parse(_priceController.text.trim()),
        'thumbnail': _thumbnailUrlController.text.trim(),
        'enrolledUsers': widget.existingData?['enrolledUsers'] ?? [],
        'createdAt': widget.courseId == null
            ? Timestamp.now()
            : widget.existingData!['createdAt'],
      };

      if (widget.courseId == null) {
        await FirebaseFirestore.instance.collection('courses').add(courseData);
      } else {
        await FirebaseFirestore.instance
            .collection('courses')
            .doc(widget.courseId)
            .update(courseData);
      }

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              widget.courseId == null
                  ? "Course add ho gaya! 🎉"
                  : "Course update ho gaya! ✅",
            ),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      _showSnack("Error: $e");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _showSnack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    int maxLines = 1,
    String? hint,
    TextInputType keyboardType = TextInputType.text,
    Function(String)? onChanged,
  }) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      onChanged: onChanged,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.92,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
      ),
      child: Column(
        children: [
          Container(
            margin: const EdgeInsets.only(top: 12),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              widget.courseId == null
                  ? "Naya Course Add Karo"
                  : "Course Edit Karo",
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (_thumbnailUrlController.text.isNotEmpty)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.network(
                        _thumbnailUrlController.text,
                        width: double.infinity,
                        height: 150,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          height: 150,
                          color: Colors.grey.shade200,
                          child: const Center(child: Text("Invalid image URL")),
                        ),
                      ),
                    ),
                  if (_thumbnailUrlController.text.isNotEmpty)
                    const SizedBox(height: 12),
                  _buildTextField(
                    controller: _thumbnailUrlController,
                    label: "Thumbnail Image URL",
                    icon: Icons.image_outlined,
                    hint: "https://example.com/image.jpg",
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: 12),
                  _buildTextField(
                    controller: _titleController,
                    label: "Course Title",
                    icon: Icons.title,
                  ),
                  const SizedBox(height: 12),
                  _buildTextField(
                    controller: _descController,
                    label: "Description",
                    icon: Icons.description,
                    maxLines: 3,
                  ),
                  const SizedBox(height: 12),
                  _buildTextField(
                    controller: _instructorController,
                    label: "Instructor Ka Naam",
                    icon: Icons.person,
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    //value: _selectedCategory,
                    decoration: InputDecoration(
                      labelText: "Category",
                      prefixIcon: const Icon(Icons.category),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    items: _categories
                        .map(
                          (cat) =>
                              DropdownMenuItem(value: cat, child: Text(cat)),
                        )
                        .toList(),
                    onChanged: (val) =>
                        setState(() => _selectedCategory = val!),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade300),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.monetization_on_outlined),
                        const SizedBox(width: 8),
                        const Text("Free Course?"),
                        const Spacer(),
                        Switch(
                          value: _isFree,
                          activeThumbColor: const Color(0xFF6C63FF),
                          onChanged: (val) => setState(() => _isFree = val),
                        ),
                      ],
                    ),
                  ),
                  if (!_isFree) ...[
                    const SizedBox(height: 12),
                    _buildTextField(
                      controller: _priceController,
                      label: "Price (₹)",
                      icon: Icons.currency_rupee,
                      keyboardType: TextInputType.number,
                    ),
                  ],
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _saveCourse,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF6C63FF),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: _isLoading
                          ? const CircularProgressIndicator(color: Colors.white)
                          : Text(
                              widget.courseId == null
                                  ? "Course Save Karo"
                                  : "Update Karo",
                              style: const TextStyle(fontSize: 16),
                            ),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Users Tab ─────────────────────────────────────────────
class _UsersTab extends StatelessWidget {
  const _UsersTab();

  // ✅ User block/unblock karo
  Future<void> _toggleBlock(String userId, bool isBlocked) async {
    await FirebaseFirestore.instance.collection('users').doc(userId).update({
      'isBlocked': !isBlocked,
    });
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('users')
          .orderBy('createdAt', descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const Center(child: Text("Koi user nahi hai"));
        }

        final users = snapshot.data!.docs;

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: users.length,
          itemBuilder: (context, index) {
            final data = users[index].data() as Map<String, dynamic>;
            final userId = users[index].id;
            final isBlocked = data['isBlocked'] ?? false;
            final enrolledCourses =
                (data['enrolledCourses'] as List?)?.length ?? 0;

            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: isBlocked ? Colors.red.shade50 : Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color:
                      isBlocked ? Colors.red.shade200 : Colors.transparent,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                children: [
                  ListTile(
                    leading: Stack(
                      children: [
                        CircleAvatar(
                          backgroundColor:
                              isBlocked ? Colors.red : const Color(0xFF6C63FF),
                          child: Text(
                            (data['name'] ?? 'U')[0].toUpperCase(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        if (isBlocked)
                          Positioned(
                            right: 0,
                            bottom: 0,
                            child: Container(
                              width: 14,
                              height: 14,
                              decoration: const BoxDecoration(
                                color: Colors.red,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.block,
                                size: 10,
                                color: Colors.white,
                              ),
                            ),
                          ),
                      ],
                    ),
                    title: Row(
                      children: [
                        Text(
                          data['name'] ?? 'Unknown',
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(width: 6),
                        if (isBlocked)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.red,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: const Text(
                              "BLOCKED",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 9,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                      ],
                    ),
                    subtitle: Text(data['email'] ?? ''),
                    trailing: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: data['role'] == 'admin'
                            ? Colors.red.shade50
                            : Colors.green.shade50,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        data['role'] ?? 'student',
                        style: TextStyle(
                          color: data['role'] == 'admin'
                              ? Colors.red
                              : Colors.green,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),

                  // ✅ User details + action buttons
                  Container(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                    child: Row(
                      children: [
                        // Enrolled courses count
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF6C63FF).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.book,
                                size: 13,
                                color: Color(0xFF6C63FF),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                "$enrolledCourses Courses",
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF6C63FF),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Spacer(),

                        // ✅ View enrolled courses button
                        TextButton.icon(
                          onPressed: () {
                            _showEnrolledCourses(context, data);
                          },
                          icon: const Icon(Icons.visibility, size: 14),
                          label: const Text("Courses"),
                          style: TextButton.styleFrom(
                            foregroundColor: const Color(0xFF6C63FF),
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                          ),
                        ),

                        const SizedBox(width: 4),

                        // ✅ Block/Unblock button
                        ElevatedButton.icon(
                          onPressed: () {
                            _showBlockDialog(
                              context,
                              userId,
                              isBlocked,
                              data['name'] ?? 'User',
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor:
                                isBlocked ? Colors.green : Colors.red,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          icon: Icon(
                            isBlocked ? Icons.check_circle : Icons.block,
                            size: 14,
                          ),
                          label: Text(
                            isBlocked ? "Unblock" : "Block",
                            style: const TextStyle(fontSize: 12),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // ✅ Enrolled courses dialog
  void _showEnrolledCourses(
    BuildContext context,
    Map<String, dynamic> userData,
  ) {
    final enrolledCourses = List<String>.from(
      userData['enrolledCourses'] ?? [],
    );

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Column(
        children: [
          Container(
            margin: const EdgeInsets.only(top: 12),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              "${userData['name']} ke Enrolled Courses",
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(
            child: enrolledCourses.isEmpty
                ? const Center(
                    child: Text(
                      "Koi course enroll nahi kiya",
                      style: TextStyle(color: Colors.grey),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: enrolledCourses.length,
                    itemBuilder: (context, index) {
                      return FutureBuilder<DocumentSnapshot>(
                        future: FirebaseFirestore.instance
                            .collection('courses')
                            .doc(enrolledCourses[index])
                            .get(),
                        builder: (context, snap) {
                          if (!snap.hasData) {
                            return const ListTile(title: Text("Loading..."));
                          }
                          final courseData =
                              snap.data!.data() as Map<String, dynamic>?;
                          return Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color:
                                  const Color(0xFF6C63FF).withOpacity(0.05),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: const Color(0xFF6C63FF)
                                    .withOpacity(0.2),
                              ),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.book,
                                  color: Color(0xFF6C63FF),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    courseData?['title'] ?? 'Course',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: courseData?['isFree'] == true
                                        ? Colors.green.shade50
                                        : const Color(
                                            0xFF6C63FF,
                                          ).withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    courseData?['isFree'] == true
                                        ? "FREE"
                                        : "₹${courseData?['price'] ?? 0}",
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      color: courseData?['isFree'] == true
                                          ? Colors.green
                                          : const Color(0xFF6C63FF),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  // ✅ Block dialog
  void _showBlockDialog(
    BuildContext context,
    String userId,
    bool isBlocked,
    String userName,
  ) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(isBlocked ? "User Unblock Karo?" : "User Block Karo?"),
        content: Text(
          isBlocked
              ? "$userName ko unblock karne se wo app use kar sakta hai."
              : "$userName ko block karne se wo app login nahi kar sakta.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () {
              _toggleBlock(userId, isBlocked);
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: isBlocked ? Colors.green : Colors.red,
            ),
            child: Text(
              isBlocked ? "Unblock" : "Block",
              style: const TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Stats Tab ─────────────────────────────────────────────
class _StatsTab extends StatelessWidget {
  const _StatsTab();

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          StreamBuilder<QuerySnapshot>(
            stream:
                FirebaseFirestore.instance.collection('courses').snapshots(),
            builder: (context, snapshot) {
              final count = snapshot.data?.docs.length ?? 0;
              return _StatCard(
                icon: Icons.book,
                title: "Total Courses",
                value: count.toString(),
                color: const Color(0xFF6C63FF),
              );
            },
          ),
          const SizedBox(height: 12),
          StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance.collection('users').snapshots(),
            builder: (context, snapshot) {
              final count = snapshot.data?.docs.length ?? 0;
              return _StatCard(
                icon: Icons.people,
                title: "Total Users",
                value: count.toString(),
                color: Colors.orange,
              );
            },
          ),
          const SizedBox(height: 12),
          StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('users')
                .where('isBlocked', isEqualTo: true)
                .snapshots(),
            builder: (context, snapshot) {
              final count = snapshot.data?.docs.length ?? 0;
              return _StatCard(
                icon: Icons.block,
                title: "Blocked Users",
                value: count.toString(),
                color: Colors.red,
              );
            },
          ),
          const SizedBox(height: 12),
          StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('courses')
                .where('isFree', isEqualTo: true)
                .snapshots(),
            builder: (context, snapshot) {
              final count = snapshot.data?.docs.length ?? 0;
              return _StatCard(
                icon: Icons.card_giftcard,
                title: "Free Courses",
                value: count.toString(),
                color: Colors.green,
              );
            },
          ),
          const SizedBox(height: 12),
          StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('courses')
                .where('isFree', isEqualTo: false)
                .snapshots(),
            builder: (context, snapshot) {
              final count = snapshot.data?.docs.length ?? 0;
              return _StatCard(
                icon: Icons.monetization_on,
                title: "Paid Courses",
                value: count.toString(),
                color: Colors.teal,
              );
            },
          ),
        ],
      ),
    );
  }
}

// ─── Stat Card ─────────────────────────────────────────────
class _StatCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final Color color;

  const _StatCard({
    required this.icon,
    required this.title,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 28),
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(color: Colors.grey, fontSize: 14),
              ),
              Text(
                value,
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
