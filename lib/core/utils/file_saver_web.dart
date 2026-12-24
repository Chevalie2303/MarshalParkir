import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'dart:typed_data';

/// Memicu unduhan berkas di browser melalui Blob + `<a download>` tanpa dependensi tambahan.
Future<String> saveBytesPlatform({
  required Uint8List bytes,
  required String fileName,
  required String mimeType,
}) async {
  final blobCtor = globalContext.getProperty<JSFunction>('Blob'.toJS);
  final blobParts = <JSAny>[bytes.toJS].toJS;
  final blobOpts = <String, Object?>{'type': mimeType}.jsify();
  final blob = blobCtor.callAsConstructor<JSObject>(blobParts, blobOpts);

  final urlObj = globalContext.getProperty<JSObject>('URL'.toJS);
  final objectUrl =
      urlObj.callMethod<JSString>('createObjectURL'.toJS, blob);

  final document = globalContext.getProperty<JSObject>('document'.toJS);
  final anchor = document.callMethod<JSObject>('createElement'.toJS, 'a'.toJS);
  anchor.setProperty('href'.toJS, objectUrl);
  anchor.setProperty('download'.toJS, fileName.toJS);
  anchor.callMethod<JSAny?>('click'.toJS);
  urlObj.callMethod<JSAny?>('revokeObjectURL'.toJS, objectUrl);

  return fileName;
}
