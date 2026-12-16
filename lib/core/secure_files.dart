import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:cryptography/cryptography.dart';
import 'package:flutter/foundation.dart';

import 'storage.dart';

/// Photos encrypted at rest (AES-GCM) in a private temp folder.
/// The key lives in the keystore, so the files are useless on their own.
class SecureFiles {
  SecureFiles(this._store);

  final Store _store;
  final _algo = AesGcm.with256bits();
  SecretKey? _key;

  Future<SecretKey> _secret() async {
    if (_key != null) return _key!;
    final saved = await _store.read(Keys.fileKey);
    if (saved != null) return _key = SecretKey(base64Decode(saved));
    final key = await _algo.newSecretKey();
    await _store.write(Keys.fileKey, base64Encode(await key.extractBytes()));
    return _key = key;
  }

  Future<Directory> _dir() async {
    final d = Directory('${Directory.systemTemp.path}/secure_files');
    if (!await d.exists()) await d.create(recursive: true);
    return d;
  }

  Future<File> _file(String id) async => File('${(await _dir()).path}/$id');

  /// Encrypts [bytes] to disk and returns its id.
  Future<String> save(Uint8List bytes) async {
    final box = await _algo.encrypt(bytes, secretKey: await _secret());
    final id = List.generate(
      16,
      (_) => Random.secure().nextInt(256),
    ).map((b) => b.toRadixString(16).padLeft(2, '0')).join();
    await (await _file(id)).writeAsBytes(box.concatenation(), flush: true);
    return id;
  }

  Future<Uint8List> read(String id) async {
    final data = await (await _file(id)).readAsBytes();
    final box = SecretBox.fromConcatenation(
      data,
      nonceLength: _algo.nonceLength,
      macLength: _algo.macAlgorithm.macLength,
    );
    return Uint8List.fromList(
      await _algo.decrypt(box, secretKey: await _secret()),
    );
  }

  Future<void> delete(String id) async {
    final f = await _file(id);
    if (await f.exists()) await f.delete();
  }

  Future<void> deleteAll() async {
    final d = await _dir();
    if (await d.exists()) await d.delete(recursive: true);
  }
}
