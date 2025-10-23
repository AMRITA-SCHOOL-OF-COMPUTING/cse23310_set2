// taskscreen.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

// CHANGED: Renamed to follow Dart conventions
class TaskScreen extends StatefulWidget {
  const TaskScreen({super.key});

  @override
  State<TaskScreen> createState() => _TaskScreenState();
}

class _TaskScreenState extends State<TaskScreen> {
  // NEW: Controllers to get text from TextFormFields
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  DateTime? _selectedDate;

  // NEW: Reference to the tasks collection
  final CollectionReference tasks =
      FirebaseFirestore.instance.collection('tasks');

  // NEW: Function to show the date picker
  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
        context: context,
        initialDate: _selectedDate ?? DateTime.now(),
        firstDate: DateTime(2000),
        lastDate: DateTime(2101));
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  // NEW: Function to save the task to Firestore
  Future<void> _saveTask() async {
    final String title = _titleController.text;
    final String description = _descriptionController.text;
    if (title.isNotEmpty && description.isNotEmpty && _selectedDate != null) {
      await tasks.add({
        "title": title,
        "description": description,
        "dueDate": Timestamp.fromDate(_selectedDate!)
      });
      // Go back to the previous screen after saving
      if (mounted) {
        Navigator.pop(context);
      }
    } else {
      // Show an error if fields are empty
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please fill all fields and select a date.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    // CHANGED: Wrapped in a Scaffold for better layout
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add a New Task'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextFormField(
              controller: _titleController, // Use controller
              decoration: const InputDecoration(
                border: UnderlineInputBorder(),
                labelText: 'Enter your task title', // Changed label
              ),
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _descriptionController, // Use controller
              decoration: const InputDecoration(
                border: UnderlineInputBorder(),
                labelText: 'Description',
              ),
            ),
            const SizedBox(height: 20),
            // CHANGED: Replaced full calendar with a button to open date picker
            Row(
              children: [
                Expanded(
                  child: Text(
                    _selectedDate == null
                        ? 'No date chosen!'
                        : 'Due Date: ${_selectedDate!.day}/${_selectedDate!.month}/${_selectedDate!.year}',
                  ),
                ),
                TextButton(
                  onPressed: () => _selectDate(context),
                  child: const Text('Choose Date'),
                ),
              ],
            ),
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: _saveTask, // Call save function
              child: const Text("Save Task"),
            )
          ],
        ),
      ),
    );
  }
}