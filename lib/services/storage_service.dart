import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/mood_entry.dart';

class StorageService {
  static const String _entriesKey = 'analysis_entries';
  static const String _scalesKey = 'custom_scales';
  static const String _apiKeyKey = 'gemini_api_key';

  late SharedPreferences _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // --- Analysis Entries ---

  Future<List<AnalysisResult>> getEntries() async {
    final data = _prefs.getString(_entriesKey);
    if (data == null) return [];

    final list = jsonDecode(data) as List<dynamic>;
    return list
        .map((e) => AnalysisResult.fromJson(e as Map<String, dynamic>))
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  Future<void> saveEntry(AnalysisResult entry) async {
    final entries = await getEntries();
    entries.insert(0, entry);
    final data = jsonEncode(entries.map((e) => e.toJson()).toList());
    await _prefs.setString(_entriesKey, data);
  }

  Future<void> deleteEntry(String id) async {
    final entries = await getEntries();
    entries.removeWhere((e) => e.id == id);
    final data = jsonEncode(entries.map((e) => e.toJson()).toList());
    await _prefs.setString(_entriesKey, data);
  }

  // --- All moods aggregated ---

  Future<List<MoodDataPoint>> getAllMoods() async {
    final entries = await getEntries();
    return entries.expand((e) => e.moods).toList()
      ..sort((a, b) => a.date.compareTo(b.date));
  }

  Future<List<EmotionEntry>> getAllEmotions() async {
    final entries = await getEntries();
    return entries.expand((e) => e.emotions).toList()
      ..sort((a, b) => a.date.compareTo(b.date));
  }

  Future<List<EventEntry>> getAllEvents() async {
    final entries = await getEntries();
    return entries.expand((e) => e.events).toList()
      ..sort((a, b) => a.date.compareTo(b.date));
  }

  Future<List<ScaleDataPoint>> getAllCustomScales() async {
    final entries = await getEntries();
    return entries.expand((e) => e.customScales).toList()
      ..sort((a, b) => a.date.compareTo(b.date));
  }

  // --- Custom Scales ---

  Future<List<String>> getCustomScales() async {
    return _prefs.getStringList(_scalesKey) ?? [];
  }

  Future<void> addCustomScale(String name) async {
    final scales = await getCustomScales();
    if (!scales.contains(name)) {
      scales.add(name);
      await _prefs.setStringList(_scalesKey, scales);
    }
  }

  Future<void> removeCustomScale(String name) async {
    final scales = await getCustomScales();
    scales.remove(name);
    await _prefs.setStringList(_scalesKey, scales);
  }

  // --- API Key ---

  String? getApiKey() => _prefs.getString(_apiKeyKey);

  Future<void> setApiKey(String key) async {
    await _prefs.setString(_apiKeyKey, key);
  }
}
