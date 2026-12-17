import 'package:flutter/material.dart';
import 'package:tutorial_acs/menu.dart';
import 'package:tutorial_acs/requests.dart';
import 'package:tutorial_acs/results.dart';
import 'package:tutorial_acs/screen_space.dart';
import 'package:tutorial_acs/strings.dart';
import 'package:tutorial_acs/tree.dart';

// Shortcut to all the propped doors of the building, so they can be closed
// without looking for them space by space.
class ScreenPropped extends StatefulWidget {
  const ScreenPropped({super.key});

  @override
  State<ScreenPropped> createState() => _ScreenProppedState();
}

class _ScreenProppedState extends State<ScreenPropped> {
  late Future<List<Door>> futureDoors;

  @override
  void initState() {
    super.initState();
    futureDoors = getProppedDoors();
  }

  void _refresh() {
    setState(() {
      futureDoors = getProppedDoors();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Theme.of(context).colorScheme.onPrimary,
        title: Text(tr(context, 'proppedDoors')),
        actions: <Widget>[
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: tr(context, 'refresh'),
            onPressed: _refresh,
          ),
          IconButton(
            icon: const Icon(Icons.home),
            tooltip: tr(context, 'home'),
            onPressed: () {
              Navigator.of(context).popUntil((route) => route.isFirst);
            },
          ),
          const AppMenu(),
        ],
      ),
      body: FutureBuilder<List<Door>>(
        future: futureDoors,
        builder: (context, snapshot) {
          if (snapshot.hasData) {
            if (snapshot.data!.isEmpty) {
              return Center(child: Text(tr(context, 'noProppedDoors')));
            }
            return ListView.separated(
              padding: const EdgeInsets.all(16.0),
              itemCount: snapshot.data!.length,
              itemBuilder: (BuildContext context, int i) => _buildRow(snapshot.data![i]),
              separatorBuilder: (BuildContext context, int index) => const Divider(),
            );
          } else if (snapshot.hasError) {
            return Center(child: Text("${snapshot.error}"));
          }
          return const Center(child: CircularProgressIndicator());
        },
      ),
    );
  }

  Widget _buildRow(Door door) {
    return ListTile(
      leading: const Icon(Icons.warning, color: Colors.red, size: 30),
      title: Text(door.id),
      subtitle: Text(
        '${tr(context, 'propped')} • ${door.space}',
        style: TextStyle(fontSize: 14, color: Colors.red.shade700),
      ),
      // tapping the door goes to its space
      onTap: () {
        Navigator.of(context)
            .push(MaterialPageRoute<void>(builder: (context) => ScreenSpace(id: door.space)))
            .then((value) => _refresh());
      },
      trailing: OutlinedButton.icon(
        icon: const Icon(Icons.sensor_door_outlined, size: 18),
        label: Text(tr(context, 'closeBtn')),
        onPressed: () async {
          final res = await closeDoor(door);
          if (!mounted) return;
          _refresh();
          ScaffoldMessenger.of(context).hideCurrentSnackBar();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(doorResultMessage(context, 'close', res)),
              duration: const Duration(seconds: 2),
            ),
          );
        },
      ),
    );
  }
}
