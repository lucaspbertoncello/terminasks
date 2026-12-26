import 'package:terminasks/domain/version/published_version.dart';

/// Addresses that are not in the page of the versions, or that leave it.
const List<String> outsideAddresses = [
  'https://example.com/terminasks/releases/x',
  'https://github.com/someone/terminasks/releases/x',
  '$releasesPage../../../someone/other/releases/x',
  '${releasesPage}tag/..',
  '$releasesPage%2e%2e/%2E%2E/other/x',
  '$releasesPage..\\..\\..\\other\\x',
  '${releasesPage}tag/v1.2.0 https://example.com',
  '${releasesPage}tag/v1.2.0\nx',
];
