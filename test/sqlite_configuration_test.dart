import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

void main() {
  test('the packaged SQLite engine supports encryption', () {
    final db = sqlite3.openInMemory();
    addTearDown(db.close);
    final cipher = db.select('PRAGMA cipher');
    expect(cipher, isNotEmpty, reason: 'Plain SQLite ignores PRAGMA cipher');
  });
}
