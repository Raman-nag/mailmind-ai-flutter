import 'package:flutter/material.dart';

class AddMemoryDialog
    extends StatefulWidget {
  const AddMemoryDialog({
    super.key,
  });

  @override
  State<AddMemoryDialog>
      createState() =>
          _AddMemoryDialogState();
}

class _AddMemoryDialogState
    extends State<AddMemoryDialog> {
  final controller =
      TextEditingController();

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text(
        'Add Memory',
      ),
      content: TextField(
        controller: controller,
        decoration:
            const InputDecoration(
          hintText:
              'Example: I prefer concise replies',
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.pop(
              context,
            );
          },
          child: const Text(
            'Cancel',
          ),
        ),
        ElevatedButton(
          onPressed: () {
            Navigator.pop(
              context,
              controller.text.trim(),
            );
          },
          child: const Text(
            'Save',
          ),
        ),
      ],
    );
  }
}