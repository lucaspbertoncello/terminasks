/// Something to ask of S3, whatever the region of the bucket.
final class S3Request {
  /// Creates a request that has [limit] for all of it.
  const S3Request(
    this.method, {
    required this.limit,
    this.path = '/',
    this.query,
    this.headers = const {},
    this.bodySha256,
    this.body,
  }) : save = null;

  /// Creates a request for a copy, that may take as long as it needs while it
  /// is not silent for more than [limit].
  const S3Request.download({
    required this.path,
    required this.headers,
    required this.limit,
    required Future<void> Function(Stream<List<int>> copy) this.save,
  }) : method = 'GET',
       query = null,
       bodySha256 = null,
       body = null;

  /// The method of HTTP.
  final String method;

  /// The path, already as an address takes it.
  final String path;

  /// The parameters, already as an address takes them, or null.
  final String? query;

  /// The headers that this request has of its own.
  final Map<String, String> headers;

  /// The SHA-256 of the [body], in hexadecimal. Null when it has none.
  final String? bodySha256;

  /// Reads what goes after the headers, from the start each time. Null when
  /// nothing does.
  final Stream<List<int>> Function()? body;

  /// Keeps the copy that comes. Null when what comes is a text.
  final Future<void> Function(Stream<List<int>> copy)? save;

  /// How long there is, from now on.
  final Duration Function() limit;
}
