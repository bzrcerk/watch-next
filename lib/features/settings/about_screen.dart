import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/env.dart';

// R41: what build is running and where it talks to.
// Route: Routes.about (registered in main.dart). Opened from: SettingsScreen.
// Shows: version (build number), build mode, Env.name, both hosts,
// the licences page, the TVMaze credit (CC BY-SA 4.0).
class AboutScreen extends StatefulWidget {
  const AboutScreen({super.key});

  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
  // Created once here, never in build(): build may run many times.
  final Future<PackageInfo> _info = PackageInfo.fromPlatform();

  // kReleaseMode / kProfileMode are constants: a release build says "release".
  static const _mode = kReleaseMode
      ? 'release'
      : kProfileMode
      ? 'profile'
      : 'debug';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('About')),
      body: ListView(
        children: [
          FutureBuilder<PackageInfo>(
            future: _info,
            builder: (context, snapshot) {
              final info = snapshot.data;
              return ListTile(
                title: const Text('Version'),
                // 1.0.1 (2): version and build number from pubspec.yaml.
                subtitle: Text(
                  info == null ? '…' : '${info.version} (${info.buildNumber})',
                ),
              );
            },
          ),
          const ListTile(title: Text('Mode'), subtitle: Text(_mode)),
          const ListTile(title: Text('Env'), subtitle: Text(Env.name)),
          const ListTile(
            title: Text('Shows host'),
            subtitle: Text(Env.showsHost),
          ),
          const ListTile(
            title: Text('Watchlist host'),
            subtitle: Text(Env.watchlistHost),
          ),
          ListTile(
            title: const Text('Licences'),
            onTap: () => showLicensePage(context: context),
          ),
          // TVMaze licence (CC BY-SA 4.0): credit with a link back.
          ListTile(
            title: const Text('Data: TVMaze'),
            subtitle: const Text('CC BY-SA 4.0 · tvmaze.com'),
            onTap: () => _open(context, 'https://www.tvmaze.com'),
          ),
        ],
      ),
    );
  }

  // R27: launchUrl answers false when nothing can open the link.
  Future<void> _open(BuildContext context, String url) async {
    final opened = await launchUrl(
      Uri.parse(url),
      mode: LaunchMode.externalApplication,
    );
    if (opened) return;
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('Could not open $url')));
  }
}
