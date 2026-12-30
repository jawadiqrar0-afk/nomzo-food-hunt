import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

/// Handles external WhatsApp support launch.
/// Note: The configured contact number is intentionally never rendered in UI.
class SupportService {
  static const String _configuredWhatsAppDigits = '923475952385';

  static Future<void> openSupport(BuildContext context) async {
    final encodedMsg = Uri.encodeComponent(
      'Hello! I need help with NOMZO - Food Hunt Adventure (v1.0 Testing Build).',
    );
    final waScheme = Uri.parse(
      'whatsapp://send?phone=$_configuredWhatsAppDigits&text=$encodedMsg',
    );
    final waWeb = Uri.parse(
      'https://wa.me/$_configuredWhatsAppDigits?text=$encodedMsg',
    );

    bool launched = false;
    try {
      launched = await launchUrl(
        waScheme,
        mode: LaunchMode.externalApplication,
      );
    } catch (_) {
      launched = false;
    }

    if (!launched) {
      try {
        launched = await launchUrl(
          waWeb,
          mode: LaunchMode.externalApplication,
        );
      } catch (_) {
        launched = false;
      }
    }

    if (!launched && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Could not open WhatsApp right now. Please make sure WhatsApp or a browser is installed.',
          ),
        ),
      );
    }
  }
}
