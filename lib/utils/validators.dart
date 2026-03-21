class Validators {
  static bool isEmail(String value) {
    final regex = RegExp(r'^[\\w\\.-]+@[\\w\\.-]+\\.[a-zA-Z]{2,}$');
    return regex.hasMatch(value.trim());
  }

  static bool isPhone(String value) {
    final regex = RegExp(r'^\\+?[0-9]{7,15}$');
    return regex.hasMatch(value.trim());
  }

  static String? requiredField(String? value, {String message = 'Required'}) {
    if (value == null || value.trim().isEmpty) return message;
    return null;
  }

  static String? minLength(String? value, int length,
      {String? message}) {
    if (value == null || value.length < length) {
      return message ?? 'Min length is $length';
    }
    return null;
  }
}

