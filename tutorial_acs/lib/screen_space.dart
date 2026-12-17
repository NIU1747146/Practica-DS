import 'package:flutter/material.dart';
import 'package:tutorial_acs/menu.dart';
import 'package:tutorial_acs/recents.dart';
import 'package:tutorial_acs/requests.dart';
import 'package:tutorial_acs/results.dart';
import 'package:tutorial_acs/strings.dart';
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
    addRecent(Recent(widget.id, 'space'));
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
        duration: Duration(seconds: isWarning ? 5 : 2),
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
                  tooltip: tr(context, 'lockSpace'),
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
                  tooltip: tr(context, 'unlockSpace'),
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

  Widget _buildRow(Door door, int index) {
    final bool isLocked = door.state == 'locked';
    final bool isPropped = door.state == 'propped';
    final bool isUnlockedShortly = door.state == 'unlocked_shortly';

    // unlocked_shortly has a timer icon because it will lock again by itself
    IconData stateIcon = isLocked
        ? Icons.lock
        : (isUnlockedShortly ? Icons.timer : Icons.lock_open);
    Color stateColor = isPropped
        ? Colors.red
        : (isLocked
            ? Colors.orange
            : (isUnlockedShortly ? Colors.amber.shade700 : Colors.green));

    return ListTile(
      leading: Icon(stateIcon, color: stateColor, size: 30),
      title: Text(door.id),
      subtitle: Text(
        '${tr(context, door.state).toUpperCase()} • '
        '${door.closed ? tr(context, 'doorClosed') : tr(context, 'doorOpen')}',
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
            label: Text(door.closed ? tr(context, 'openBtn') : tr(context, 'closeBtn')),
            onPressed: () async {
              String action = door.closed ? 'open' : 'close';
              final res = door.closed
                  ? await openDoor(door)
                  : await closeDoor(door);
              if (!mounted) return;
              _refresh();
              addRecent(Recent(door.id, 'door', spaceId: widget.id));
              _showFeedback(
                doorResultMessage(context, action, res),
                isWarning: !isDoorActionDone(action, res),
              );
            },
          ),
          // Botón Lock / Unlock
          isLocked
              ? ElevatedButton.icon(
            icon: const Icon(Icons.lock_open, size: 18),
            label: Text(tr(context, 'unlockBtn')),
            onPressed: () async {
              final res = await unlockDoor(door);
              if (!mounted) return;
              _refresh();
              addRecent(Recent(door.id, 'door', spaceId: widget.id));
              _showFeedback(
                doorResultMessage(context, 'unlock', res),
                isWarning: !isDoorActionDone('unlock', res),
              );
            },
          )
              : ElevatedButton.icon(
            icon: const Icon(Icons.lock, size: 18),
            label: Text(tr(context, 'lockBtn')),
            onPressed: () async {
              final res = await lockDoor(door);
              if (!mounted) return;
              _refresh();
              addRecent(Recent(door.id, 'door', spaceId: widget.id));
              _showFeedback(
                doorResultMessage(context, 'lock', res),
                isWarning: !isDoorActionDone('lock', res),
              );
            },
          ),
        ],
      ),
    );
  }
}