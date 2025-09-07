import 'package:flutter/material.dart';
import 'chat_screen.dart';
import '../utils/activity_logger.dart';

class LanguageSelectorScreen extends StatefulWidget {
  const LanguageSelectorScreen({super.key});

  @override
  State<LanguageSelectorScreen> createState() => _LanguageSelectorScreenState();
}

class _LanguageSelectorScreenState extends State<LanguageSelectorScreen> {
  String selectedLanguage = 'English';
  String searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  final List<Map<String, String>> languages = [
    {'name': 'English', 'code': 'en', 'flag': '🇺🇸', 'native': 'English'},
    {'name': 'Hindi', 'code': 'hi', 'flag': '🇮🇳', 'native': 'हिन्दी'},
    {'name': 'Spanish', 'code': 'es', 'flag': '🇪🇸', 'native': 'Español'},
    {'name': 'French', 'code': 'fr', 'flag': '🇫🇷', 'native': 'Français'},
    {'name': 'German', 'code': 'de', 'flag': '🇩🇪', 'native': 'Deutsch'},
    {'name': 'Chinese', 'code': 'zh', 'flag': '🇨🇳', 'native': '中文'},
    {'name': 'Japanese', 'code': 'ja', 'flag': '🇯🇵', 'native': '日本語'},
    {'name': 'Arabic', 'code': 'ar', 'flag': '🇸🇦', 'native': 'العربية'},
  ];

  @override
  Widget build(BuildContext context) {
    ActivityLogger.logScreenNavigation('Previous Screen', 'Language Selector');
    
    return Scaffold(
      backgroundColor: const Color(0xFF1A1A1A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A1A1A),
        elevation: 0,
        leading: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () {
              ActivityLogger.logButtonPress('Back Button', 'Language Selector');
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => const ChatScreen()),
              );
            },
            child: Container(
              padding: const EdgeInsets.all(12),
              child: const Icon(Icons.arrow_back, color: Colors.white, size: 24),
            ),
          ),
        ),
        title: const Text(
          'Choose Language',
          style: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16),
            child: Center(
              child: Text(
                selectedLanguage,
                style: TextStyle(
                  color: const Color(0xFF00E676),
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Title
              const Text(
                'Choose your preferred language.',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 24),
              // Search bar
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: const Color(0xFF2D2D2D),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey[700]!),
                ),
                child: TextField(
                  controller: _searchController,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    hintText: 'Search languages...',
                    hintStyle: TextStyle(color: Colors.grey[400]),
                    border: InputBorder.none,
                    prefixIcon: Icon(Icons.search, color: Colors.grey[400]),
                    contentPadding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  onChanged: (value) {
                    setState(() {
                      searchQuery = value.toLowerCase();
                    });
                  },
                ),
              ),
              const SizedBox(height: 24),
              // Language options
              Expanded(
                child: Builder(
                  builder: (context) {
                    final filteredLanguages = languages.where((lang) {
                      return lang['name']!.toLowerCase().contains(searchQuery) ||
                             lang['native']!.toLowerCase().contains(searchQuery);
                    }).toList();
                    
                    if (filteredLanguages.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.search_off, size: 48, color: Colors.grey[600]),
                            const SizedBox(height: 16),
                            Text(
                              'No languages found',
                              style: TextStyle(
                                color: Colors.grey[400],
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                      );
                    }
                    
                    return ListView.separated(
                      itemCount: filteredLanguages.length,
                      separatorBuilder: (context, index) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final language = filteredLanguages[index];
                    final isSelected = selectedLanguage == language['name'];
                    
                    return Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () {
                          setState(() {
                            selectedLanguage = language['name']!;
                          });
                          ActivityLogger.logButtonPress('${language['name']} Language', 'Language Selector');
                        },
                        borderRadius: BorderRadius.circular(12),
                        splashColor: const Color(0xFF00E676).withOpacity(0.2),
                        highlightColor: const Color(0xFF00E676).withOpacity(0.1),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeInOutCubic,
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: const Color(0xFF2D2D2D),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isSelected 
                                  ? const Color(0xFF00E676) 
                                  : Colors.transparent,
                              width: 2,
                            ),
                            boxShadow: isSelected ? [
                              BoxShadow(
                                color: const Color(0xFF00E676).withOpacity(0.2),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              )
                            ] : [],
                          ),
                        child: Row(
                          children: [
                            // Flag
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(8),
                                color: Colors.black.withOpacity(0.1),
                              ),
                              child: Center(
                                child: Text(
                                  language['flag']!,
                                  style: const TextStyle(fontSize: 20),
                                ),
                              ),
                            ),
                            const SizedBox(width: 16),
                            // Language names
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    language['name']!,
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w600,
                                      color: isSelected ? const Color(0xFF00E676) : Colors.white,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    language['native']!,
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w400,
                                      color: Colors.grey[400],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              curve: Curves.easeInOut,
                              width: 24,
                              height: 24,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: isSelected 
                                      ? const Color(0xFF00E676) 
                                      : Colors.grey[600]!,
                                  width: 2,
                                ),
                                color: isSelected 
                                    ? const Color(0xFF00E676) 
                                    : Colors.transparent,
                                boxShadow: isSelected ? [
                                  BoxShadow(
                                    color: const Color(0xFF00E676).withOpacity(0.4),
                                    blurRadius: 8,
                                    offset: const Offset(0, 2),
                                  )
                                ] : [],
                              ),
                              child: AnimatedSwitcher(
                                duration: const Duration(milliseconds: 200),
                                child: isSelected
                                    ? const Icon(
                                        Icons.check,
                                        color: Colors.black,
                                        size: 16,
                                        key: ValueKey('check'),
                                      )
                                    : const SizedBox(key: ValueKey('empty')),
                              ),
                            ),
                          ],
                        ),
                          ),
                      ),
                    );
                      },
                    );
                  },
                ),
              ),
              // Continue button
              Container(
                width: double.infinity,
                height: 56,
                margin: const EdgeInsets.only(top: 8),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () {
                      ActivityLogger.logButtonPress('Continue Button', 'Language Selector');
                      Navigator.of(context).pushReplacement(
                        MaterialPageRoute(
                          builder: (context) => const ChatScreen(),
                        ),
                      );
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      decoration: BoxDecoration(
                        color: const Color(0xFF00E676),
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF00E676).withOpacity(0.3),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: const Center(
                        child: Text(
                          'Continue',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: Colors.black,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
  
  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}
