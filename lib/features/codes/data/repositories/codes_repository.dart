import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/secret_code_model.dart';
import '../../../../core/constants/app_assets.dart';
import '../../../../core/services/storage_service.dart';

class CodesRepository {
  CodesRepository._();
  static final CodesRepository instance = CodesRepository._();

  List<SecretCodeModel>? _cachedCodes;

  Future<List<SecretCodeModel>> getAllCodes() async {
    if (_cachedCodes != null) return _cachedCodes!;

    try {
      final jsonString = await rootBundle.loadString(AppAssets.secretCodesData);
      final List<dynamic> jsonList = jsonDecode(jsonString);
      _cachedCodes = jsonList.map((e) => SecretCodeModel.fromJson(e)).toList();
    } catch (e) {
      _cachedCodes = [];
    }
    return _cachedCodes!;
  }

  Future<List<SecretCodeModel>> filterCodes({
    String oemFilter = 'ALL',
    String categoryFilter = 'ALL',
    String riskFilter = 'ALL',
    String searchQuery = '',
    bool onlyFavorites = false,
  }) async {
    final all = await getAllCodes();
    final favIds = onlyFavorites ? await StorageService.instance.getFavoriteCodeIds() : null;

    final query = searchQuery.trim().toLowerCase();

    return all.where((code) {
      // OEM Match
      if (oemFilter != 'ALL' && code.oem != oemFilter) {
        return false;
      }

      // Category Match
      if (categoryFilter != 'ALL' && code.category != categoryFilter) {
        return false;
      }

      // Risk Match
      if (riskFilter != 'ALL' && code.risk.toString() != riskFilter) {
        return false;
      }

      // Favorites Filter
      if (onlyFavorites && favIds != null && !favIds.contains(code.id)) {
        return false;
      }

      // Search Match
      if (query.isNotEmpty) {
        final codeMatches = code.code.toLowerCase().contains(query);
        final titleArMatches = code.titleAr.toLowerCase().contains(query);
        final titleEnMatches = code.titleEn.toLowerCase().contains(query);
        final descArMatches = code.descAr.toLowerCase().contains(query);
        final descEnMatches = code.descEn.toLowerCase().contains(query);
        final tagMatches = code.tags.any((t) => t.toLowerCase().contains(query));

        if (!codeMatches && !titleArMatches && !titleEnMatches && !descArMatches && !descEnMatches && !tagMatches) {
          return false;
        }
      }

      return true;
    }).toList();
  }

  Future<SecretCodeModel?> findCodeByString(String codeString) async {
    final all = await getAllCodes();
    final clean = codeString.trim();
    try {
      return all.firstWhere((c) => c.code.trim() == clean);
    } catch (_) {
      return null;
    }
  }
}
