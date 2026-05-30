import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/course_model.dart';
import '../../models/slider_model.dart';

class ManageSliderScreen extends StatefulWidget {
  const ManageSliderScreen({super.key});

  @override
  State<ManageSliderScreen> createState() => _ManageSliderScreenState();
}

class _ManageSliderScreenState extends State<ManageSliderScreen> {
  final _formKey = GlobalKey<FormState>();
  final _imageUrlController = TextEditingController();
  String? _selectedCourseId;
  bool _isSaving = false;
  String? _editingSliderId;

  List<CourseModel> _courses = [];
  bool _isLoadingCourses = true;

  @override
  void initState() {
    super.initState();
    _loadCourses();
    _imageUrlController.addListener(() {
      setState(() {});
    });
  }

  Future<void> _loadCourses() async {
    try {
      final snapshot =
          await FirebaseFirestore.instance.collection('courses').get();
      final courses = snapshot.docs
          .map((doc) => CourseModel.fromMap(doc.data(), doc.id))
          .toList();
      setState(() {
        _courses = courses;
        _isLoadingCourses = false;
      });
    } catch (e) {
      setState(() {
        _isLoadingCourses = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to load courses: $e')),
      );
    }
  }

  Future<void> _saveOrUpdateSlider() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isSaving = true;
      });

      final sliderData = {
        'courseId': _selectedCourseId,
        'imageUrl': _imageUrlController.text.trim(),
        'createdAt': Timestamp.now(),
      };

      try {
        if (_editingSliderId == null) {
          await FirebaseFirestore.instance.collection('slider').add(sliderData);
        } else {
          await FirebaseFirestore.instance
              .collection('slider')
              .doc(_editingSliderId)
              .update(sliderData);
        }

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Slider ${_editingSliderId == null ? 'saved' : 'updated'} successfully!'),
              backgroundColor: Colors.green,
            ),
          );
          _clearForm();
        }
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to save slider: $e')),
        );
      } finally {
        if (mounted) {
          setState(() {
            _isSaving = false;
          });
        }
      }
    }
  }

  void _clearForm() {
    _formKey.currentState!.reset();
    _imageUrlController.clear();
    setState(() {
      _selectedCourseId = null;
      _editingSliderId = null;
    });
  }

  void _startEdit(SliderModel slider) {
    setState(() {
      _editingSliderId = slider.id;
      _imageUrlController.text = slider.imageUrl;
      _selectedCourseId = slider.courseId;
    });
  }

  Future<void> _deleteSlider(String sliderId) async {
    try {
      await FirebaseFirestore.instance.collection('slider').doc(sliderId).delete();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Slider deleted successfully!'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to delete slider: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_editingSliderId == null ? 'Add Slider' : 'Edit Slider'),
        backgroundColor: const Color(0xFF6C63FF),
        actions: [
          if (_editingSliderId != null)
            IconButton(
              icon: const Icon(Icons.cancel),
              onPressed: _clearForm,
            )
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (_imageUrlController.text.isNotEmpty)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.network(
                        _imageUrlController.text,
                        width: double.infinity,
                        height: 180,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            height: 180,
                            decoration: BoxDecoration(
                              color: Colors.grey.shade200,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Center(
                              child: Text(
                                "Invalid Image URL",
                                style: TextStyle(color: Colors.red),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _imageUrlController,
                    decoration: const InputDecoration(
                      labelText: 'Image URL',
                      hintText: 'Enter 16:9 image URL here',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.link),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter an image URL';
                      }
                      if (!Uri.parse(value).isAbsolute) {
                        return 'Please enter a valid URL';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 24),
                  _isLoadingCourses
                      ? const Center(child: CircularProgressIndicator())
                      : DropdownButtonFormField<String>(
                          initialValue: _selectedCourseId,
                          decoration: const InputDecoration(
                            labelText: 'Select Course',
                            border: OutlineInputBorder(),
                            prefixIcon: Icon(Icons.book_online),
                          ),
                          hint: const Text('Which course to open?'),
                          items: _courses.map((course) {
                            return DropdownMenuItem(
                              value: course.id,
                              child: Text(course.title),
                            );
                          }).toList(),
                          onChanged: (value) {
                            setState(() {
                              _selectedCourseId = value;
                            });
                          },
                          validator: (value) {
                            if (value == null) {
                              return 'Please select a course';
                            }
                            return null;
                          },
                        ),
                  const SizedBox(height: 32),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: _isSaving
                        ? const Center(child: CircularProgressIndicator())
                        : ElevatedButton.icon(
                            onPressed: _saveOrUpdateSlider,
                            icon: Icon(_editingSliderId == null ? Icons.save : Icons.edit, color: Colors.white),
                            label: Text(
                              _editingSliderId == null ? 'Save Slider' : 'Update Slider',
                              style: const TextStyle(color: Colors.white, fontSize: 16),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF6C63FF),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                  ),
                ],
              ),
            ),
          ),
          const Divider(thickness: 2),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance.collection('slider').orderBy('createdAt', descending: true).snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(child: Text('No sliders found.'));
                }

                final sliders = snapshot.data!.docs.map((doc) {
                  return SliderModel.fromMap(doc.data() as Map<String, dynamic>, doc.id);
                }).toList();

                return ListView.builder(
                  itemCount: sliders.length,
                  itemBuilder: (context, index) {
                    final slider = sliders[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      child: ListTile(
                        leading: ClipRRect(
                          borderRadius: BorderRadius.circular(8.0),
                          child: Image.network(
                            slider.imageUrl,
                            width: 100,
                            height: 100,
                            fit: BoxFit.cover,
                          ),
                        ),
                        title: Text('Slider ${index + 1}'),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit, color: Colors.blue),
                              onPressed: () => _startEdit(slider),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () => _deleteSlider(slider.id),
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
      ),
    );
  }
}
