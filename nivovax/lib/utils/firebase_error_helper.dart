/// Firebase Auth hata kodlarını kullanıcı dostu Türkçe mesajlara çevirir.
String getFirebaseErrorMessage(String? code) {
  switch (code) {
    case 'user-not-found':
      return 'Bu e-posta ile kayıtlı bir hesap bulunamadı.';
    case 'wrong-password':
      return 'Şifreniz yanlış. Lütfen tekrar deneyin.';
    case 'invalid-email':
      return 'Geçersiz e-posta adresi formatı.';
    case 'email-already-in-use':
      return 'Bu e-posta adresi zaten kullanımda.';
    case 'weak-password':
      return 'Şifreniz çok zayıf. En az 6 karakter kullanın.';
    case 'user-disabled':
      return 'Bu hesap devre dışı bırakılmış.';
    case 'too-many-requests':
      return 'Çok fazla başarısız deneme. Lütfen biraz bekleyin.';
    case 'network-request-failed':
      return 'İnternet bağlantınız yok. Lütfen kontrol edin.';
    case 'operation-not-allowed':
      return 'Bu işlem şu an kullanılamıyor.';
    case 'requires-recent-login':
      return 'Güvenlik için tekrar giriş yapmanız gerekiyor.';
    case 'account-exists-with-different-credential':
      return 'Bu e-posta farklı bir giriş yöntemiyle kullanılıyor.';
    case 'invalid-credential':
      return 'E-posta veya şifreniz hatalı. Lütfen kontrol edin.';
    default:
      return 'Bir hata oluştu. Lütfen tekrar deneyin.';
  }
}
