class Validators {
  static String? email(String? value) {
    if (value == null || value.isEmpty) return 'Email tidak boleh kosong';
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(value)) return 'Format email tidak valid';
    return null;
  }

  static String? password(String? value) {
    if (value == null || value.isEmpty) return 'Password tidak boleh kosong';
    if (value.length < 6) return 'Password minimal 6 karakter';
    return null;
  }

  static String? required(String? value, [String field = 'Field']) {
    if (value == null || value.trim().isEmpty) return '$field tidak boleh kosong';
    return null;
  }

  static String? phone(String? value) {
    if (value == null || value.isEmpty) return 'No. HP tidak boleh kosong';
    if (value.length < 10) return 'No. HP minimal 10 digit';
    return null;
  }

  static String? numeric(String? value, [String field = 'Field']) {
    if (value == null || value.isEmpty) return '$field tidak boleh kosong';
    if (int.tryParse(value) == null) return '$field harus berupa angka';
    return null;
  }
}
