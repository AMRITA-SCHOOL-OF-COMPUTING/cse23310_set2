// edittask.dart

import 'package:cloud_firestore/cloud_firestore.dart';
// FIX: Corrected the import path for Flutter's material library
import 'package:flutter/material.dart';

// CHANGED: Renamed and now accepts a DocumentSnapshot
class EditTaskScreen extends StatefulWidget {
  // NEW: Constructor to receive the task document from the main screen
  const EditTaskScreen({super.key, required this.documentSnapshot});
  final DocumentSnapshot documentSnapshot;

  @override
  State<EditTaskScreen> createState() => _EditTaskScreenState();
}

class _EditTaskScreenState extends State<EditTaskScreen> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();

  // NEW: Reference to the tasks collection
  final CollectionReference tasks =
      FirebaseFirestore.instance.collection('tasks');

  // NEW: Function to update the task
  Future<void> _updateTask() async {
    final String title = _titleController.text;
    final String description = _descriptionController.text;
    if (title.isNotEmpty && description.isNotEmpty) {
      await tasks.doc(widget.documentSnapshot.id).update({
        "title": title,
        "description": description,
      });
      if (mounted) {
        Navigator.pop(context);
      }
    }
  }

  // NEW: Function to delete the task
  Future<void> _deleteTask() async {
    await tasks.doc(widget.documentSnapshot.id).delete();
    if (mounted) {
      Navigator.pop(context);
    }
  }


  @override
  void initState() {
    super.initState();
    // NEW: Pre-fill the text fields with the existing task data
    _titleController.text = widget.documentSnapshot['title'];
    _descriptionController.text = widget.documentSnapshot['description'];
  }

  @override
  Widget build(BuildContext context) {
    // CHANGED: Wrapped in a Scaffold for better layout
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Task'),
        // NEW: Added a delete button
        actions: [
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: _deleteTask,
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(
                border: UnderlineInputBorder(),
                labelText: 'Edit your task title', // Changed label
              ),
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _descriptionController,
              decoration: const InputDecoration(
                border: UnderlineInputBorder(),
                labelText: 'Edit Description',
              ),
            ),
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: _updateTask,
              child: const Text("Update Task"),
            ),
          ],
        ),
      ),
    );
  }
}