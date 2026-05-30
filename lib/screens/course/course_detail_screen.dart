import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/course_model.dart';
import '../course/quiz_screen.dart';
import '../course/video_player_screen.dart';

class CourseDetailScreen extends StatefulWidget {
  final CourseModel course;

  const CourseDetailScreen({super.key, required this.course});

  @override
  State<CourseDetailScreen> createState() => _CourseDetailScreenState();
}

class _CourseDetailScreenState extends State<CourseDetailScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _isEnrolled = false;
  bool _isLoading = false;

  // Brand colors
  static const Color kPrimary = Color(0xFF5B4FE9);
  static const Color kPrimaryLight = Color(0xFFEEECFF);
  static const Color kAccent = Color(0xFFFF6B6B);
  static const Color kSurface = Color(0xFFF8F7FF);
  static const Color kCard = Colors.white;
  static const Color kTextDark = Color(0xFF1A1A2E);
  static const Color kTextMuted = Color(0xFF8A8A9A);

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _checkEnrollment();
  }

  Future<void> _checkEnrollment() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid != null) {
      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .get();
      final enrolledCourses = List<String>.from(
        userDoc.data()?['enrolledCourses'] ?? [],
      );
      if (mounted) {
        setState(() {
          _isEnrolled = enrolledCourses.contains(widget.course.id);
        });
      }
    }
  }

  Future<void> _enrollCourse() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    setState(() => _isLoading = true);

    try {
      await FirebaseFirestore.instance
          .collection('courses')
          .doc(widget.course.id)
          .update({
            'enrolledUsers': FieldValue.arrayUnion([uid]),
          });

      await FirebaseFirestore.instance.collection('users').doc(uid).update({
        'enrolledCourses': FieldValue.arrayUnion([widget.course.id]),
      });

      if (mounted) {
        setState(() => _isEnrolled = true);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Row(
              children: [
                Icon(Icons.check_circle, color: Colors.white, size: 18),
                SizedBox(width: 8),
                Text("Course mein enroll ho gaye! 🎉"),
              ],
            ),
            backgroundColor: const Color(0xFF4CAF50),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            margin: const EdgeInsets.all(16),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text("Kuch galat hua, dobara try karo!"),
            backgroundColor: kAccent,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            margin: const EdgeInsets.all(16),
          ),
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
    return Scaffold(
      backgroundColor: kSurface,
      body: CustomScrollView(
        slivers: [
          // ── Hero App Bar ──────────────────────────────────────────────
          SliverAppBar(
            expandedHeight: 260,
            pinned: true,
            stretch: true,
            backgroundColor: kPrimary,
            elevation: 0,
            leading: Padding(
              padding: const EdgeInsets.all(8.0),
              child: CircleAvatar(
                backgroundColor: Colors.white.withOpacity(0.15),
                child: IconButton(
                  icon: const Icon(
                    Icons.arrow_back_ios_new,
                    color: Colors.white,
                    size: 16,
                  ),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
            ),
            flexibleSpace: FlexibleSpaceBar(
              stretchModes: const [
                StretchMode.zoomBackground,
                StretchMode.fadeTitle,
              ],
              background: Stack(
                fit: StackFit.expand,
                children: [
                  // Thumbnail / Fallback
                  widget.course.thumbnail.isNotEmpty
                      ? Image.network(
                          widget.course.thumbnail,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => _thumbnailFallback(),
                        )
                      : _thumbnailFallback(),

                  // Gradient overlay
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          kPrimary.withOpacity(0.85),
                        ],
                        stops: const [0.4, 1.0],
                      ),
                    ),
                  ),

                  // Enrolled badge
                  if (_isEnrolled)
                    Positioned(
                      top: 60,
                      right: 16,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF4CAF50),
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.green.withOpacity(0.4),
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.verified, color: Colors.white, size: 14),
                            SizedBox(width: 4),
                            Text(
                              "Enrolled",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Course Info Card ──────────────────────────────────
                Container(
                  color: kCard,
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Category badge
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: kPrimaryLight,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          widget.course.category.toUpperCase(),
                          style: const TextStyle(
                            color: kPrimary,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.8,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),

                      // Title
                      Text(
                        widget.course.title,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: kTextDark,
                          height: 1.3,
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Instructor row
                      Row(
                        children: [
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [kPrimary, Color(0xFF9B8EFF)],
                              ),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(
                              Icons.person,
                              size: 18,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                "Instructor",
                                style: TextStyle(
                                  fontSize: 11,
                                  color: kTextMuted,
                                ),
                              ),
                              Text(
                                widget.course.instructorName,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: kTextDark,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),

                      // ── Stats Row ────────────────────────────────────
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: kSurface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFFEAE8FF)),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _statBlock(
                              Icons.people_alt_rounded,
                              "${widget.course.enrolledUsers.length}",
                              "Students",
                              const Color(0xFF5B4FE9),
                            ),
                            _divider(),
                            _statBlock(
                              Icons.star_rounded,
                              "4.5",
                              "Rating",
                              const Color(0xFFFFC107),
                            ),
                            _divider(),
                            _statBlock(
                              Icons.access_time_rounded,
                              "20",
                              "Hours",
                              const Color(0xFF4CAF50),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 4),
                    ],
                  ),
                ),

                const SizedBox(height: 6),

                // ── Tab Bar ───────────────────────────────────────────
                Container(
                  color: kCard,
                  child: TabBar(
                    controller: _tabController,
                    labelColor: kPrimary,
                    unselectedLabelColor: kTextMuted,
                    labelStyle: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                    unselectedLabelStyle: const TextStyle(
                      fontWeight: FontWeight.w500,
                      fontSize: 14,
                    ),
                    indicatorColor: kPrimary,
                    indicatorWeight: 3,
                    indicatorSize: TabBarIndicatorSize.label,
                    tabs: const [
                      Tab(text: "About"),
                      Tab(text: "Lectures"),
                      Tab(text: "Quiz"),
                    ],
                  ),
                ),

                // ── Tab Content ───────────────────────────────────────
                SizedBox(
                  height: 420,
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      _AboutTab(course: widget.course),
                      _LecturesTab(
                        courseId: widget.course.id,
                        isEnrolled: _isEnrolled,
                      ),
                      _QuizTab(
                        courseId: widget.course.id,
                        isEnrolled: _isEnrolled,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 100),
              ],
            ),
          ),
        ],
      ),

      // ── Bottom Enroll Bar ─────────────────────────────────────────────
      bottomNavigationBar: _isEnrolled
          ? null
          : Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              decoration: BoxDecoration(
                color: kCard,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.08),
                    blurRadius: 20,
                    offset: const Offset(0, -4),
                  ),
                ],
              ),
              child: SafeArea(
                child: Row(
                  children: [
                    // Price column
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "PRICE",
                          style: TextStyle(
                            color: kTextMuted,
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.8,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          widget.course.isFree
                              ? "FREE"
                              : "₹${widget.course.price}",
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w900,
                            color: widget.course.isFree
                                ? const Color(0xFF4CAF50)
                                : kPrimary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(width: 16),

                    // Enroll button
                    Expanded(
                      child: GestureDetector(
                        onTap: _isLoading ? null : _enrollCourse,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          height: 52,
                          decoration: BoxDecoration(
                            gradient: _isLoading
                                ? null
                                : const LinearGradient(
                                    colors: [kPrimary, Color(0xFF9B8EFF)],
                                    begin: Alignment.centerLeft,
                                    end: Alignment.centerRight,
                                  ),
                            color: _isLoading ? Colors.grey.shade300 : null,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: _isLoading
                                ? []
                                : [
                                    BoxShadow(
                                      color: kPrimary.withOpacity(0.4),
                                      blurRadius: 16,
                                      offset: const Offset(0, 6),
                                    ),
                                  ],
                          ),
                          child: Center(
                            child: _isLoading
                                ? const SizedBox(
                                    width: 22,
                                    height: 22,
                                    child: CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 2.5,
                                    ),
                                  )
                                : const Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.rocket_launch_rounded,
                                        color: Colors.white,
                                        size: 18,
                                      ),
                                      SizedBox(width: 8),
                                      Text(
                                        "Abhi Enroll Karo",
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w700,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ],
                                  ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _thumbnailFallback() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF5B4FE9), Color(0xFF9B8EFF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: const Center(
        child: Icon(Icons.menu_book_rounded, size: 80, color: Colors.white30),
      ),
    );
  }

  Widget _statBlock(
    IconData icon,
    String value,
    String label,
    Color iconColor,
  ) {
    return Column(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: iconColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: iconColor, size: 18),
        ),
        const SizedBox(height: 6),
        Text(
          value,
          style: const TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 16,
            color: kTextDark,
          ),
        ),
        Text(label, style: const TextStyle(fontSize: 11, color: kTextMuted)),
      ],
    );
  }

  Widget _divider() {
    return Container(width: 1, height: 48, color: const Color(0xFFEAE8FF));
  }
}

// ── About Tab ──────────────────────────────────────────────────────────────────
class _AboutTab extends StatelessWidget {
  final CourseModel course;

  const _AboutTab({required this.course});

  static const Color kPrimary = Color(0xFF5B4FE9);
  static const Color kTextDark = Color(0xFF1A1A2E);
  static const Color kTextMuted = Color(0xFF8A8A9A);

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section header
          Row(
            children: [
              Container(
                width: 4,
                height: 20,
                decoration: BoxDecoration(
                  color: kPrimary,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 10),
              const Text(
                "Course Ke Baare Mein",
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: kTextDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            course.description,
            style: const TextStyle(
              fontSize: 14,
              color: kTextMuted,
              height: 1.8,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Lectures Tab ───────────────────────────────────────────────────────────────
class _LecturesTab extends StatelessWidget {
  final String courseId;
  final bool isEnrolled;

  const _LecturesTab({required this.courseId, required this.isEnrolled});

  static const Color kPrimary = Color(0xFF5B4FE9);
  static const Color kTextDark = Color(0xFF1A1A2E);
  static const Color kTextMuted = Color(0xFF8A8A9A);

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('courses')
          .doc(courseId)
          .collection('lectures')
          .orderBy('order')
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(color: kPrimary),
          );
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return _emptyState(
            Icons.video_library_outlined,
            "Abhi koi lecture nahi hai",
            "Jald hi lectures add kiye jayenge!",
          );
        }

        final lectures = snapshot.data!.docs;

        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
          itemCount: lectures.length,
          itemBuilder: (context, index) {
            final lecture = lectures[index].data() as Map<String, dynamic>;
            final isLocked = !isEnrolled && index > 0;

            return GestureDetector(
              onTap: isLocked
                  ? null
                  : () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => VideoPlayerScreen(
                            courseId: courseId,
                            lectureId: lectures[index].id,
                            videoUrl: lecture['videoUrl'] ?? '',
                            lectureTitle: lecture['title'] ?? '',
                          ),
                        ),
                      );
                    },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isLocked
                        ? const Color(0xFFEEEEEE)
                        : const Color(0xFFEAE8FF),
                  ),
                  boxShadow: isLocked
                      ? []
                      : [
                          BoxShadow(
                            color: kPrimary.withOpacity(0.06),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                ),
                child: Row(
                  children: [
                    // Index / lock icon
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: isLocked
                            ? const Color(0xFFF5F5F5)
                            : const Color(0xFFEEECFF),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: isLocked
                          ? const Icon(
                              Icons.lock_rounded,
                              color: Color(0xFFBDBDBD),
                              size: 20,
                            )
                          : Center(
                              child: Text(
                                "${index + 1}",
                                style: const TextStyle(
                                  color: kPrimary,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                    ),
                    const SizedBox(width: 12),

                    // Info
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            lecture['title'] ?? '',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                              color: isLocked ? kTextMuted : kTextDark,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Row(
                            children: [
                              Icon(
                                Icons.access_time_rounded,
                                size: 12,
                                color: kTextMuted.withOpacity(0.8),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                lecture['duration'] ?? '',
                                style: const TextStyle(
                                  color: kTextMuted,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    // Play icon
                    if (!isLocked)
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: const Color(0xFFEEECFF),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          Icons.play_arrow_rounded,
                          color: kPrimary,
                          size: 20,
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}

// ── Quiz Tab ───────────────────────────────────────────────────────────────────
class _QuizTab extends StatelessWidget {
  final String courseId;
  final bool isEnrolled;

  const _QuizTab({required this.courseId, required this.isEnrolled});

  static const Color kPrimary = Color(0xFF5B4FE9);
  static const Color kTextDark = Color(0xFF1A1A2E);
  static const Color kTextMuted = Color(0xFF8A8A9A);

  @override
  Widget build(BuildContext context) {
    if (!isEnrolled) {
      return _emptyState(
        Icons.lock_rounded,
        "Quiz Locked Hai",
        "Quiz ke liye pehle enroll karo!",
      );
    }

    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('courses')
          .doc(courseId)
          .collection('quizzes')
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(color: kPrimary),
          );
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return _emptyState(
            Icons.quiz_outlined,
            "Abhi koi quiz nahi hai",
            "Jald hi quizzes add kiye jayenge!",
          );
        }

        final quizzes = snapshot.data!.docs;

        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
          itemCount: quizzes.length,
          itemBuilder: (context, index) {
            final quiz = quizzes[index].data() as Map<String, dynamic>;

            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: const Color(0xFFEAE8FF)),
                boxShadow: [
                  BoxShadow(
                    color: kPrimary.withOpacity(0.06),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  // Quiz icon block
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF5B4FE9), Color(0xFF9B8EFF)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.quiz_rounded,
                      color: Colors.white,
                      size: 26,
                    ),
                  ),
                  const SizedBox(width: 14),

                  // Info
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          quiz['title'] ?? '',
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                            color: kTextDark,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(
                              Icons.help_outline_rounded,
                              size: 13,
                              color: kTextMuted,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              "${quiz['questionCount'] ?? 0} Questions",
                              style: const TextStyle(
                                color: kTextMuted,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // Start button
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => QuizScreen(
                            courseId: courseId,
                            quizId: quizzes[index].id,
                            quizTitle: quiz['title'] ?? 'Quiz',
                          ),
                        ),
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF5B4FE9), Color(0xFF9B8EFF)],
                        ),
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: kPrimary.withOpacity(0.35),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: const Text(
                        "Start",
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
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
}

// ── Shared empty state helper ──────────────────────────────────────────────────
Widget _emptyState(IconData icon, String title, String subtitle) {
  return Center(
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            color: const Color(0xFFEEECFF),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Icon(icon, size: 38, color: const Color(0xFF5B4FE9)),
        ),
        const SizedBox(height: 16),
        Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: Color(0xFF1A1A2E),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          subtitle,
          style: const TextStyle(color: Color(0xFF8A8A9A), fontSize: 13),
        ),
      ],
    ),
  );
}
