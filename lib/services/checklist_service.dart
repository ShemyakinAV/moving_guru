import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/checklist.dart';

class ChecklistService {
  static const String _key = 'checklists';

  Future<List<Checklist>> getChecklists() async {
    final prefs = await SharedPreferences.getInstance();
    final checklistsJson = prefs.getStringList(_key) ?? [];
    
    List<Checklist> checklists = checklistsJson
        .map((json) => Checklist.fromJson(jsonDecode(json)))
        .toList();

    if (checklists.isEmpty) {
      checklists = _getDefaultChecklists();
      await _saveChecklists(checklists);
    }

    return checklists;
  }

  Future<void> addChecklist(Checklist checklist) async {
    final checklists = await getChecklists();
    checklists.add(checklist);
    await _saveChecklists(checklists);
  }

  Future<void> updateChecklist(Checklist checklist) async {
    final checklists = await getChecklists();
    final index = checklists.indexWhere((c) => c.id == checklist.id);
    if (index != -1) {
      checklists[index] = checklist;
      await _saveChecklists(checklists);
    }
  }

  Future<void> deleteChecklist(String id) async {
    final checklists = await getChecklists();
    checklists.removeWhere((checklist) => checklist.id == id);
    await _saveChecklists(checklists);
  }

  Future<void> _saveChecklists(List<Checklist> checklists) async {
    final prefs = await SharedPreferences.getInstance();
    final checklistsJson = checklists
        .map((checklist) => jsonEncode(checklist.toJson()))
        .toList();
    await prefs.setStringList(_key, checklistsJson);
  }

  List<Checklist> _getDefaultChecklists() {
    return [
      Checklist(
        id: 'pack_room',
        title: 'Pack a Room',
        isBuiltIn: true,
        tasks: [
          ChecklistTask(title: 'Gather packing supplies (boxes, tape, markers)', isCompleted: false),
          ChecklistTask(title: 'Declutter and discard unnecessary items', isCompleted: false),
          ChecklistTask(title: 'Pack fragile items carefully', isCompleted: false),
          ChecklistTask(title: 'Label all boxes clearly (room and contents)', isCompleted: false),
          ChecklistTask(title: 'Disassemble large furniture (if applicable)', isCompleted: false),
          ChecklistTask(title: 'Pack clothes and bedding', isCompleted: false),
          ChecklistTask(title: 'Secure and seal all boxes', isCompleted: false),
          ChecklistTask(title: 'Stack boxes neatly in one area', isCompleted: false),
        ],
      ),
      Checklist(
        id: 'disconnect_utilities',
        title: 'Disconnect Utilities',
        isBuiltIn: true,
        tasks: [
          ChecklistTask(title: 'Notify electricity provider', isCompleted: false),
          ChecklistTask(title: 'Notify water supplier', isCompleted: false),
          ChecklistTask(title: 'Notify gas company', isCompleted: false),
          ChecklistTask(title: 'Cancel or transfer internet service', isCompleted: false),
          ChecklistTask(title: 'Cancel cable or satellite TV service', isCompleted: false),
          ChecklistTask(title: 'Arrange final utility readings', isCompleted: false),
          ChecklistTask(title: 'Confirm disconnection dates', isCompleted: false),
          ChecklistTask(title: 'Pay outstanding utility bills', isCompleted: false),
        ],
      ),
      Checklist(
        id: 'first_night_box',
        title: 'First-Night Box',
        isBuiltIn: true,
        tasks: [
          ChecklistTask(title: 'Basic toiletries (toothbrush, toothpaste, soap)', isCompleted: false),
          ChecklistTask(title: 'Essential medications', isCompleted: false),
          ChecklistTask(title: 'Snacks and bottled water', isCompleted: false),
          ChecklistTask(title: 'Towels and washcloths', isCompleted: false),
          ChecklistTask(title: 'Phone chargers', isCompleted: false),
          ChecklistTask(title: 'Change of clothes for each family member', isCompleted: false),
          ChecklistTask(title: 'Bedding or sleeping bags', isCompleted: false),
          ChecklistTask(title: 'Paper towels and toilet paper', isCompleted: false),
          ChecklistTask(title: 'Important documents folder', isCompleted: false),
          ChecklistTask(title: 'Flashlight and batteries', isCompleted: false),
          ChecklistTask(title: 'Basic kitchen utensils (cups, plates, cutlery)', isCompleted: false),
        ],
      ),
      Checklist(
        id: 'new_home_essentials',
        title: 'New Home Essentials',
        isBuiltIn: true,
        tasks: [
          ChecklistTask(title: 'Check utility connections at new home', isCompleted: false),
          ChecklistTask(title: 'Read electricity, water, gas meters', isCompleted: false),
          ChecklistTask(title: 'Inspect new home for damage', isCompleted: false),
          ChecklistTask(title: 'Clean essential areas (kitchen, bathrooms)', isCompleted: false),
          ChecklistTask(title: 'Identify emergency exits and safety equipment', isCompleted: false),
          ChecklistTask(title: 'Set up sleeping areas (assemble beds)', isCompleted: false),
          ChecklistTask(title: 'Unpack First-Night Box', isCompleted: false),
          ChecklistTask(title: 'Secure new home (change locks if needed)', isCompleted: false),
        ],
      ),
      Checklist(
        id: 'moving_day_prep',
        title: 'Moving Day Preparation',
        isBuiltIn: true,
        tasks: [
          ChecklistTask(title: 'Confirm movers or rental truck reservation', isCompleted: false),
          ChecklistTask(title: 'Prepare snacks and water for moving day', isCompleted: false),
          ChecklistTask(title: 'Ensure phone fully charged', isCompleted: false),
          ChecklistTask(title: 'Have cash available for tips or emergencies', isCompleted: false),
          ChecklistTask(title: 'Keep important documents accessible', isCompleted: false),
          ChecklistTask(title: 'Confirm time and logistics of move', isCompleted: false),
          ChecklistTask(title: 'Notify friends or family about schedule', isCompleted: false),
        ],
      ),
      Checklist(
        id: 'moving_with_kids_pets',
        title: 'Moving with Kids or Pets',
        isBuiltIn: true,
        tasks: [
          ChecklistTask(title: 'Prepare comfort items (favorite toys, blankets)', isCompleted: false),
          ChecklistTask(title: 'Pack essentials bag for kids/pets', isCompleted: false),
          ChecklistTask(title: 'Arrange childcare/pet-care for moving day', isCompleted: false),
          ChecklistTask(title: 'Ensure vaccinations/pet records are accessible', isCompleted: false),
          ChecklistTask(title: 'Set up safe area in new home immediately', isCompleted: false),
          ChecklistTask(title: 'Keep familiar routines during the move', isCompleted: false),
          ChecklistTask(title: 'Plan frequent breaks during travel', isCompleted: false),
        ],
      ),
      Checklist(
        id: 'cleaning_checklist',
        title: 'Cleaning Checklist',
        isBuiltIn: true,
        tasks: [
          ChecklistTask(title: 'Clean kitchen (oven, fridge, cabinets)', isCompleted: false),
          ChecklistTask(title: 'Wipe down all surfaces and countertops', isCompleted: false),
          ChecklistTask(title: 'Clean bathrooms thoroughly', isCompleted: false),
          ChecklistTask(title: 'Sweep and mop floors', isCompleted: false),
          ChecklistTask(title: 'Vacuum carpets', isCompleted: false),
          ChecklistTask(title: 'Remove nails and patch holes in walls', isCompleted: false),
          ChecklistTask(title: 'Take out all trash', isCompleted: false),
          ChecklistTask(title: 'Conduct final walkthrough inspection', isCompleted: false),
        ],
      ),
    ];
  }
}

