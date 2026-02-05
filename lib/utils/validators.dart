// File: `lib/utils/validators.dart`

bool isValidUsername(String input) {
  final regex = RegExp(r'^[a-zA-Z0-9]{4,20}$');
  return regex.hasMatch(input);
}

bool isThaiId(String input) {
  return RegExp(r'^[0-9]{13}$').hasMatch(input);
}

bool? validateUserOrThaiId(String input) {
  if (isThaiId(input)) {
    return true; // valid
  }

  if (isValidUsername(input)) {
    return true; // valid
  }

  return false;
}
