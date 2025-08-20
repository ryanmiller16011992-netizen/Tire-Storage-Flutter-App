import 'package:flutter/material.dart';

Future<bool> showCustomRetryDialog({
  required BuildContext context,
  required String title,
  required String message,
}) async {
  // Show the dialog and wait for the user's response
  final bool? result = await showDialog<bool>(
    context: context,
    barrierDismissible: false,  // Prevents dismissing by tapping outside the dialog
    builder: (BuildContext context) {
      return AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: <Widget>[
          TextButton(
            child: Text('Cancel'),
            onPressed: () {
              Navigator.of(context).pop(false);  // Return false if cancel is pressed
            },
          ),
          TextButton(
            child: Text('Retry'),
            onPressed: () {
              Navigator.of(context).pop(true);  // Return true if retry is pressed
            },
          ),
        ],
      );
    },
  );

  // Ensure the result is returned as a boolean value, defaulting to false if null
  return result ?? false;
}
