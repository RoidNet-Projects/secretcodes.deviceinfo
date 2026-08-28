import 'package:flutter/material.dart';
import 'package:secret_codes_device_info/l10n/generated/app_localizations.dart';
import '../../data/models/secret_code_model.dart';
import '../../data/repositories/codes_repository.dart';
import '../widgets/code_card.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/banner_ad_widget.dart';

class CodesListPage extends StatefulWidget {
  final String? initialOem;
  final String? initialCategory;

  const CodesListPage({
    super.key,
    this.initialOem,
    this.initialCategory,
  });

  @override
  State<CodesListPage> createState() => _CodesListPageState();
}

class _CodesListPageState extends State<CodesListPage> {
  final TextEditingController _searchController = TextEditingController();
  List<SecretCodeModel> _codes = [];
  bool _isLoading = true;

  String _selectedOem = 'ALL';
  String _selectedCategory = 'ALL';
  String _selectedRisk = 'ALL';
  bool _onlyFavorites = false;

  @override
  void initState() {
    super.initState();
    if (widget.initialOem != null) {
      _selectedOem = widget.initialOem!;
    }
    if (widget.initialCategory != null) {
      _selectedCategory = widget.initialCategory!;
    }
    _loadCodes();
  }

  Future<void> _loadCodes() async {
    setState(() {
      _isLoading = true;
    });

    final results = await CodesRepository.instance.filterCodes(
      oemFilter: _selectedOem,
      categoryFilter: _selectedCategory,
      riskFilter: _selectedRisk,
      searchQuery: _searchController.text,
      onlyFavorites: _onlyFavorites,
    );

    if (mounted) {
      setState(() {
        _codes = results;
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final oemList = [
      {'key': 'ALL', 'label': l10n.filterAll},
      {'key': 'UNIVERSAL', 'label': l10n.brandUniversal},
      {'key': 'SAMSUNG', 'label': l10n.brandSamsung},
      {'key': 'XIAOMI', 'label': l10n.brandXiaomi},
      {'key': 'HUAWEI', 'label': l10n.brandHuawei},
      {'key': 'BBK', 'label': l10n.brandBbk},
      {'key': 'APPLE', 'label': l10n.brandApple},
      {'key': 'SONY', 'label': l10n.brandSony},
      {'key': 'ASUS', 'label': l10n.brandAsus},
      {'key': 'GOOGLE', 'label': l10n.brandGoogle},
      {'key': 'MOTOROLA', 'label': l10n.brandMotorola},
      {'key': 'NOKIA', 'label': l10n.brandNokia},
    ];

    final categoryList = [
      {'key': 'ALL', 'label': l10n.filterAll},
      {'key': 'HARDWARE', 'label': l10n.catHardware},
      {'key': 'BATTERY', 'label': l10n.catBattery},
      {'key': 'NETWORK', 'label': l10n.catNetwork},
      {'key': 'CALLS', 'label': l10n.catCalls},
      {'key': 'SYSTEM', 'label': l10n.catSystem},
      {'key': 'PERFORMANCE', 'label': l10n.catPerformance},
      {'key': 'DESTRUCTIVE', 'label': l10n.catDestructive},
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.codes),
        actions: [
          IconButton(
            icon: Icon(
              _onlyFavorites ? Icons.bookmark_rounded : Icons.bookmark_outline_rounded,
              color: _onlyFavorites ? AppColors.warning : null,
            ),
            tooltip: l10n.onlyFavorites,
            onPressed: () {
              setState(() {
                _onlyFavorites = !_onlyFavorites;
              });
              _loadCodes();
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Search & Filter Header
          Container(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            decoration: BoxDecoration(
              color: isDark ? AppColors.surfaceDarkAlt : AppColors.surfaceLight,
              border: Border(
                bottom: BorderSide(
                  color: isDark ? AppColors.borderDark : AppColors.borderLight,
                ),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Search Input Field
                TextField(
                  controller: _searchController,
                  onChanged: (_) => _loadCodes(),
                  decoration: InputDecoration(
                    hintText: l10n.searchHint,
                    hintStyle: const TextStyle(fontSize: 13),
                    prefixIcon: const Icon(Icons.search_rounded, size: 20),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear_rounded, size: 18),
                            onPressed: () {
                              _searchController.clear();
                              _loadCodes();
                            },
                          )
                        : null,
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 10),

                // OEM Filter Chips Row
                SizedBox(
                  height: 34,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: oemList.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 6),
                    itemBuilder: (context, index) {
                      final item = oemList[index];
                      final isSelected = _selectedOem == item['key'];
                      return ChoiceChip(
                        label: Text(
                          item['label']!,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                            color: isSelected ? Colors.white : (isDark ? Colors.grey[300] : Colors.grey[800]),
                          ),
                        ),
                        selected: isSelected,
                        selectedColor: AppColors.primary,
                        backgroundColor: isDark ? AppColors.surfaceDark : AppColors.surfaceLightAlt,
                        onSelected: (selected) {
                          setState(() {
                            _selectedOem = item['key']!;
                          });
                          _loadCodes();
                        },
                      );
                    },
                  ),
                ),
                const SizedBox(height: 6),

                // Category Filter Chips Row
                SizedBox(
                  height: 34,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: categoryList.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 6),
                    itemBuilder: (context, index) {
                      final item = categoryList[index];
                      final isSelected = _selectedCategory == item['key'];
                      return ChoiceChip(
                        label: Text(
                          item['label']!,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                            color: isSelected ? Colors.white : (isDark ? Colors.grey[300] : Colors.grey[800]),
                          ),
                        ),
                        selected: isSelected,
                        selectedColor: AppColors.primaryDark,
                        backgroundColor: isDark ? AppColors.surfaceDark : AppColors.surfaceLightAlt,
                        onSelected: (selected) {
                          setState(() {
                            _selectedCategory = item['key']!;
                          });
                          _loadCodes();
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),

          // Count Badge
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  l10n.showingCodesCount(_codes.length),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                  ),
                ),
                if (_selectedOem != 'ALL' || _selectedCategory != 'ALL' || _onlyFavorites)
                  TextButton(
                    onPressed: () {
                      setState(() {
                        _selectedOem = 'ALL';
                        _selectedCategory = 'ALL';
                        _selectedRisk = 'ALL';
                        _onlyFavorites = false;
                        _searchController.clear();
                      });
                      _loadCodes();
                    },
                    child: Text(
                      l10n.filterAll,
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
              ],
            ),
          ),

          // Codes List Content
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _codes.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.search_off_rounded, size: 64, color: Colors.grey),
                            const SizedBox(height: 12),
                            Text(
                              l10n.noCodesFound,
                              style: const TextStyle(fontSize: 14, color: Colors.grey),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                        itemCount: _codes.length,
                        itemBuilder: (context, index) {
                          return CodeCard(
                            code: _codes[index],
                            onFavoriteChanged: _onlyFavorites ? _loadCodes : null,
                          );
                        },
                      ),
          ),

          // Bottom Banner Ad
          const BannerAdWidget(),
        ],
      ),
    );
  }
}
