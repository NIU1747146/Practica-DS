import 'dart:convert' as convert;
import 'dart:core';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'tree.dart';

// ignore: constant_identifier_names
const String BASE_URL = "http://localhost:8080";
// ignore: non_constant_identifier_names
final DateFormat DATEFORMATTER = DateFormat('yyyy-MM-ddTHH:mm');

Future<http.Response> sendRequest(Uri uri) async {
  return http.get(uri).then((http.Response response) {
    if (response.statusCode == 200) {
      print("statusCode=${response.statusCode}");
      print(response.body);
    } else {
      print("statusCode=${response.statusCode}");
      throw Exception('failed to get answer to request $uri');
    }
    return response;
  });
}

Future<Tree> getTree(String areaId) async {
  Uri uri = Uri.parse("${BASE_URL}/get_children?$areaId");
  return sendRequest(uri).then((http.Response response) {
    Map<String, dynamic> decoded = convert.jsonDecode(response.body);
    return Tree(decoded);
  });
}

Future lockDoor(Door door) async {
  return _sendDoorAction(door, 'lock');
}

Future unlockDoor(Door door) async {
  return _sendDoorAction(door, 'unlock');
}

Future openDoor(Door door) async {
  return _sendDoorAction(door, 'open');
}

Future closeDoor(Door door) async {
  return _sendDoorAction(door, 'close');
}

Future _sendDoorAction(Door door, String action) async {
  String strNow = DATEFORMATTER.format(DateTime.now());
  Uri uri = Uri.parse(
      "${BASE_URL}/reader?credential=11343&action=$action&datetime=$strNow&doorId=${door.id}");
  final response = await sendRequest(uri);
  return convert.jsonDecode(response.body);
}

Future lockArea(String areaId) async {
  return _sendAreaAction(areaId, 'lock');
}

Future unlockArea(String areaId) async {
  return _sendAreaAction(areaId, 'unlock');
}

Future _sendAreaAction(String areaId, String action) async {
  String strNow = DATEFORMATTER.format(DateTime.now());
  Uri uri = Uri.parse(
      "$BASE_URL/area?credential=11343&action=$action&datetime=$strNow&areaId=$areaId");
  final response = await sendRequest(uri);
  return convert.jsonDecode(response.body);
}

// The refresh request (the same the simulator uses) gives all the doors of the building,
// here we only keep the propped ones.
Future<List<Door>> getProppedDoors() async {
  Uri uri = Uri.parse("$BASE_URL/refresh");
  final response = await sendRequest(uri);
  Map<String, dynamic> decoded = convert.jsonDecode(response.body);
  List<Door> propped = <Door>[];
  for (Map<String, dynamic> d in decoded['doors']) {
    if (d['state'] == 'propped') {
      propped.add(Door(id: d['id'], state: d['state'], closed: d['closed'],
          space: d['destinationSpace']));
    }
  }
  return propped;
}
