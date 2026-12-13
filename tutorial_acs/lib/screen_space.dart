import 'package:flutter/material.dart';
import 'package:tutorial_acs/requests.dart';
import 'package:tutorial_acs/tree.dart';

class ScreenSpace extends StatefulWidget {
  final String id;

  const ScreenSpace({super.key, required this.id});

  @override
  State<ScreenSpace> createState() => _StateScreenSpace();
}

class _StateScreenSpace extends State<ScreenSpace> {
  late Future<Tree> futureTree;

  @override
  void initState() {
    super.initState();
    futureTree = getTree(widget.id);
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
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;

    return FutureBuilder<Tree>(
      future: futureTree,
      builder: (context, snapshot) {
        if (snapshot.hasData) {
          return Scaffold(
            appBar: AppBar(
              title: Text(snapshot.data!.root.id),
              backgroundColor: Theme.of(context).colorScheme.primary,
              foregroundColor: Theme.of(context).colorScheme.onPrimary,
              actions: <Widget>[
                IconButton(
                  icon: const Icon(Icons.lock),
                  tooltip: 'Lock Space',
                  onPressed: () async {
                    await lockArea(widget.id);
                    _refresh();
                    _showFeedback('Lock requested for space ${snapshot.data!.root.id}');
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.lock_open),
                  tooltip: 'Unlock Space',
                  onPressed: () async {
                    await unlockArea(widget.id);
                    _refresh();
                    _showFeedback('Unlock requested for space ${snapshot.data!.root.id}');
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.refresh),
                  tooltip: 'Refresh',
                  onPressed: _refresh,
                ),
                IconButton(
                  icon: const Icon(Icons.home),
                  tooltip: 'Home',
                  onPressed: () {
                    Navigator.of(context).popUntil((route) => route.isFirst);
                  },
                ),
              ],
            ),
            body: Stack(
              children: [
                ListView.separated(
                  padding: const EdgeInsets.all(16.0),
                  itemCount: snapshot.data!.root.children.length,
                  itemBuilder: (BuildContext context, int index) =>
                      _buildRow(snapshot.data!.root.children[index], index),
                  separatorBuilder: (BuildContext context, int index) =>
                  const Divider(),
                ),
                snapshot.connectionState != ConnectionState.done
                    ? Positioned(
                  top: screenSize.height * 0.3,
                  left: screenSize.width * 0.4,
                  child: SizedBox(
                    height: screenSize.height / 4,
                    width: screenSize.width / 4,
                    child: const Center(
                      child: CircularProgressIndicator(),
                    ),
                  ),
                )
                    : Container(),
              ],
            ),
          );
        } else if (snapshot.hasError) {
          return Scaffold(
            appBar: AppBar(title: const Text('Error')),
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

  Widget _buildRow(Door door, int index) {
    final bool isLocked = door.state == 'locked';
    final bool isPropped = door.state == 'propped';

    IconData stateIcon = isLocked ? Icons.lock : Icons.lock_open;
    Color stateColor = isPropped
        ? Colors.red
        : (isLocked ? Colors.orange : Colors.green);

    return ListTile(
      leading: Icon(stateIcon, color: stateColor, size: 30),
      title: Text(door.id),
      subtitle: Text(
        '${door.state.toUpperCase()} • ${door.closed ? "Closed" : "Open"}',
        style: TextStyle(
          fontSize: 14,
          color: !door.closed ? Colors.red.shade700 : Colors.grey.shade700,
          fontWeight: !door.closed ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      trailing: Wrap(
        spacing: 8.0,
        children: [
          // Botón Open / Close
          OutlinedButton.icon(
            icon: Icon(
              door.closed ? Icons.sensor_door_outlined : Icons.sensor_door,
              size: 18,
            ),
            label: Text(door.closed ? 'Open' : 'Close'),
            onPressed: () async {
              final res = door.closed
                  ? await openDoor(door)
                  : await closeDoor(door);
              _refresh();
              if (res['authorized'] == false) {
                _showFeedback(
                  'Cannot open ${door.id}: door is locked',
                  isWarning: true,
                );
              }
            },
          ),
          // Botón Lock / Unlock
          isLocked
              ? ElevatedButton.icon(
            icon: const Icon(Icons.lock_open, size: 18),
            label: const Text('Unlock'),
            onPressed: () async {
              await unlockDoor(door);
              _refresh();
            },
          )
              : ElevatedButton.icon(
            icon: const Icon(Icons.lock, size: 18),
            label: const Text('Lock'),
            onPressed: () async {
              final res = await lockDoor(door);
              _refresh();
              if (res['state'] != 'locked') {
                _showFeedback(
                  'Cannot lock ${door.id}: close the door first',
                  isWarning: true,
                );
              }
            },
          ),
        ],
      ),
    );
  }
}