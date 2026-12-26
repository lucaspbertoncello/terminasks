import 'day_copies.dart';
import 'example_key.dart';

/// Asking for the list of the bucket of the [exampleKey], as the fake bucket
/// writes it down.
final String listCall = 'list ${exampleKey.bucket}';

/// Sending there the [copyOfToday].
final String sendTodayCall = 'send ${exampleKey.bucket} $copyOfToday';

/// Sending there the [copyOfYesterday].
final String sendYesterdayCall = 'send ${exampleKey.bucket} $copyOfYesterday';

/// Fetching from there the [copyOfYesterday].
final String fetchYesterdayCall = 'fetch ${exampleKey.bucket} $copyOfYesterday';
