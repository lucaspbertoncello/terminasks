/// Hands an address to the system, which opens it in the browser or in the mail
/// program. False when it could not. It never throws.
typedef LinkOpener = Future<bool> Function(String address);
