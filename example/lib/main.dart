import 'package:flutter/material.dart';
// import the package as if published; in local usage use path: in pubspec
import 'package:dynamic_forms/dynamic_forms.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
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
        'name': 'email',
        'type': 'text',
        'label': 'Full email',
        'required': false,
        'hint': 'Enter your email',
      },
      {'name': 'age', 'type': 'number', 'label': 'Age', 'hint': 'Your age'},
      {'name': 'bio', 'type': 'textarea', 'label': 'Short bio'},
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
      },
    ];

    return MaterialApp(
      title: 'Dynamic Forms Example',
      localizationsDelegates: const [
        DefaultMaterialLocalizations.delegate,
        DefaultWidgetsLocalizations.delegate,
      ],
      home: Scaffold(
        appBar: AppBar(title: const Text('Dynamic Forms Example')),
        body: Builder(
          builder: (context) {
            return Padding(
              padding: const EdgeInsets.all(16.0),
              child: SingleChildScrollView(
                child: DynamicForm(
                  fields: fields,
                  onSubmit: (values) {
                    showDialog(
                      context: context, // fixed context!
                      builder: (context) => AlertDialog(
                        title: const Text('Form submitted'),
                        content: Text(values.toString()),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.of(context).pop(),
                            child: const Text('OK'),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
