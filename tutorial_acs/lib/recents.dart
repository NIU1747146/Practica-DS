import 'package:flutter/material.dart';
import 'package:tutorial_acs/menu.dart';
import 'package:tutorial_acs/screen_partition.dart';
import 'package:tutorial_acs/screen_space.dart';
import 'package:tutorial_acs/strings.dart';

// Something the user has visited (partition or space) or used (door).
// For a door we save the space where it was, to go back there.
class Recent {
  String id;
  String type; // 'partition', 'space' or 'door'
  String spaceId;

  Recent(this.id, this.type, {this.spaceId = ''});
}

const int maxRecents = 8;

// Only kept while the app is running, the newest first
List<Recent> recents = <Recent>[];

void addRecent(Recent recent) {
  recents.removeWhere((r) => r.id == recent.id && r.type == recent.type);
  recents.insert(0, recent);
  if (recents.length > maxRecents) {
    recents.removeLast();
  }
}

class ScreenRecents extends StatefulWidget {
  const ScreenRecents({super.key});

  @override
  State<ScreenRecents> createState() => _ScreenRecentsState();
}

class _ScreenRecentsState extends State<ScreenRecents> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Theme.of(context).colorScheme.onPrimary,
        title: Text(tr(context, 'recents')),
        actions: <Widget>[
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
      body: recents.isEmpty
          ? Center(child: Text(tr(context, 'noRecents')))
          : ListView.separated(
              padding: const EdgeInsets.all(16.0),
              itemCount: recents.length,
              itemBuilder: (BuildContext context, int i) => _buildRow(recents[i]),
              separatorBuilder: (BuildContext context, int index) => const Divider(),
            ),
    );
  }

  Widget _buildRow(Recent recent) {
    // same icons as in the other screens
    IconData icon;
    Color color;
    String subtitle;
    if (recent.type == 'partition') {
      icon = Icons.apartment;
      color = Colors.blue;
      subtitle = tr(context, 'partition');
    } else if (recent.type == 'space') {
      icon = Icons.meeting_room;
      color = Colors.teal;
      subtitle = tr(context, 'space');
    } else {
      icon = Icons.door_front_door;
      color = Colors.brown;
      subtitle = '${tr(context, 'door')} • ${recent.spaceId}';
    }

    return ListTile(
      leading: Icon(icon, color: color),
      title: Text(recent.id),
      subtitle: Text(subtitle, style: const TextStyle(fontSize: 14)),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => _goTo(recent),
    );
  }

  void _goTo(Recent recent) {
    Widget screen;
    if (recent.type == 'partition') {
      screen = ScreenPartition(id: recent.id);
    } else if (recent.type == 'space') {
      screen = ScreenSpace(id: recent.id);
    } else {
      screen = ScreenSpace(id: recent.spaceId);
    }
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (context) => screen))
        .then((value) => setState(() {})); // the list may have changed
  }
}
