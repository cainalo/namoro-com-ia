
import 'package:url_launcher/url_launcher.dart';

Future<void> fidesOpenUrl(String? value) async {
  if (value == null || value.trim().isEmpty) return;
  final uri = Uri.tryParse(value);
  if (uri == null || !uri.hasScheme) return;
  await launchUrl(uri, mode: LaunchMode.externalApplication);
}
