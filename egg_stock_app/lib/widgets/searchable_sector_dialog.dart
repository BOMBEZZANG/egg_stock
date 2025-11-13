import 'package:flutter/material.dart';
import '../utils/constants.dart';

/// Result wrapper for sector selection
class SectorSelectionResult {
  final String? sector;
  final bool wasSelected; // true if user made a selection, false if cancelled

  const SectorSelectionResult({
    required this.sector,
    required this.wasSelected,
  });
}

/// Searchable sector selection dialog
///
/// Shows a dialog with a search bar to quickly find and select a sector
class SearchableSectorDialog extends StatefulWidget {
  final List<String> sectors;
  final String? currentSector;

  const SearchableSectorDialog({
    super.key,
    required this.sectors,
    this.currentSector,
  });

  @override
  State<SearchableSectorDialog> createState() => _SearchableSectorDialogState();

  /// Show the searchable sector dialog
  ///
  /// Returns SectorSelectionResult or null if cancelled
  static Future<SectorSelectionResult?> show(
    BuildContext context, {
    required List<String> sectors,
    String? currentSector,
  }) {
    return showDialog<SectorSelectionResult?>(
      context: context,
      builder: (context) => SearchableSectorDialog(
        sectors: sectors,
        currentSector: currentSector,
      ),
    );
  }
}

class _SearchableSectorDialogState extends State<SearchableSectorDialog> {
  late TextEditingController _searchController;
  late List<String> _filteredSectors;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    _filteredSectors = widget.sectors;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _filterSectors(String query) {
    setState(() {
      if (query.isEmpty) {
        _filteredSectors = widget.sectors;
      } else {
        _filteredSectors = widget.sectors
            .where((sector) =>
                sector.toLowerCase().contains(query.toLowerCase()))
            .toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
      ),
      child: Container(
        constraints: const BoxConstraints(maxHeight: 600),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Padding(
              padding: EdgeInsets.all(AppConstants.paddingLarge),
              child: Row(
                children: [
                  Icon(
                    Icons.business,
                    color: AppConstants.rsScoreGood,
                    size: 24,
                  ),
                  SizedBox(width: AppConstants.paddingMedium),
                  Text(
                    '업종 선택',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: AppConstants.fontWeightBold,
                      color: AppConstants.textPrimary,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),

            Divider(height: 1, color: AppConstants.dividerColor),

            // Search Bar
            Padding(
              padding: EdgeInsets.all(AppConstants.paddingLarge),
              child: TextField(
                controller: _searchController,
                autofocus: true,
                decoration: InputDecoration(
                  hintText: '업종 검색...',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            _searchController.clear();
                            _filterSectors('');
                          },
                        )
                      : null,
                  border: OutlineInputBorder(
                    borderRadius:
                        BorderRadius.circular(AppConstants.borderRadiusSmall),
                  ),
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: AppConstants.paddingMedium,
                    vertical: AppConstants.paddingMedium,
                  ),
                ),
                onChanged: _filterSectors,
              ),
            ),

            // Sector List
            Expanded(
              child: _filteredSectors.isEmpty
                  ? _buildEmptyState()
                  : ListView.builder(
                      padding: EdgeInsets.symmetric(
                        horizontal: AppConstants.paddingSmall,
                      ),
                      itemCount: _filteredSectors.length + 1, // +1 for "전체 업종"
                      itemBuilder: (context, index) {
                        // First item is "전체 업종"
                        if (index == 0) {
                          return _buildSectorTile(
                            sector: null,
                            label: '전체 업종',
                            isSelected: widget.currentSector == null,
                          );
                        }

                        // Other items are filtered sectors
                        final sector = _filteredSectors[index - 1];
                        return _buildSectorTile(
                          sector: sector,
                          label: sector,
                          isSelected: widget.currentSector == sector,
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectorTile({
    required String? sector,
    required String label,
    required bool isSelected,
  }) {
    return ListTile(
      title: Text(
        label,
        style: TextStyle(
          fontSize: 15,
          fontWeight: isSelected
              ? AppConstants.fontWeightSemiBold
              : AppConstants.fontWeightRegular,
          color: isSelected ? AppConstants.rsScoreGood : AppConstants.textPrimary,
        ),
      ),
      trailing: isSelected
          ? Icon(
              Icons.check_circle,
              color: AppConstants.rsScoreGood,
              size: 24,
            )
          : null,
      selected: isSelected,
      selectedTileColor: AppConstants.rsScoreGood.withOpacity(0.05),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.borderRadiusSmall),
      ),
      onTap: () {
        Navigator.pop(
          context,
          SectorSelectionResult(
            sector: sector,
            wasSelected: true,
          ),
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(AppConstants.paddingXLarge),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.search_off,
              size: 64,
              color: AppConstants.textSecondary.withOpacity(0.5),
            ),
            SizedBox(height: AppConstants.paddingLarge),
            Text(
              '검색 결과가 없습니다',
              style: TextStyle(
                fontSize: 16,
                fontWeight: AppConstants.fontWeightMedium,
                color: AppConstants.textSecondary,
              ),
            ),
            SizedBox(height: AppConstants.paddingSmall),
            Text(
              '다른 키워드로 검색해보세요',
              style: TextStyle(
                fontSize: 14,
                color: AppConstants.textSecondary.withOpacity(0.7),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
