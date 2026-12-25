import 'package:terminasks/domain/notes/links/link_pattern.dart';

// The site and its port. What is not a whole site has none: an open `[`, or a
// port with letters.
final RegExp _site = RegExp(
  r'^https?://(?:[^/?#]*@)?(\[[^\]]*\]|[^:/?#\[\]]*)(?::(\d*))?(?=[/?#]|$)',
  caseSensitive: false,
);

final RegExp _secure = RegExp('^https:', caseSensitive: false);

final RegExp _leadingWww = RegExp(r'^www\.');

final RegExp _webStart = RegExp(r'^https?://(?:www\.)?', caseSensitive: false);

/// Whether [text] is one address, with nothing around it: http, https or
/// mailto.
bool isLinkAddress(String text) => addressPattern.hasMatch(text);

/// Whether the app opens [address], by how it begins. Any other, as
/// `javascript:`, is a common text.
bool isOpenable(String address) => address.startsWith(schemePattern);

/// The name that stands for [address] when it is written alone: its site, as
/// `frete.example.com`, or the whole address when it has none.
String siteName(String address) {
  final site = _site.firstMatch(address);
  final host = site?[1]?.toLowerCase().replaceFirst(_leadingWww, '') ?? '';
  if (host.isEmpty) {
    return address;
  }
  final port = site?[2] ?? '';
  final usualPort = _secure.hasMatch(address) ? '443' : '80';
  return port.isEmpty || port == usualPort ? host : '$host:$port';
}

/// [address] without `https://www.`, as the menu of the link shows it.
String shortAddress(String address) => address.replaceFirst(_webStart, '');
