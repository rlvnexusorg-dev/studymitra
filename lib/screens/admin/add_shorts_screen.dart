import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:studymitra/models/short_model.dart';

class AddShortScreen extends StatefulWidget {
  const AddShortScreen({super.key});

  @override
  State<AddShortScreen> createState() => _AddShortScreenState();
}

class _AddShortScreenState extends State<AddShortScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _videoUrlController = TextEditingController();
  final _thumbnailUrlController = TextEditingController();
  File? _thumbnailFile;
  final picker = ImagePicker();

  Future<void> _pickThumbnail() async {
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    setState(() {
      if (pickedFile != null) {
        _thumbnailFile = File(pickedFile.path);
        _thumbnailUrlController.clear();
      }
    });
  }

  Future<String> _uploadFile(File file, String path) async {
    final ref = FirebaseStorage.instance.ref().child(path);
    final uploadTask = ref.putFile(file);
    final snapshot = await uploadTask;
    return await snapshot.ref.getDownloadURL();
  }

  Future<void> _addShort() async {
    if (_formKey.currentState!.validate()) {
      try {
        String thumbnailUrl;
        if (_thumbnailFile != null) {
          thumbnailUrl = await _uploadFile(_thumbnailFile!,
              'shorts_thumbnails/${DateTime.now().millisecondsSinceEpoch}.png');
        } else {
          thumbnailUrl = _thumbnailUrlController.text;
        }

        final newShort = ShortModel(
          id: '', // Firestore will generate the ID
          title: _titleController.text,
          videoUrl: _videoUrlController.text,
          thumbnailUrl: thumbnailUrl,
          viewCount: 0,
          createdAt: Timestamp.now(),
        );

        await FirebaseFirestore.instance.collection('shorts').add(newShort.toMap());

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Short added successfully!')),
          );
          Navigator.pop(context);
        }
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to add short: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Short'),
        backgroundColor: const Color(0xFF6C63FF),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(labelText: 'Title'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a title';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _videoUrlController,
                decoration: const InputDecoration(labelText: 'Video URL'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a video URL';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _thumbnailUrlController,
                decoration: const InputDecoration(labelText: 'Thumbnail URL'),
                validator: (value) {
                  if ((value == null || value.isEmpty) && _thumbnailFile == null) {
                    return 'Please enter a thumbnail URL or pick an image';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              _thumbnailFile == null
                  ? ElevatedButton.icon(
                      onPressed: _pickThumbnail,
                      icon: const Icon(Icons.image),
                      label: const Text('Pick Thumbnail'),
                    )
                  : Image.file(_thumbnailFile!,
                      height: 150, width: double.infinity, fit: BoxFit.cover),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _addShort,
                child: const Text('Add Short'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
