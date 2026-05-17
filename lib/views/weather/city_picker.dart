import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:liquid_glass_ui/liquid_glass_ui.dart';
import '../../services/open_meteo_service.dart';
import 'package:huangjing_health_v2/widgets/loading_indicator.dart';

/// 城市选择页面
class CityPicker extends StatefulWidget {
  const CityPicker({super.key});

  @override
  State<CityPicker> createState() => _CityPickerState();
}

class _CityPickerState extends State<CityPicker> {
  final OpenMeteoService _weatherService = OpenMeteoService.instance;
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocus = FocusNode();
  
  List<Map<String, dynamic>> _searchResults = [];
  bool _isSearching = false;
  String _errorMessage = '';
  
  // huangjing-rules 颜色系统
  Color get _primaryColor => const Color(0xFF4CAF50);
  Color get _cardColor => const Color(0xFFFFFFFF);
  Color get _darkCardColor => const Color(0xFF1A2E1F);
  Color get _darkBgColor => const Color(0xFF0D2818);
  bool get _isDark => Theme.of(context).brightness == Brightness.dark;
  
  @override
  void initState() {
    super.initState();
    // 自动聚焦搜索框
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _searchFocus.requestFocus();
    });
  }
  
  @override
  void dispose() {
    _searchController.dispose();
    _searchFocus.dispose();
    super.dispose();
  }
  
  Future<void> _searchCity() async {
    final query = _searchController.text.trim();
    if (query.isEmpty) {
      setState(() {
        _searchResults = [];
        _errorMessage = '';
      });
      return;
    }
    
    setState(() {
      _isSearching = true;
      _errorMessage = '';
    });
    
    try {
      final results = await _weatherService.searchCity(query);
      setState(() {
        _searchResults = results;
        _errorMessage = results.isEmpty ? '未找到相关城市' : '';
      });
    } catch (e) {
      setState(() {
        _searchResults = [];
        _errorMessage = '搜索失败: $e';
      });
    } finally {
      setState(() {
        _isSearching = false;
      });
    }
  }
  
  void _onCitySelected(Map<String, dynamic> city) {
    Get.back(result: city);
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('选择城市'),
        backgroundColor: _isDark ? _darkCardColor : _cardColor,
        foregroundColor: _isDark ? Colors.white : Colors.black87,
        elevation: 0,
      ),
      backgroundColor: _isDark ? _darkBgColor : const Color(0xFFF5F7FA),
      body: Column(
        children: [
          // 搜索框
          Padding(
            padding: const EdgeInsets.all(16),
            child: LiquidGlassContainer(
              borderRadius: BorderRadius.circular(16),
              blur: 8,
              child: TextField(
                controller: _searchController,
                focusNode: _searchFocus,
                decoration: InputDecoration(
                  hintText: '输入城市名（中文或英文）',
                  hintStyle: TextStyle(color: _isDark ? Colors.white60 : Colors.grey[600]),
                  prefixIcon: Icon(Icons.search, color: _isDark ? Colors.white70 : _primaryColor),
                  suffixIcon: _isSearching 
                      ? const Padding(
                          padding: EdgeInsets.all(12),
                          child: SizedBox(
                            width: 20,
                            height: 20,
                            child: LoadingIndicator(size: 20),
                          ),
                        )
                      : IconButton(
                          icon: const Icon(Icons.clear),
                          color: _isDark ? Colors.white70 : Colors.grey[600],
                          onPressed: () {
                            _searchController.clear();
                            setState(() {
                              _searchResults = [];
                              _errorMessage = '';
                            });
                          },
                        ),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                ),
                style: TextStyle(color: _isDark ? Colors.white : Colors.black87),
                onChanged: (value) {
                  if (value.isNotEmpty) {
                    _searchCity();
                  } else {
                    setState(() {
                      _searchResults = [];
                      _errorMessage = '';
                    });
                  }
                },
              ),
            ),
          ),
          
          // 搜索结果或提示
          Expanded(
            child: _buildResults(),
          ),
        ],
      ),
    );
  }
  
  Widget _buildResults() {
    if (_isSearching) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            LoadingIndicator(),
            const SizedBox(height: 16),
            Text('正在搜索...', style: TextStyle(color: _isDark ? Colors.white70 : Colors.grey[600])),
          ],
        ),
      );
    }
    
    if (_errorMessage.isNotEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search_off, size: 48, color: _isDark ? Colors.white60 : Colors.grey[400]),
            const SizedBox(height: 16),
            Text(_errorMessage, style: TextStyle(color: _isDark ? Colors.white60 : Colors.grey[600])),
          ],
        ),
      );
    }
    
    if (_searchResults.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.location_city, size: 48, color: _isDark ? Colors.white60 : Colors.grey[400]),
            const SizedBox(height: 16),
            Text('输入城市名开始搜索', style: TextStyle(color: _isDark ? Colors.white60 : Colors.grey[600])),
            const SizedBox(height: 8),
            Text('例如：北京、Shanghai、London', style: TextStyle(color: _isDark ? Colors.white60 : Colors.grey[600], fontSize: 12)),
          ],
        ),
      );
    }
    
    return ListView.separated(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      itemCount: _searchResults.length,
      separatorBuilder: (context, index) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final city = _searchResults[index];
        return LiquidGlassContainer(
          borderRadius: BorderRadius.circular(12),
          blur: 5,
          child: ListTile(
            leading: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: _primaryColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(Icons.location_on, color: _primaryColor, size: 20),
            ),
            title: Text(
              city['name'],
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: _isDark ? Colors.white : Colors.black87,
              ),
            ),
            subtitle: Text(
              city['country'],
              style: TextStyle(
                color: _isDark ? Colors.white60 : Colors.grey[600],
                fontSize: 12,
              ),
            ),
            trailing: Icon(Icons.chevron_right, color: _isDark ? Colors.white60 : Colors.grey[500]),
            onTap: () => _onCitySelected(city),
          ),
        );
      },
    );
  }
}