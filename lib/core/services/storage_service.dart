import 'package:shared_preferences/shared_preferences.dart';
import '../constants/app_constants.dart';

class StorageService {
  StorageService._();
  static final StorageService instance = StorageService._();

  SharedPreferences? _prefs;

  Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  Future<SharedPreferences> get prefs async {
    _prefs ??= await SharedPreferences.getInstance();
    return _prefs!;
  }

  // ── Favorites Management ──
  Future<Set<int>> getFavoriteCodeIds() async {
    final p = await prefs;
    final list = p.getStringList(AppConstants.keyFavorites) ?? [];
    return list.map((e) => int.tryParse(e) ?? 0).where((e) => e > 0).toSet();
  }

  Future<bool> isFavorite(int codeId) async {
    final favs = await getFavoriteCodeIds();
    return favs.contains(codeId);
  }

  Future<void> toggleFavorite(int codeId) async {
    final p = await prefs;
    final favs = await getFavoriteCodeIds();
    if (favs.contains(codeId)) {
      favs.remove(codeId);
    } else {
      favs.add(codeId);
    }
    await p.setStringList(
      AppConstants.keyFavorites,
      favs.map((e) => e.toString()).toList(),
    );
  }

  // ── Disclaimer State ──
  Future<bool> isDisclaimerAgreed() async {
    final p = await prefs;
    return p.getBool(AppConstants.keyDisclaimerAgreed) ?? false;
  }

  Future<void> setDisclaimerAgreed() async {
    final p = await prefs;
    await p.setBool(AppConstants.keyDisclaimerAgreed, true);
  }

  // ── App Launch & In-App Review ──
  Future<int> incrementAndGetLaunchCount() async {
    final p = await prefs;
    final current = p.getInt(AppConstants.keyLaunchCount) ?? 0;
    final updated = current + 1;
    await p.setInt(AppConstants.keyLaunchCount, updated);
    return updated;
  }

  Future<bool> hasPromptedForReview() async {
    final p = await prefs;
    return p.getBool(AppConstants.keyHasPromptedReview) ?? false;
  }

  Future<void> setPromptedForReview() async {
    final p = await prefs;
    await p.setBool(AppConstants.keyHasPromptedReview, true);
  }
}
