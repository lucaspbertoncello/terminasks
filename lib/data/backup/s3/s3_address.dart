/// Where the [bucket] is in S3, in the [region] it was created in.
Uri s3Address({required String bucket, required String region}) {
  return Uri.https('$bucket.s3.$region.amazonaws.com');
}
