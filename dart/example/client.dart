import 'package:verdictan/verdictan.dart';

Future<void> main(List<String> args) async {
  final api = Client(args[0], 'control');
  final gateway = Client(args[1], 'application');
  try {
    for (final r in [
      await api.agents(),
      await api.gateways(),
      await api.teams(),
      await api.policies(),
      await gateway.models(),
      await gateway.chat(args[2]),
      await gateway.responses(args[2]),
      await api.request('GET', 'agents?limit=1')
    ]) {
      print('${r.status} ${r.body}');
    }
  } finally {
    api.close();
    gateway.close();
  }
}
