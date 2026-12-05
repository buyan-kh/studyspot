import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import 'models/study_spot.dart';

Future<void> openDirections(BuildContext context, StudySpot spot) async {
  final place = '${spot.name}, ${spot.area}, San Jose, CA';
  final uri = Uri.https('maps.apple.com', '/', {'q': place});
  try {
    final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!opened && context.mounted) {
      _showFailure(context);
    }
  } catch (_) {
    if (context.mounted) _showFailure(context);
  }
}

void _showFailure(BuildContext context) {
  ScaffoldMessenger.of(
    context,
  ).showSnackBar(const SnackBar(content: Text('Could not open Maps.')));
}
