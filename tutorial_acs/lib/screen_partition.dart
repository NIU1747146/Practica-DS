import 'package:flutter/material.dart';
import 'package:tutorial_acs/requests.dart';
import 'package:tutorial_acs/screen_space.dart';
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
  }

  void _refresh() {
    setState(() {
      futureTree = getTree(widget.id);
    });
  }

  void _showFeedback(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 2),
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
                  tooltip: 'Lock Area',
                  onPressed: () async {
                    await lockArea(widget.id);
                    _refresh();
                    _showFeedback(
                      'Lock sent to ${snapshot.data!.root.id} (open doors remain unlocked)',
                    );
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.lock_open),
                  tooltip: 'Unlock Area',
                  onPressed: () async {
                    await unlockArea(widget.id);
                    _refresh();
                    _showFeedback('Unlock sent to ${snapshot.data!.root.id}');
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

  Widget _buildRow(Area area, int index) {
    assert(area is Partition || area is Space);
    if (area is Partition) {
      return ListTile(
        leading: const Icon(Icons.apartment, color: Colors.blue),
        title: Text(area.id),
        subtitle: const Text('Partition', style: TextStyle(fontSize: 14)),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => _navigateDownPartition(area.id),
      );
    } else {
      return ListTile(
        leading: const Icon(Icons.meeting_room, color: Colors.teal),
        title: Text(area.id),
        subtitle: const Text('Space', style: TextStyle(fontSize: 14)),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => _navigateDownSpace(area.id),
      );
    }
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