import 'package:flutter/material.dart';
import 'package:tutorial_acs/recents.dart';
import 'package:tutorial_acs/screen_propped.dart';
import 'package:tutorial_acs/strings.dart';

// Menu of the app bar with the shortcuts (propped doors, recents) and the language.
// It is the same in all the screens.
class AppMenu extends StatelessWidget {
  const AppMenu({super.key});

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      icon: const Icon(Icons.more_vert),
      tooltip: tr(context, 'menu'),
      onSelected: (String option) {
        if (option == 'propped') {
          Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (context) => const ScreenPropped()),
          );
        } else if (option == 'recents') {
          Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (context) => const ScreenRecents()),
          );
        } else {
          language.value = option; // 'en', 'es' or 'ca'
        }
      },
      itemBuilder: (BuildContext context) {
        List<PopupMenuEntry<String>> items = <PopupMenuEntry<String>>[
          PopupMenuItem<String>(
            value: 'propped',
            child: ListTile(
              leading: const Icon(Icons.warning, color: Colors.red),
              title: Text(tr(context, 'proppedDoors')),
            ),
          ),
          PopupMenuItem<String>(
            value: 'recents',
            child: ListTile(
              leading: const Icon(Icons.history),
              title: Text(tr(context, 'recents')),
            ),
          ),
          const PopupMenuDivider(),
        ];
        for (String lang in languageNames.keys) {
          items.add(PopupMenuItem<String>(
            value: lang,
            child: ListTile(
              leading: Icon(language.value == lang ? Icons.check : Icons.language),
              title: Text(languageNames[lang]!),
            ),
          ));
        }
        return items;
      },
    );
  }
}
