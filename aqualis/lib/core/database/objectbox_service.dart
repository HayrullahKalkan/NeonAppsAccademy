import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../objectbox.g.dart';

class ObjectBoxService {
  final Store store;

  ObjectBoxService._(this.store);

  static Future<ObjectBoxService> create() async {
    final directory = await getApplicationDocumentsDirectory();
    return openDirectory(p.join(directory.path, 'aqualis_database'));
  }

  static Future<ObjectBoxService> openDirectory(String path) async {
    return ObjectBoxService._(await openStore(directory: path));
  }

  void close() => store.close();
}
