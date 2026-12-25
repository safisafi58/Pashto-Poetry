import 'package:firebase_database/firebase_database.dart';

import '../models/poem.dart';

class PoetryService {
  PoetryService({FirebaseDatabase? database})
      : _database = database ?? FirebaseDatabase.instance;

  final FirebaseDatabase _database;

  DatabaseReference get _poemsRef => _database.ref('poems');

  Stream<List<Poem>> watchPoems() {
    return _poemsRef.onValue.map((event) {
      final value = event.snapshot.value;
      if (value is! Map) return <Poem>[];

      final poems = <Poem>[];
      value.forEach((key, raw) {
        if (raw is Map) {
          poems.add(Poem.fromMap(key.toString(), raw));
        }
      });
      poems.sort((a, b) => (b.createdAt ?? 0).compareTo(a.createdAt ?? 0));
      return poems;
    });
  }

  Future<void> savePoem(Poem poem) async {
    final ref = poem.id.isEmpty ? _poemsRef.push() : _poemsRef.child(poem.id);
    await ref.set(poem.toMap());
  }

  Future<void> deletePoem(String id) => _poemsRef.child(id).remove();
}
