import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/box.dart';

class BoxService {
  static const String _key = 'boxes';

  Future<List<Box>> getBoxes() async {
    final prefs = await SharedPreferences.getInstance();
    final boxesJson = prefs.getStringList(_key) ?? [];
    
    return boxesJson
        .map((json) => Box.fromJson(jsonDecode(json)))
        .toList();
  }

  Future<void> addBox(Box box) async {
    final boxes = await getBoxes();
    boxes.add(box);
    await _saveBoxes(boxes);
  }

  Future<void> updateBox(Box box) async {
    final boxes = await getBoxes();
    final index = boxes.indexWhere((b) => b.id == box.id);
    if (index != -1) {
      boxes[index] = box;
      await _saveBoxes(boxes);
    }
  }

  Future<void> deleteBox(String id) async {
    final boxes = await getBoxes();
    boxes.removeWhere((box) => box.id == id);
    await _saveBoxes(boxes);
  }

  Future<void> _saveBoxes(List<Box> boxes) async {
    final prefs = await SharedPreferences.getInstance();
    final boxesJson = boxes
        .map((box) => jsonEncode(box.toJson()))
        .toList();
    await prefs.setStringList(_key, boxesJson);
  }
}

