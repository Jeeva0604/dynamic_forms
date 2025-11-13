import 'package:flutter/material.dart';
import 'field_definition.dart';

typedef OnFormSubmitted = void Function(Map<String, dynamic> values);

class DynamicForm extends StatefulWidget {
  /// fields can be provided as List<FieldDefinition> or List<Map<String,dynamic>>
  final List<dynamic> fields;
  final OnFormSubmitted? onSubmit;
  final Map<String, String Function(dynamic value)>? fieldValidators;
  final Widget? submitButton;

  const DynamicForm({
    Key? key,
    required this.fields,
    this.onSubmit,
    this.fieldValidators,
    this.submitButton,
  }) : super(key: key);

  @override
  State<DynamicForm> createState() => _DynamicFormState();
}

class _DynamicFormState extends State<DynamicForm> {
  final _formKey = GlobalKey<FormState>();
  late final List<FieldDefinition> _fields;
  final Map<String, TextEditingController> _controllers = {};
  final Map<String, bool> _checkboxValues = {};

  @override
  void initState() {
    super.initState();
    _fields = widget.fields.map<FieldDefinition>((f) {
      if (f is FieldDefinition) return f;
      if (f is Map<String, dynamic>) return FieldDefinition.fromMap(f);
      throw ArgumentError('fields must be FieldDefinition or Map');
    }).toList();

    for (final f in _fields) {
      if (f.type == FieldType.checkbox) {
        _checkboxValues[f.name] = (f.initialValue == true);
      } else {
        final initial = f.initialValue?.toString() ?? '';
        _controllers[f.name] = TextEditingController(text: initial);
      }
    }
  }

  @override
  void dispose() {
    for (final c in _controllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  String? _validate(FieldDefinition f, String? value) {
    if ((value == null || value.isEmpty) && f.required) {
      return '\${f.label ?? f.name} is required';
    }
    if (widget.fieldValidators != null &&
        widget.fieldValidators!.containsKey(f.name)) {
      final validator = widget.fieldValidators![f.name]!;
      final res = validator(value);
      if (res.isNotEmpty) return res;
    }
    if (f.type == FieldType.number && value != null && value.isNotEmpty) {
      final n = num.tryParse(value);
      if (n == null) return '\${f.label ?? f.name} must be a number';
    }
    return null;
  }

  Widget _buildField(FieldDefinition f) {
    switch (f.type) {
      case FieldType.text:
      case FieldType.number:
        return TextFormField(
          controller: _controllers[f.name],
          keyboardType:
              f.type == FieldType.number ? TextInputType.number : null,
          decoration: InputDecoration(
            labelText: f.label,
            hintText: f.hint,
          ),
          validator: (v) => _validate(f, v),
        );

      case FieldType.textarea:
        return TextFormField(
          controller: _controllers[f.name],
          keyboardType: TextInputType.multiline,
          maxLines: 5,
          decoration: InputDecoration(
            labelText: f.label,
            hintText: f.hint,
          ),
          validator: (v) => _validate(f, v),
        );

      case FieldType.dropdown:
        final opts = f.options ?? [];
        String? current = _controllers[f.name]?.text;
        return FormField<String>(
          initialValue: current?.isEmpty == true ? null : current,
          validator: (v) => _validate(f, v),
          builder: (state) {
            return InputDecorator(
              decoration: InputDecoration(
                labelText: f.label,
                errorText: state.errorText,
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: state.value,
                  isDense: true,
                  isExpanded: true,
                  onChanged: (val) {
                    state.didChange(val);
                    _controllers[f.name]?.text = val ?? '';
                  },
                  items: opts
                      .map((o) => DropdownMenuItem(value: o, child: Text(o)))
                      .toList(),
                ),
              ),
            );
          },
        );

      case FieldType.checkbox:
        return CheckboxListTile(
          value: _checkboxValues[f.name] ?? false,
          title: Text(f.label ?? f.name),
          onChanged: (v) {
            setState(() {
              _checkboxValues[f.name] = v ?? false;
            });
          },
        );
    }
  }

  void _handleSubmit() {
    final ok = _formKey.currentState?.validate() ?? true;
    if (!ok) return;

    final Map<String, dynamic> out = {};
    for (final f in _fields) {
      if (f.type == FieldType.checkbox) {
        out[f.name] = _checkboxValues[f.name] ?? false;
      } else {
        out[f.name] = _controllers[f.name]?.text;
        if (f.type == FieldType.number) {
          final txt = _controllers[f.name]?.text;
          out[f.name] = (txt == null || txt.isEmpty) ? null : num.tryParse(txt);
        }
      }
    }

    if (widget.onSubmit != null) widget.onSubmit!(out);
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ..._fields.map((f) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: _buildField(f),
              )),
          const SizedBox(height: 12),
          widget.submitButton ??
              ElevatedButton(
                onPressed: _handleSubmit,
                child: const Text('Submit'),
              ),
        ],
      ),
    );
  }
}
