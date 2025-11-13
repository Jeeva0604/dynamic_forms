import 'package:flutter/material.dart';
// import the package as if published; in local usage use path: in pubspec
import 'package:dynamic_forms/dynamic_forms.dart';

void main() {
  runApp(const ExampleApp());
}

class ExampleApp extends StatelessWidget {
  const ExampleApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final fields = [
      {
        'name': 'fullName',
        'type': 'text',
        'label': 'Full name',
        'required': true,
        'hint': 'Enter your full name',
      },
      {
        'name': 'age',
        'type': 'number',
        'label': 'Age',
        'hint': 'Your age',
      },
      {
        'name': 'bio',
        'type': 'textarea',
        'label': 'Short bio',
      },
      {
        'name': 'role',
        'type': 'dropdown',
        'label': 'Role',
        'options': ['User', 'Admin', 'Guest'],
      },
      {
        'name': 'subscribe',
        'type': 'checkbox',
        'label': 'Subscribe to newsletter',
        'initialValue': true,
      }
    ];

    return MaterialApp(
      title: 'Dynamic Forms Example',
      home: Scaffold(
        appBar: AppBar(title: const Text('Dynamic Forms Example')),
        body: Padding(
          padding: const EdgeInsets.all(16.0),
          child: SingleChildScrollView(
            child: DynamicForm(
              fields: fields,
              onSubmit: (values) {
                showDialog(
                  context: context,
                  builder: (_) => AlertDialog(
                    title: const Text('Form submitted'),
                    content: Text(values.toString()),
                    actions: [
                      TextButton(
                          onPressed: () => Navigator.of(context).pop(),
                          child: const Text('OK'))
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
