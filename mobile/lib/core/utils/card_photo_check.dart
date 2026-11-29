import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

/// Reduces text to what survives a camera reading: letters and digits only,
/// with the pairs text recognition commonly confuses treated as equal.
String _readable(String v) => v
    .toUpperCase()
    .replaceAll(RegExp(r'[^A-Z0-9]'), '')
    .replaceAll(RegExp('[OQ]'), '0')
    .replaceAll(RegExp('[IL]'), '1')
    .replaceAll('S', '5')
    .replaceAll('B', '8')
    .replaceAll('Z', '2');

/// True when the text read from a photo contains this registration number,
/// i.e. the photo shows this student's card.
bool textShowsRegistration(String photoText, String registrationNumber) {
  final wanted = _readable(registrationNumber);
  return wanted.isNotEmpty && _readable(photoText).contains(wanted);
}

/// Reads the text in the photo at a file path.
typedef PhotoTextReader = Future<String> Function(String path);

/// Text recognition runs on the phone itself (free, nothing is uploaded).
/// Null where it is not available (web, desktop): no photo can be checked there.
final photoTextReaderProvider = Provider<PhotoTextReader?>((ref) {
  final onPhone = !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS);
  if (!onPhone) return null;
  return (path) async {
    final recognizer = TextRecognizer(script: TextRecognitionScript.latin);
    try {
      return (await recognizer.processImage(InputImage.fromFilePath(path))).text;
    } finally {
      await recognizer.close();
    }
  };
});
