import 'package:streamingservice/streamingservice.dart';

void main(List<String> arguments) {
  final db = StreamingDatabase.inApp();
  try {
    runMenu(db);
  } finally {
    db.close();
  }
}
