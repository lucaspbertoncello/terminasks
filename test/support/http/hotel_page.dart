import 'answer.dart';
import 'reply.dart';

/// The page that a hotel puts in the place of what was asked for.
Reply hotelPage(int status) {
  return answer(
    status,
    body: '<!DOCTYPE html><html><body>Welcome to the hotel</body></html>',
    headers: {'content-type': 'text/html', 'location': '/hotel'},
  );
}
