import 'dart:convert';
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:watch_next_f/features/settings/profile_photo.dart';

// The plugins' method channels, answered here instead of by a device.
const _permissions = MethodChannel('flutter.baseflow.com/permissions/methods');
const _picker = MethodChannel('plugins.flutter.io/image_picker');
const _paths = MethodChannel('plugins.flutter.io/path_provider');

const _cameraPermission = 1; // Permission.camera
const _granted = 1;
const _permanentlyDenied = 4;

// A 1×1 PNG, so FileImage can decode what "the camera" returns.
final _png = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==',
);

late Directory _docs;
late List<String> _calls;

void _mockPlatform(WidgetTester tester, {required int status, String? picked}) {
  _docs = Directory.systemTemp.createTempSync('docs');
  addTearDown(() => _docs.deleteSync(recursive: true));
  _calls = [];
  final messenger = tester.binding.defaultBinaryMessenger;
  messenger.setMockMethodCallHandler(_paths, (call) async => _docs.path);
  messenger.setMockMethodCallHandler(_permissions, (call) async {
    _calls.add(call.method);
    return call.method == 'requestPermissions'
        ? {_cameraPermission: status}
        : true; // openAppSettings
  });
  messenger.setMockMethodCallHandler(_picker, (call) async => picked);
}

Future<void> _pumpAndTakePhoto(
  WidgetTester tester, {
  ValueChanged<String>? onChanged,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(body: ProfilePhoto(onChanged: onChanged)),
    ),
  );
  await tester.tap(find.text('Add photo'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Camera'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('permanently denied → own dialog → Open settings', (
    tester,
  ) async {
    _mockPlatform(tester, status: _permanentlyDenied);
    await _pumpAndTakePhoto(tester);

    expect(find.text('Camera access is off'), findsOneWidget);
    await tester.tap(find.text('Open settings'));
    await tester.pumpAndSettle();

    expect(_calls, ['requestPermissions', 'openAppSettings']);
  });

  testWidgets('granted, then Cancel in the camera: nothing changes', (
    tester,
  ) async {
    _mockPlatform(tester, status: _granted); // picker answers null = Cancel
    String? saved;
    await _pumpAndTakePhoto(tester, onChanged: (name) => saved = name);

    expect(saved, isNull);
    expect(find.text('Add photo'), findsOneWidget);
    expect(File('${_docs.path}/avatar.jpg').existsSync(), isFalse);
  });

  testWidgets('granted + a photo: saved to Documents as avatar.jpg', (
    tester,
  ) async {
    final shot = File('${Directory.systemTemp.path}/shot_test.png')
      ..writeAsBytesSync(_png);
    addTearDown(shot.deleteSync);
    _mockPlatform(tester, status: _granted, picked: shot.path);
    String? saved;
    await _pumpAndTakePhoto(tester, onChanged: (name) => saved = name);
    // saveTo is real file I/O: give it real time, then rebuild.
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 300)),
    );
    await tester.pumpAndSettle();

    expect(saved, ProfilePhoto.fileName);
    expect(File('${_docs.path}/avatar.jpg').existsSync(), isTrue);
    expect(find.text('Change photo'), findsOneWidget);
  });
}
