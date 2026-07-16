import 'package:firebase_database/firebase_database.dart';
import '../models/models.dart';

class FirebaseService {
  final DatabaseReference _dbRef = FirebaseDatabase.instance.ref();

  Stream<PzemData> get pzemStream {
    return _dbRef.child('PZEM').onValue.map((event) {
      if (event.snapshot.value != null) {
        final data = event.snapshot.value as Map<dynamic, dynamic>;
        return PzemData.fromMap(data);
      }
      return PzemData.empty();
    });
  }

  Stream<ControlData> get controlStream {
    return _dbRef.child('Control').onValue.map((event) {
      if (event.snapshot.value != null) {
        final data = event.snapshot.value as Map<dynamic, dynamic>;
        return ControlData.fromMap(data);
      }
      return ControlData.empty();
    });
  }

  Future<void> setRelay(int value) async {
    await _dbRef.child('Control/Relay').set(value);
  }

  Future<void> resetEnergy() async {
    await _dbRef.child('Control/ResetEnergy').set(1);
  }
}
