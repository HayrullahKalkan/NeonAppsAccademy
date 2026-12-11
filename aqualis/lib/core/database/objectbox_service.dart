import 'package:objectbox/objectbox.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../objectbox.g.dart';

class ObjectBoxService {
  final Store store;

  ObjectBoxService._(this.store);

  static Future<ObjectBoxService> create() async {
    final directory = await getApplicationDocumentsDirectory();

    final store = await openStore(
      directory: p.join(directory.path, 'aqualis_database'),
    );

    return ObjectBoxService._(store);
  }

  void close() {
    store.close();
  }
}
