import '../http/answer.dart';
import '../http/reply.dart';
import '../http/socket_of.dart';

/// Says where the bucket is.
Reply regionIs(String region, {int status = 200}) {
  return answer(status, headers: {'x-amz-bucket-region': region});
}

/// The error that S3 calls [code].
Reply s3Error(int status, String code) {
  return answer(status, body: s3ErrorText(code));
}

/// The body of the error that S3 calls [code].
String s3ErrorText(String code) {
  return '<?xml version="1.0" encoding="UTF-8"?>\n'
      '<Error><Code>$code</Code><Message>Refused.</Message>'
      '<RequestId>4442587FB7D0A2F9</RequestId></Error>';
}

/// A page of the list, with these [keys]. With a [nextToken], there is another.
Reply listOf(List<String> keys, {String? nextToken}) {
  return answer(200, body: listText(keys, nextToken: nextToken));
}

/// The body of a page of the list, with these [keys].
String listText(List<String> keys, {String? nextToken}) {
  return '<?xml version="1.0" encoding="UTF-8"?>\n'
      '<ListBucketResult xmlns="http://s3.amazonaws.com/doc/2006-03-01/">'
      '<Name>examplebucket</Name><Prefix>terminasks/</Prefix>'
      '${nextToken == null ? '' : '<NextContinuationToken>$nextToken'
                '</NextContinuationToken>'}'
      '<KeyCount>${keys.length}</KeyCount><MaxKeys>1000</MaxKeys>'
      '<IsTruncated>${nextToken != null}</IsTruncated>'
      '${[for (final key in keys) '<Contents><Key>$key</Key><Size>434234</Size>'
            '<StorageClass>STANDARD</StorageClass></Contents>'].join()}'
      '</ListBucketResult>';
}

/// Cuts the connection with the body of the request still on its way.
final Reply cutInBody = Reply((request) async {
  final socket = await socketOf(request);
  await socket.first;
  // To stop reading is not a cut: Linux goes on taking what comes.
  socket.destroy();
}, readsBody: false);

/// Stops reading with the body of the request still on its way.
final Reply stopReading = Reply((request) async {
  final socket = await socketOf(request);
  socket.listen((_) {}).pause();
}, readsBody: false);
