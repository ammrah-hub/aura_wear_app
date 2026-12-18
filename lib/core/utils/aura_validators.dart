/// Form validators used across Auth, Checkout, Custom Stitching, and Admin product forms.
class AuraValidators {
  AuraValidators._();

  static String? requiredField(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter $fieldName.';
    }
    return null;
  }

  static String? email(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Please enter your email address.';
    final regex = RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$');
    if (!regex.hasMatch(v)) return 'Please enter a valid email address.';
    return null;
  }

  static String? password(String? value, {int minLength = 6}) {
    final v = value ?? '';
    if (v.isEmpty) return 'Please enter a password.';
    if (v.length < minLength) {
      return 'Password must be at least $minLength characters.';
    }
    return null;
  }

  static String? phone(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Please enter a phone number.';
    final digits = v.replaceAll(RegExp(r'\D'), '');
    if (digits.length < 10) return 'Please enter a valid phone number.';
    return null;
  }

  static String? positiveNumber(String? value, String fieldName) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Enter $fieldName.';
    final parsed = double.tryParse(v);
    if (parsed == null || parsed <= 0) return 'Enter a valid $fieldName.';
    return null;
  }

  static String? nonNegativeInt(String? value, String fieldName) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Enter $fieldName.';
    final parsed = int.tryParse(v);
    if (parsed == null || parsed < 0) return 'Enter a valid $fieldName.';
    return null;
  }
}
