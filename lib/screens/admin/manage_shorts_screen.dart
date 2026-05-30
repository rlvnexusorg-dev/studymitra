import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:studymitra/models/short_model.dart';
import 'package:studymitra/screens/admin/add_shorts_screen.dart';

class ManageShortsScreen extends StatelessWidget {
  const ManageShortsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Shorts'),
        backgroundColor: const Color(0xFF6C63FF),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AddShortScreen()),
              );
            },
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('shorts').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text('No shorts found.'));
          }

          final shorts = snapshot.data!.docs.map((doc) {
            return ShortModel.fromMap(
                doc.data() as Map<String, dynamic>, doc.id);
          }).toList();

          return ListView.builder(
            itemCount: shorts.length,
            itemBuilder: (context, index) {
              final short = shorts[index];
              return ListTile(
                leading: Image.network(short.thumbnailUrl, width: 50, height: 50, fit: BoxFit.cover),
                title: Text(short.title),
                subtitle: Text('Views: ${short.viewCount}'),
                trailing: IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () {
                    FirebaseFirestore.instance
                        .collection('shorts')
                        .doc(short.id)
                        .delete();
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
