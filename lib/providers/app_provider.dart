import 'package:flutter/foundation.dart';
import '../models/mood_entry.dart';
import '../services/storage_service.dart';
import '../services/gemini_service.dart';

class AppProvider extends ChangeNotifier {
  final StorageService _storage;
  GeminiService? _gemini;

  List<AnalysisResult> _entries = [];
  List<String> _customScales = [];
  bool _isLoading = false;
  String? _error;
  String? _apiKey;

  AppProvider(this._storage);

  List<AnalysisResult> get entries => _entries;
  List<String> get customScales => _customScales;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get hasApiKey => _apiKey != null && _apiKey!.isNotEmpty;

  // Aggregated data
  List<MoodDataPoint> get allMoods =>
      _entries.expand((e) => e.moods).toList()
        ..sort((a, b) => a.date.compareTo(b.date));

  List<EmotionEntry> get allEmotions =>
      _entries.expand((e) => e.emotions).toList()
        ..sort((a, b) => a.date.compareTo(b.date));

  List<EventEntry> get allEvents =>
      _entries.expand((e) => e.events).toList()
        ..sort((a, b) => a.date.compareTo(b.date));

  List<ScaleDataPoint> get allCustomScaleData =>
      _entries.expand((e) => e.customScales).toList()
        ..sort((a, b) => a.date.compareTo(b.date));

  /// Get data for a specific day
  Map<String, dynamic> getDataForDate(String date) {
    final moods = allMoods.where((m) => m.date == date).toList();
    final emotions = allEmotions.where((e) => e.date == date).toList();
    final events = allEvents.where((e) => e.date == date).toList();
    final scales = allCustomScaleData.where((s) => s.date == date).toList();
    return {
      'moods': moods,
      'emotions': emotions,
      'events': events,
      'scales': scales,
    };
  }

  /// Get unique dates that have data
  List<String> get datesWithData {
    final dates = <String>{};
    for (final e in _entries) {
      for (final m in e.moods) dates.add(m.date);
      for (final em in e.emotions) dates.add(em.date);
      for (final ev in e.events) dates.add(ev.date);
    }
    final sorted = dates.toList()..sort((a, b) => b.compareTo(a));
    return sorted;
  }

  Future<void> init() async {
    _apiKey = _storage.getApiKey();
    if (_apiKey != null && _apiKey!.isNotEmpty) {
      _gemini = GeminiService(apiKey: _apiKey!);
    }
    _entries = await _storage.getEntries();
    _customScales = await _storage.getCustomScales();
    notifyListeners();
  }

  Future<void> setApiKey(String key) async {
    _apiKey = key;
    _gemini = GeminiService(apiKey: key);
    await _storage.setApiKey(key);
    notifyListeners();
  }

  Future<void> addCustomScale(String name) async {
    await _storage.addCustomScale(name);
    _customScales = await _storage.getCustomScales();
    notifyListeners();
  }

  Future<void> removeCustomScale(String name) async {
    await _storage.removeCustomScale(name);
    _customScales = await _storage.getCustomScales();
    notifyListeners();
  }

  Future<AnalysisResult?> analyzeInput(String text,
      {bool isVoice = false}) async {
    if (_gemini == null) {
      _error = 'API ключ не установлен';
      notifyListeners();
      return null;
    }

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final result = await _gemini!.analyze(
        text,
        customScales: _customScales,
        isVoice: isVoice,
      );
      await _storage.saveEntry(result);
      _entries = await _storage.getEntries();
      _isLoading = false;
      notifyListeners();
      return result;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return null;
    }
  }

  Future<void> deleteEntry(String id) async {
    await _storage.deleteEntry(id);
    _entries = await _storage.getEntries();
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
