class Validators {
  Validators._();

  static String? required(String? value, {String field = 'This field'}) {
    if (value == null || value.trim().isEmpty) {
      return '$field is required';
    }
    return null;
  }

  static String? caseNumber(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Case number is required';
    }
    if (value.trim().length < 4) {
      return 'Case number looks too short';
    }
    return null;
  }
}
