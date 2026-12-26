/// The start of an answer that does not get to its end, by what it says of its
/// size.
const Map<String, String> halfAnswers = {
  'with its size': 'HTTP/1.1 200 OK\r\ncontent-length: 1000\r\n\r\nhalf',
  'with no size': 'HTTP/1.1 200 OK\r\n\r\nhalf',
};
