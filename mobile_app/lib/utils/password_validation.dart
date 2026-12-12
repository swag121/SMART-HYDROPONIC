/// Aturan kata sandi disamakan dengan backend Laravel: `required|min:8`.
const int minPasswordLength = 8;

/// Dipakai halaman daftar dan dialog ubah kata sandi.
String? validateNewPassword(String? value) {
  if (value == null || value.length < minPasswordLength) {
    return 'Kata sandi minimal $minPasswordLength karakter';
  }
  return null;
}

String? validatePasswordConfirmation(String password, String confirmation) {
  if (confirmation != password) {
    return 'Konfirmasi kata sandi tidak sama';
  }
  return null;
}
