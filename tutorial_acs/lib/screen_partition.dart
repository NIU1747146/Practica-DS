import 'package:flutter/material.dart';
import 'package:tutorial_acs/menu.dart';
import 'package:tutorial_acs/recents.dart';
import 'package:tutorial_acs/requests.dart';
import 'package:tutorial_acs/results.dart';
import 'package:tutorial_acs/screen_space.dart';
import 'package:tutorial_acs/strings.dart';
import 'package:tutorial_acs/tree.dart';

class ScreenPartition extends StatefulWidget {
  final String id;

  const ScreenPartition({super.key, required this.id});

  @override
  State<ScreenPartition> createState() => _ScreenPartitionState();
}

class _ScreenPartitionState extends State<ScreenPartition> {
  late Future<Tree> futureTree;

  @override
  void initState() {
    super.initState();
    futureTree = getTree(widget.id);
    if (widget.id != "ROOT") {
      addRecent(Recent(widget.id, 'partition'));
    }
  }

  void _refresh() {
    setState(() {
      futureTree = getTree(widget.id);
    });
  }

  void _showFeedback(String message, {bool isWarning = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isWarning ? Colors.orange.shade800 : Colors.blueGrey.shade800,
        // longer if some door failed, so there is time to read which ones
        duration: Duration(seconds: isWarning ? 5 : 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Tree>(
      future: futureTree,
      builder: (context, snapshot) {
        if (snapshot.hasData) {
          return Scaffold(
            appBar: AppBar(
              backgroundColor: Theme.of(context).colorScheme.primary,
              foregroundColor: Theme.of(context).colorScheme.onPrimary,
              title: Text(snapshot.data!.root.id),
              actions: <Widget>[
                IconButton(
                  icon: const Icon(Icons.lock),
                  tooltip: tr(context, 'lockArea'),
                  onPressed: () async {
                    final res = await lockArea(widget.id);
                    if (!context.mounted) return;
                    _refresh();
                    _showFeedback(
                      areaResultMessage(context, 'lock', res),
                      isWarning: !isAreaActionDone('lock', res),
                    );
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.lock_open),
                  tooltip: tr(context, 'unlockArea'),
                  onPressed: () async {
                    final res = await unlockArea(widget.id);
                    if (!context.mounted) return;
                    _refresh();
                    _showFeedback(
                      areaResultMessage(context, 'unlock', res),
                      isWarning: !isAreaActionDone('unlock', res),
                    );
                  },
                ),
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
            body: ListView.separated(
              padding: const EdgeInsets.all(16.0),
              itemCount: snapshot.data!.root.children.length,
              itemBuilder: (BuildContext context, int i) =>
                  _buildRow(snapshot.data!.root.children[i], i),
              separatorBuilder: (BuildContext context, int index) =>
              const Divider(),
            ),
          );
        } else if (snapshot.hasError) {
          return Scaffold(
            appBar: AppBar(title: Text(tr(context, 'error'))),
            body: Center(child: Text("${snapshot.error}")),
          );
        }
        return Container(
          height: MediaQuery.of(context).size.height,
          color: Colors.white,
          child: const Center(
            child: CircularProgressIndicator(),
          ),
        );
      },
    );
  }

  Widget _buildRow(Area area, int index) {
    assert(area is Partition || area is Space);
    if (area is Partition) {
      return ListTile(
        leading: const Icon(Icons.apartment, color: Colors.blue),
        title: Text(area.id),
        subtitle: Text(tr(context, 'partition') + _doorsStateText(area),
            style: const TextStyle(fontSize: 14)),
        trailing: _buildTrailing(area),
        onTap: () => _navigateDownPartition(area.id),
      );
    } else {
      return ListTile(
        leading: const Icon(Icons.meeting_room, color: Colors.teal),
        title: Text(area.id),
        subtitle: Text(tr(context, 'space') + _doorsStateText(area),
            style: const TextStyle(fontSize: 14)),
        trailing: _buildTrailing(area),
        onTap: () => _navigateDownSpace(area.id),
      );
    }
  }

  // Only when all the doors of the area are in the same state, if not nothing is shown
  String _doorsStateText(Area area) {
    if (area.doorsState == 'locked') {
      return ' • ${tr(context, 'allLocked')}';
    } else if (area.doorsState == 'unlocked') {
      return ' • ${tr(context, 'allUnlocked')}';
    }
    return '';
  }

  // Same colors as the doors in the space screen: orange locked, green unlocked
  Widget _buildTrailing(Area area) {
    List<Widget> icons = <Widget>[];
    if (area.doorsState == 'locked') {
      icons.add(const Icon(Icons.lock, color: Colors.orange));
    } else if (area.doorsState == 'unlocked') {
      icons.add(const Icon(Icons.lock_open, color: Colors.green));
    }
    icons.add(const Icon(Icons.chevron_right));
    return Row(mainAxisSize: MainAxisSize.min, children: icons);
  }

  void _navigateDownPartition(String childId) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => ScreenPartition(id: childId),
      ),
    );
  }

  void _navigateDownSpace(String childId) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => ScreenSpace(id: childId),
      ),
    );
  }
}