import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

// R31, R32: profile photo from the camera or the gallery, kept in Documents as
// avatar.jpg so it survives a restart.
// Part of the auth feature (the user's profile, owner Amina, F1: one owner
// per feature); SettingsScreen (Nikita) only shows it.
// Used by: SettingsScreen. onChanged hands the file name to
// SettingsModel.setAvatar for shared_preferences.
// Flow: tap → Camera / Gallery sheet → (camera) permission → pick → save.
class ProfilePhoto extends StatefulWidget {
  const ProfilePhoto({super.key, this.onChanged});

  static const fileName = 'avatar.jpg';

  final ValueChanged<String>? onChanged;

  @override
  State<ProfilePhoto> createState() => _ProfilePhotoState();
}

class _ProfilePhotoState extends State<ProfilePhoto> {
  File? _file;

  @override
  void initState() {
    super.initState();
    // Read once here, never as a Future inside build().
    _load();
  }

  Future<void> _load() async {
    final file = await _target();
    if (await file.exists() && mounted) setState(() => _file = file);
  }

  Future<File> _target() async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}${Platform.pathSeparator}${ProfilePhoto.fileName}');
  }

  @override
  Widget build(BuildContext context) {
    final file = _file;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        CircleAvatar(
          radius: 48,
          backgroundImage: file == null ? null : FileImage(file),
          child: file == null ? const Icon(Icons.person, size: 48) : null,
        ),
        TextButton.icon(
          onPressed: _choose,
          icon: const Icon(Icons.photo_camera),
          label: Text(file == null ? 'Add photo' : 'Change photo'),
        ),
      ],
    );
  }

  Future<void> _choose() async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera),
              title: const Text('Camera'),
              onTap: () => Navigator.pop(context, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Gallery'),
              onTap: () => Navigator.pop(context, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
    if (source == null || !mounted) return; // sheet dismissed
    // The gallery needs no permission: the system photo picker (Android 13+,
    // iOS 14+) runs outside the app.
    if (source == ImageSource.camera && !await _cameraAllowed()) return;
    await _pickAndSave(source);
  }

  // R31: every status has an answer.
  Future<bool> _cameraAllowed() async {
    final status = await Permission.camera.request();
    if (!mounted) return false;
    switch (status) {
      case PermissionStatus.granted ||
          PermissionStatus.limited ||
          PermissionStatus.provisional:
        return true;
      case PermissionStatus.denied:
        _snack('Camera permission is needed to take a photo');
        return false;
      case PermissionStatus.permanentlyDenied:
        await _openSettingsDialog();
        return false;
      case PermissionStatus.restricted:
        _snack('The camera is restricted on this device');
        return false;
    }
  }

  // Our own dialog: the system will not ask again after "Don't allow".
  Future<void> _openSettingsDialog() async {
    final open = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Camera access is off'),
        content: const Text(
          'Turn on camera access for WatchNext in Settings to take a '
          'profile photo.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Open settings'),
          ),
        ],
      ),
    );
    if (open == true) await openAppSettings();
  }

  Future<void> _pickAndSave(ImageSource source) async {
    final XFile? picked;
    try {
      picked = await ImagePicker().pickImage(
        source: source,
        maxWidth: 512,
        imageQuality: 85,
      );
    } on PlatformException {
      _snack('Could not open the ${source.name}');
      return;
    }
    if (picked == null) return; // Cancel in the camera or the picker
    final target = await _target();
    await picked.saveTo(target.path);
    // Same path every time: drop the old picture from the image cache.
    await FileImage(target).evict();
    if (!mounted) return;
    setState(() => _file = target);
    widget.onChanged?.call(ProfilePhoto.fileName);
  }

  void _snack(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }
}
