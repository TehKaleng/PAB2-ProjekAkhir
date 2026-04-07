import 'package:encrypt/encrypt.dart';

class CryptoHelper {

  static final Key key = Key.fromUtf8('1234567890123456');
  static final IV iv = IV.fromUtf8('1234567890123456');

  static final Encrypter encrypter = Encrypter(
    AES(
      key,
      mode: AESMode.cbc, 
    ),
  );

  static String encrypt(String text) {
    return encrypter.encrypt(text, iv: iv).base64;
  }

  static String decrypt(String encryptedText) {
    return encrypter.decrypt64(encryptedText, iv: iv);
  }
}
