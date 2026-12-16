import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../../app/services.dart';
import '../../core/validators.dart';
import '../../domain/models.dart';

/// Flow B state shared by document, liveness and review. Photos go straight
/// into encrypted storage; only their ids live here. Abandon = delete all.
class IdentityController extends ChangeNotifier {
  IdentityController(this.s);
  final Services s;

  DocumentType type = DocumentType.passport;
  String? docId, docName, selfieId, error;
  int docSize = 0;
  bool consent = false, submitting = false, submitted = false;

  bool get docIsPdf => docName?.toLowerCase().endsWith('.pdf') ?? false;
  bool get canSubmit =>
      docId != null && selfieId != null && consent && !submitting;

  void setType(DocumentType t) {
    type = t;
    clearDocument(); // a photo of the wrong document is no use
  }

  /// Validates (for uploads) and stores the document encrypted.
  Future<bool> saveDocument(
    Uint8List bytes, {
    String name = 'photo.jpg',
  }) async {
    error = Validate.document(name, bytes.length);
    if (error != null) {
      notifyListeners();
      return false;
    }
    if (docId != null) await s.files.delete(docId!);
    docId = await s.files.save(bytes);
    docName = name;
    docSize = bytes.length;
    notifyListeners();
    return true;
  }

  void clearDocument() {
    if (docId != null) s.files.delete(docId!);
    docId = docName = error = null;
    notifyListeners();
  }

  Future<void> saveSelfie(Uint8List bytes) async {
    if (selfieId != null) await s.files.delete(selfieId!);
    selfieId = await s.files.save(bytes);
    notifyListeners();
  }

  void setConsent(bool v) {
    consent = v;
    notifyListeners();
  }

  Future<bool> submit() async {
    submitting = true;
    notifyListeners();
    await s.identity.submit();
    await s.files.deleteAll(); // sent, so nothing stays on the phone
    submitted = true;
    submitting = false;
    notifyListeners();
    return true;
  }

  @override
  void dispose() {
    if (!submitted) s.files.deleteAll(); // abandoned: delete the photos
    super.dispose();
  }
}
