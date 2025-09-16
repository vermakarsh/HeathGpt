import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import 'chat_screen.dart';
import 'emergency_screen.dart';
import '../utils/activity_logger.dart';
import '../utils/app_animations.dart';

class QuickMenuScreen extends StatefulWidget {
  const QuickMenuScreen({super.key});

  @override
  State<QuickMenuScreen> createState() => _QuickMenuScreenState();
}

class _QuickMenuScreenState extends State<QuickMenuScreen> {
  int _currentIndex = 1; // Menu is selected by default
  DateTime? lastBackPressed;

  @override
  Widget build(BuildContext context) {
    ActivityLogger.logScreenNavigation('Previous Screen', 'Quick Menu');
    
    return PopScope(
      canPop: false,
      onPopInvoked: (bool didPop) async {
        if (didPop) return;
        
        final now = DateTime.now();
        if (lastBackPressed == null || now.difference(lastBackPressed!) > const Duration(seconds: 2)) {
          lastBackPressed = now;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Press back again to exit'),
              duration: Duration(seconds: 2),
              backgroundColor: Color(0xFF2D2D2D),
            ),
          );
          return;
        }
        SystemNavigator.pop();
      },
      child: Scaffold(
        backgroundColor: const Color(0xFF1A1A1A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF00E676),
        elevation: 2,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            ActivityLogger.logButtonPress('Back Button', 'Quick Menu');
            Navigator.pop(context);
          },
        ),
        title: const Text(
          'Health Chatbot',
          style: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Quick Access title
              const Text(
                'Quick Access',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 24),
              // Menu grid
              Expanded(
                child: GridView.count(
                  crossAxisCount: 2,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: 1.1,
                  children: [
                    _buildMenuCard(
                      'Symptoms',
                      Icons.healing,
                      () => _navigateToChat('symptoms'),
                    ),
                    _buildMenuCard(
                      'Prevention',
                      Icons.shield,
                      () => _navigateToChat('prevention'),
                    ),
                    _buildMenuCard(
                      'Nearest Centre',
                      Icons.location_on,
                      () => _navigateToChat('nearest_centre'),
                    ),
                    _buildMenuCard(
                      'Talk to Human',
                      Icons.support_agent,
                      () => _navigateToChat('human_support'),
                    ),
                    _buildMenuCard(
                      'Vaccination Schedule',
                      Icons.vaccines,
                      () => _bookVaccinationOnWhatsApp(),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: _buildBottomNavBar(),
      ),
    );
  }

  Widget _buildMenuCard(String title, IconData icon, VoidCallback onTap) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        splashColor: const Color(0xFF00E676).withOpacity(0.2),
        highlightColor: const Color(0xFF00E676).withOpacity(0.1),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          curve: Curves.easeInOut,
          decoration: BoxDecoration(
            color: const Color(0xFF2D2D2D),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.3),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeInOut,
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: const Color(0xFF00E676).withOpacity(0.15),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF00E676).withOpacity(0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Icon(
                icon,
                color: const Color(0xFF00E676),
                size: 32,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
          ),
      ),
    );
  }

  Widget _buildBottomNavBar() {
    return Container(
      height: 85,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        border: const Border(
          top: BorderSide(
            color: Color(0xFF2D2D2D),
            width: 1,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          _buildNavItem(
            Icons.chat_bubble_outline,
            'Chat',
            0,
            () => Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => const ChatScreen()),
            ),
          ),
          _buildNavItem(
            Icons.grid_view_rounded,
            'Menu',
            1,
            () {}, // Current screen
          ),
          _buildNavItem(
            Icons.emergency,
            'Emergency',
            2,
            () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const EmergencyScreen()),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem(IconData icon, String label, int index, VoidCallback onTap) {
    final bool isSelected = _currentIndex == index;
    return Expanded(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(25),
          splashColor: const Color(0xFF00E676).withOpacity(0.2),
          highlightColor: const Color(0xFF00E676).withOpacity(0.1),
          child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeInOut,
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
          margin: const EdgeInsets.symmetric(horizontal: 4),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFF00E676) : Colors.transparent,
            borderRadius: BorderRadius.circular(25),
            boxShadow: isSelected ? [
              BoxShadow(
                color: const Color(0xFF00E676).withOpacity(0.3),
                blurRadius: 8,
                offset: const Offset(0, 2),
              )
            ] : null,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeInOut,
                child: Icon(
                  icon,
                  color: isSelected ? Colors.black87 : Colors.grey[600],
                  size: isSelected ? 26 : 24,
                ),
              ),
              const SizedBox(height: 6),
              AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeInOut,
                style: TextStyle(
                  color: isSelected ? Colors.black87 : Colors.grey[600],
                  fontSize: isSelected ? 12 : 11,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                  fontFamily: 'system-ui',
                ),
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
          ),
      ),
    );
  }

  void _navigateToChat(String type) {
    Navigator.push(
      context,
      AppAnimations.createSlideRoute(
        ChatScreen(initialMessage: type),
        direction: SlideDirection.right,
      ),
    );
  }

  void _bookVaccinationOnWhatsApp() async {
    final DateTime now = DateTime.now();
    final String formattedDate = "${now.day.toString().padLeft(2, '0')}/${now.month.toString().padLeft(2, '0')}/${now.year}";
    final String formattedTime = "${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}";
    final String currentDateTime = "$formattedDate at $formattedTime";
    
    const String phoneNumber = "919589155355";
    const String userName = "test";
    
    final String message = "My name is $userName and I need to book a vaccination slot for this time: $currentDateTime";
    
    print("Quick Menu: Attempting WhatsApp with message: $message");
    
    try {
      bool launched = false;
      
      // Method 1: WhatsApp Business
      try {
        launched = await launchUrl(
          Uri.parse("https://wa.me/$phoneNumber?text=${Uri.encodeComponent(message)}"),
          mode: LaunchMode.externalNonBrowserApplication,
        );
        if (launched && mounted) {
          _showSuccessSnackbar("WhatsApp opened successfully!");
          return;
        }
      } catch (e) {
        print("WhatsApp Business failed: $e");
      }
      
      // Method 2: WhatsApp app scheme
      try {
        launched = await launchUrl(
          Uri.parse("whatsapp://send?phone=$phoneNumber&text=${Uri.encodeComponent(message)}"),
          mode: LaunchMode.externalNonBrowserApplication,
        );
        if (launched && mounted) {
          _showSuccessSnackbar("WhatsApp app opened!");
          return;
        }
      } catch (e) {
        print("WhatsApp app failed: $e");
      }
      
      // Method 3: Web WhatsApp
      try {
        launched = await launchUrl(
          Uri.parse("https://web.whatsapp.com/send?phone=$phoneNumber&text=${Uri.encodeComponent(message)}"),
          mode: LaunchMode.externalApplication,
        );
        if (launched && mounted) {
          _showSuccessSnackbar("WhatsApp Web opened!");
          return;
        }
      } catch (e) {
        print("WhatsApp Web failed: $e");
      }
      
      // Method 4: Platform default
      try {
        launched = await launchUrl(
          Uri.parse("https://wa.me/$phoneNumber?text=${Uri.encodeComponent(message)}"),
          mode: LaunchMode.platformDefault,
        );
        if (launched && mounted) {
          _showSuccessSnackbar("WhatsApp opened!");
          return;
        }
      } catch (e) {
        print("Platform default failed: $e");
      }
      
      // All methods failed - show manual dialog
      _showManualBookingDialog(phoneNumber, message);
      
    } catch (e) {
      print("All WhatsApp methods failed: $e");
      _showManualBookingDialog(phoneNumber, message);
    }
  }
  
  void _showSuccessSnackbar(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('✅ $message Send the pre-filled message to book your slot.'),
          duration: const Duration(seconds: 3),
          backgroundColor: const Color(0xFF00E676),
        ),
      );
    }
  }
  
  void _showManualBookingDialog(String phoneNumber, String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF2D2D2D),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: const Row(
          children: [
            Icon(Icons.message, color: Color(0xFF00E676)),
            SizedBox(width: 8),
            Text(
              'Manual Booking',
              style: TextStyle(color: Colors.white),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Copy and send this message manually:',
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 12),
            const Text(
              'Phone:',
              style: TextStyle(color: Color(0xFF00E676), fontWeight: FontWeight.bold),
            ),
            SelectableText(
              phoneNumber,
              style: const TextStyle(color: Colors.white),
            ),
            const SizedBox(height: 8),
            const Text(
              'Message:',
              style: TextStyle(color: Color(0xFF00E676), fontWeight: FontWeight.bold),
            ),
            SelectableText(
              message,
              style: const TextStyle(color: Colors.white),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () async {
              // Open phone dialer
              try {
                final Uri phoneUri = Uri.parse("tel:$phoneNumber");
                if (await canLaunchUrl(phoneUri)) {
                  await launchUrl(phoneUri);
                  Navigator.pop(context);
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('📞 Phone dialer opened!'),
                        backgroundColor: Color(0xFF00E676),
                      ),
                    );
                  }
                }
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Could not open phone dialer'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              }
            },
            child: const Text(
              '📞 Call',
              style: TextStyle(color: Color(0xFF00E676)),
            ),
          ),
          TextButton(
            onPressed: () {
              Clipboard.setData(ClipboardData(text: "$phoneNumber\n\n$message"));
              Navigator.pop(context);
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('📋 Details copied!'),
                    backgroundColor: Color(0xFF00E676),
                  ),
                );
              }
            },
            child: const Text(
              '📋 Copy All',
              style: TextStyle(color: Color(0xFF00E676)),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Close',
              style: TextStyle(color: Colors.grey),
            ),
          ),
        ],
      ),
    );
  }
}
