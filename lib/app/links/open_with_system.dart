import 'package:terminasks/domain/notes/links/link_address.dart';
import 'package:url_launcher/url_launcher.dart';

/// Opens [address] in the browser or in the mail program of the person, which
/// is what [launch] does. False when the system could not, or when it is not an
/// address for one of the two. It never throws.
Future<bool> openWithSystem(
  String address, {
  Future<bool> Function(Uri url, {LaunchMode mode}) launch = launchUrl,
}) async {
  final url = Uri.tryParse(address);
  if (url == null || !isOpenable(url.toString())) {
    return false;
  }
  try {
    return await launch(url, mode: LaunchMode.externalApplication);
  } on Object {
    // Each system fails in its own way when it has no program for it.
    return false;
  }
}
