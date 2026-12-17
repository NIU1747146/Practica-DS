import 'package:flutter/material.dart';
import 'package:tutorial_acs/strings.dart';

// The server answers each door request with authorized, closed and state, so we can
// check if the action really happened instead of supposing it.
bool isDoorActionDone(String action, Map<String, dynamic> res) {
  if (res['authorized'] == false) {
    return false;
  }
  if (action == 'open') {
    return res['closed'] == false;
  } else if (action == 'close') {
    return res['closed'] == true;
  } else if (action == 'lock') {
    return res['state'] == 'locked';
  } else {
    return res['state'] == 'unlocked';
  }
}

String _whyNotDone(BuildContext context, Map<String, dynamic> res) {
  if (res['authorized'] == false) {
    return tr(context, 'notAuthorized');
  }
  // a propped door is also open, but saying propped explains more
  if (res['closed'] == false && res['state'] != 'propped') {
    return tr(context, 'doorOpen').toLowerCase();
  }
  return tr(context, res['state']).toLowerCase();
}

// Message for the answer of one door, for example "D1: locked" or
// "D1: could not be locked (open)"
String doorResultMessage(BuildContext context, String action, Map<String, dynamic> res) {
  String doorId = res['doorId'];
  if (isDoorActionDone(action, res)) {
    return '$doorId: ${tr(context, '${action}Done')}';
  }
  return '$doorId: ${tr(context, '${action}Fail')} (${_whyNotDone(context, res)})';
}

// The answer of an area request has one answer per door in requestsDoors
bool isAreaActionDone(String action, Map<String, dynamic> res) {
  for (Map<String, dynamic> d in res['requestsDoors']) {
    if (!isDoorActionDone(action, d)) {
      return false;
    }
  }
  return true;
}

// Message for an area request, for example
// "3 of 5 doors locked. Not locked: D2 (open), D5 (propped)"
String areaResultMessage(BuildContext context, String action, Map<String, dynamic> res) {
  List<dynamic> doors = res['requestsDoors'];
  if (doors.isEmpty) {
    return tr(context, 'noDoors');
  }

  int done = 0;
  List<String> notDone = <String>[];
  for (Map<String, dynamic> d in doors) {
    if (isDoorActionDone(action, d)) {
      done++;
    } else {
      notDone.add('${d['doorId']} (${_whyNotDone(context, d)})');
    }
  }

  String message = tr(context, action == 'lock' ? 'areaLocked' : 'areaUnlocked')
      .replaceAll('{n}', '$done')
      .replaceAll('{total}', '${doors.length}');
  if (notDone.isNotEmpty) {
    message += '. ${tr(context, action == 'lock' ? 'notLocked' : 'notUnlocked')}: '
        '${notDone.join(', ')}';
  }
  return message;
}
