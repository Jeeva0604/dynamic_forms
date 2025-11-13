enum FieldType { text, number, dropdown, checkbox, textarea }

class FieldDefinition {
  final String name;
  final FieldType type;
  final String? label;
  final String? hint;
  final bool required;
  final List<String>? options; // for dropdown
  final dynamic initialValue;

  FieldDefinition({
    required this.name,
    required this.type,
    this.label,
    this.hint,
    this.required = false,
    this.options,
    this.initialValue,
  });

  factory FieldDefinition.fromMap(Map<String, dynamic> m) {
    String t = (m['type'] ?? 'text').toString().toLowerCase();
    FieldType parsed;
    switch (t) {
      case 'number':
        parsed = FieldType.number;
        break;
      case 'dropdown':
        parsed = FieldType.dropdown;
        break;
      case 'checkbox':
        parsed = FieldType.checkbox;
        break;
      case 'textarea':
        parsed = FieldType.textarea;
        break;
      default:
        parsed = FieldType.text;
    }

    return FieldDefinition(
      name: m['name'] ?? '',
      type: parsed,
      label: m['label'] ?? m['name'],
      hint: m['hint'],
      required: m['required'] == true,
      options: (m['options'] is List) ? List<String>.from(m['options']) : null,
      initialValue: m['initialValue'],
    );
  }
}
