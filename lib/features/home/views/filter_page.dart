import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sanaa_artl/core/themes/app_colors.dart';
import 'package:sanaa_artl/features/settings/controllers/theme_provider.dart';

class FilterPage extends StatefulWidget {
  final FilterConfig? initialConfig;
  final Function(FilterConfig) onApplyFilters;

  const FilterPage({
    super.key,
    this.initialConfig,
    required this.onApplyFilters,
  });

  @override
  State<FilterPage> createState() => _FilterPageState();
}

class FilterConfig {
  final String searchQuery;
  final DateTime? dateFrom;
  final DateTime? dateTo;
  final List<String> selectedTypes;
  final String sortBy;
  final bool showUnreadOnly;

  const FilterConfig({
    this.searchQuery = '',
    this.dateFrom,
    this.dateTo,
    this.selectedTypes = const [],
    this.sortBy = 'newest',
    this.showUnreadOnly = false,
  });

  FilterConfig copyWith({
    String? searchQuery,
    DateTime? dateFrom,
    DateTime? dateTo,
    List<String>? selectedTypes,
    String? sortBy,
    bool? showUnreadOnly,
  }) {
    return FilterConfig(
      searchQuery: searchQuery ?? this.searchQuery,
      dateFrom: dateFrom ?? this.dateFrom,
      dateTo: dateTo ?? this.dateTo,
      selectedTypes: selectedTypes ?? this.selectedTypes,
      sortBy: sortBy ?? this.sortBy,
      showUnreadOnly: showUnreadOnly ?? this.showUnreadOnly,
    );
  }
}

class _FilterPageState extends State<FilterPage> {
  late FilterConfig _currentConfig;
  final TextEditingController _searchController = TextEditingController();

  //! الفلاتر الرئيسية - صف واحد فقط
  final List<TelegramFilter> _telegramFilters = [
    TelegramFilter(
      title: 'الكل',
      type: FilterType.all,
      icon: Icons.all_inclusive,
      color: Color(0xFFB38206), // لون تليجرام الأساسي
    ),
    TelegramFilter(
      title: 'الصور',
      type: FilterType.photo,
      icon: Icons.photo,
      color: Color(0xFF34AADF),
    ),

    TelegramFilter(
      title: 'الروابط',
      type: FilterType.links,
      icon: Icons.link,
      color: Color(0xFFF6C245),
    ),
    TelegramFilter(
      title: 'الملفات',
      type: FilterType.files,
      icon: Icons.insert_drive_file,
      color: Color(0xFFE64C66),
    ),
    TelegramFilter(
      title: 'الصوت',
      type: FilterType.audio,
      icon: Icons.audiotrack,
      color: Color(0xFF9B59B6),
    ),
    TelegramFilter(
      title: 'التاريخ',
      type: FilterType.date,
      icon: Icons.calendar_today,
      color: Color(0xFF2ECC71),
    ),
  ];

  // فلاتر إضافية صغيرة (لما تبدأ تكتب في البحث)
  final List<SmallFilter> _smallFilters = [
    SmallFilter(title: 'رسالة', icon: Icons.message),
    SmallFilter(title: 'وسم', icon: Icons.tag),
    SmallFilter(title: 'مجموعة', icon: Icons.group),
    SmallFilter(title: 'قناة', icon: Icons.campaign),
    SmallFilter(title: 'مشارك', icon: Icons.share),
  ];

  FilterType? _selectedFilterType;
  String? _selectedSmallFilter;

  @override
  void initState() {
    super.initState();
    _currentConfig = widget.initialConfig ?? const FilterConfig();
    _searchController.text = _currentConfig.searchQuery;
    _selectedFilterType = FilterType.all;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _applyFilters() {
    final updatedConfig = _currentConfig.copyWith(
      searchQuery: _searchController.text.trim(),
    );
    widget.onApplyFilters(updatedConfig);
    Navigator.pop(context);
  }

  void _resetFilters() {
    setState(() {
      _currentConfig = const FilterConfig();
      _searchController.clear();
      _selectedFilterType = FilterType.all;
      _selectedSmallFilter = null;
    });
  }

  void _selectFilterType(FilterType type) {
    setState(() {
      _selectedFilterType = type;
    });
  }

  void _selectSmallFilter(String title) {
    setState(() {
      _selectedSmallFilter = title;
    });
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode;

    return Scaffold(
      backgroundColor: AppColors.getBackgroundColor(isDark),
      appBar: AppBar(
        backgroundColor: Color(0xFFF6C245),
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back,
            color: isDark ? Colors.white : Color(0xFF0088CC),
            size: 24,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'بحث',
          style: TextStyle(
            color: isDark ? Colors.white : Colors.black,
            fontWeight: FontWeight.w500,
            fontSize: 20,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(
              Icons.close,
              color: isDark ? Colors.white70 : Colors.grey[600],
              size: 24,
            ),
            onPressed: _resetFilters,
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // حقل البحث الرئيسي (في الأعلى تماماً كما في تليجرام)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Color(0xF2AA37),
              border: Border(
                bottom: BorderSide(
                  color: isDark ? Colors.grey[800]! : Colors.grey[200]!,
                  width: 1,
                ),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    height: 44,
                    decoration: BoxDecoration(
                      color: isDark ? Color(0xFF2D2D2D) : Color(0xFFF0F0F0),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      children: [
                        const SizedBox(width: 12),
                        Icon(
                          Icons.search,
                          color: isDark ? Colors.black : Colors.grey[600],
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            controller: _searchController,
                            style: TextStyle(
                              color: isDark ? Colors.white : Colors.black,
                              fontSize: 16,
                            ),
                            decoration: InputDecoration(
                              hintText: 'بحث...',
                              hintStyle: TextStyle(
                                color: isDark
                                    ? Colors.white54
                                    : Colors.grey[500],
                                fontSize: 16,
                              ),
                              border: InputBorder.none,
                              contentPadding: EdgeInsets.zero,
                            ),
                            autofocus: true,
                          ),
                        ),
                        if (_searchController.text.isNotEmpty)
                          IconButton(
                            icon: Icon(
                              Icons.close,
                              size: 18,
                              color: isDark ? Colors.white54 : Colors.grey[500],
                            ),
                            onPressed: () {
                              setState(() {
                                _searchController.clear();
                              });
                            },
                          ),
                        const SizedBox(width: 8),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                // زر إرسال البحث (مثل تليجرام)
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Color(0xFF0088CC),
                  ),
                  child: IconButton(
                    icon: Icon(Icons.search, color: Colors.white, size: 20),
                    onPressed: _applyFilters,
                  ),
                ),
              ],
            ),
          ),

          // صف الفلاتر الرئيسية (فوق البحث مباشرة)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: Color(0xF2AA37),
              border: Border(
                bottom: BorderSide(
                  color: isDark ? Colors.grey[800]! : Colors.grey[200]!,
                  width: 1,
                ),
              ),
            ),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: _telegramFilters.map((filter) {
                  final isSelected = _selectedFilterType == filter.type;
                  return _buildTelegramFilterButton(filter, isSelected, isDark);
                }).toList(),
              ),
            ),
          ),

          // الفلاتر الصغيرة (تظهر فقط عند البحث)
          if (_searchController.text.isNotEmpty)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: isDark ? Color(0xFF1E1E1E) : Colors.white,
                border: Border(
                  bottom: BorderSide(
                    color: isDark ? Colors.grey[800]! : Colors.grey[200]!,
                    width: 1,
                  ),
                ),
              ),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: _smallFilters.map((filter) {
                    final isSelected = _selectedSmallFilter == filter.title;
                    return _buildSmallFilterChip(filter, isSelected, isDark);
                  }).toList(),
                ),
              ),
            ),

          // مساحة النتائج (فارغة أو تعرض نتائج البحث)
          Expanded(child: _buildResultsSection(isDark)),
        ],
      ),
    );
  }

  Widget _buildTelegramFilterButton(
    TelegramFilter filter,
    bool isSelected,
    bool isDark,
  ) {
    return Container(
      margin: const EdgeInsets.only(right: 8),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _selectFilterType(filter.type),
          borderRadius: BorderRadius.circular(8),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: isSelected ? filter.color : Colors.transparent,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: isSelected
                    ? Colors.transparent
                    : filter.color.withOpacity(0.3),
                width: 1,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  filter.icon,
                  size: 16,
                  color: isSelected ? Colors.white : filter.color,
                ),
                const SizedBox(width: 6),
                Text(
                  filter.title,
                  style: TextStyle(
                    color: isSelected ? Colors.white : filter.color,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSmallFilterChip(
    SmallFilter filter,
    bool isSelected,
    bool isDark,
  ) {
    return Container(
      margin: const EdgeInsets.only(right: 8),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _selectSmallFilter(filter.title),
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: isSelected ? Color(0xFF0088CC) : Colors.transparent,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isSelected
                    ? Colors.transparent
                    : (isDark ? Colors.grey[700]! : Colors.grey[300]!),
                width: 1,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  filter.icon,
                  size: 14,
                  color: isSelected
                      ? Colors.white
                      : (isDark ? Colors.white70 : Colors.grey[600]),
                ),
                const SizedBox(width: 4),
                Text(
                  filter.title,
                  style: TextStyle(
                    color: isSelected
                        ? Colors.white
                        : (isDark ? Colors.white70 : Colors.grey[600]),
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildResultsSection(bool isDark) {
    // إذا لم يكن هناك بحث، عرض رسالة
    if (_searchController.text.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.search,
              size: 64,
              color: isDark ? Colors.grey[700] : Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              'ابدأ بالكتابة للبحث',
              style: TextStyle(
                color: isDark ? Colors.grey[500] : Colors.grey[600],
                fontSize: 16,
              ),
            ),
          ],
        ),
      );
    }

    // إذا كان هناك بحث، عرض نتائج (هنا يمكنك إضافة منطق البحث الخاص بك)
    return ListView(
      padding: const EdgeInsets.all(0),
      children: [
        // يمكنك عرض نتائج البحث هنا
        // لأغراض العرض، سنعرض بعض الأمثلة
        _buildResultItem(
          title: 'نتيجة البحث: "${_searchController.text}"',
          subtitle:
              'في ${_selectedFilterType == null ? "الكل" : _telegramFilters.firstWhere((f) => f.type == _selectedFilterType).title}',
          icon: Icons.search,
          isDark: isDark,
        ),
        _buildResultItem(
          title: 'مطابقة النص',
          subtitle: 'تم العثور على 0 نتيجة',
          icon: Icons.text_fields,
          isDark: isDark,
        ),
        if (_selectedFilterType == FilterType.photo)
          _buildResultItem(
            title: 'الصور',
            subtitle: '0 صورة',
            icon: Icons.photo,
            isDark: isDark,
          ),
        if (_selectedFilterType == FilterType.video)
          _buildResultItem(
            title: 'الفيديو',
            subtitle: '0 فيديو',
            icon: Icons.videocam,
            isDark: isDark,
          ),
      ],
    );
  }

  Widget _buildResultItem({
    required String title,
    required String subtitle,
    required IconData icon,
    required bool isDark,
  }) {
    return Container(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: isDark ? Colors.grey[800]! : Colors.grey[200]!,
            width: 1,
          ),
        ),
      ),
      child: ListTile(
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: isDark ? Color(0xFF2D2D2D) : Color(0xFFF0F0F0),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 20, color: Color(0xFF0088CC)),
        ),
        title: Text(
          title,
          style: TextStyle(
            color: isDark ? Colors.white : Colors.black,
            fontSize: 16,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(
            color: isDark ? Colors.white70 : Colors.grey[600],
            fontSize: 14,
          ),
        ),
        onTap: () {
          // عند النقر على نتيجة
        },
      ),
    );
  }
}

//! أنواع الفلاتر في تليجرام
enum FilterType { all, photo, video, links, files, audio, date }

//! فلتر رئيسي (الأزرار الملونة)
class TelegramFilter {
  final String title;
  final FilterType type;
  final IconData icon;
  final Color color;

  const TelegramFilter({
    required this.title,
    required this.type,
    required this.icon,
    required this.color,
  });
}

//! فلتر صغير (عند البحث)
class SmallFilter {
  final String title;
  final IconData icon;

  const SmallFilter({required this.title, required this.icon});
}
