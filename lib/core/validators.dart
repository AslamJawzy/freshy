/// Form validation used in Login, Register and Order screens.
/// Each function returns an error message, or null when the value is OK.
class Validators {
  Validators._();

  static String? name(String? value) {
    if (value == null || value.trim().isEmpty) return 'Please enter your name';
    if (value.trim().length < 3) return 'Name must have at least 3 letters';
    return null;
  }

  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) return 'Please enter your email';
    final emailPattern = RegExp(r'^[\w.+-]+@[\w-]+\.[\w.]+$');
    if (!emailPattern.hasMatch(value.trim())) {
      return 'Please enter a valid email';
    }
    return null;
  }

  static String? password(String? value) {
    if (value == null || value.isEmpty) return 'Please enter your password';
    if (value.length < 6) return 'Password must have at least 6 characters';
    return null;
  }

  static String? juiceName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter the juice name';
    }
    return null;
  }

  static String? price(String? value) {
    if (value == null || value.trim().isEmpty) return 'Please enter the price';
    final number = double.tryParse(value.trim());
    if (number == null || number <= 0) return 'Please enter a valid price';
    return null;
  }

  static String? note(String? value) {
    if (value != null && value.length > 100) {
      return 'Note can have maximum 100 characters';
    }
    return null;
  }
}
