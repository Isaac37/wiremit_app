import 'dart:typed_data';

import 'package:file_selector/file_selector.dart';

/// Lets the customer upload a JPG, PNG or PDF instead of taking a photo.
/// Returns null if they cancel.
Future<(String name, Uint8List bytes)?> pickDocument() async {
  const types = XTypeGroup(
    label: 'Photo or PDF',
    extensions: ['jpg', 'jpeg', 'png', 'pdf'],
    mimeTypes: ['image/jpeg', 'image/png', 'application/pdf'],
    uniformTypeIdentifiers: ['public.jpeg', 'public.png', 'com.adobe.pdf'],
  );
  final file = await openFile(acceptedTypeGroups: const [types]);
  if (file == null) return null;
  return (file.name, await file.readAsBytes());
}
