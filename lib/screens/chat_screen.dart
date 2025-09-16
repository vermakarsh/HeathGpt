import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'quick_menu_screen.dart';
import 'emergency_screen.dart';
import 'profile_screen.dart';

class ChatScreen extends StatefulWidget {
  final String? initialMessage;

  const ChatScreen({super.key, this.initialMessage});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<ChatMessage> _messages = [];
  int _currentIndex = 0; // Chat is selected
  DateTime? lastBackPressed;
  String _userName = '';

  @override
  void initState() {
    super.initState();
    _addInitialMessage();
    _loadUserName();
    if (widget.initialMessage != null) {
      _handleQuickAction(widget.initialMessage!);
    }
  }

  Future<void> _loadUserName() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final name = prefs.getString('user_name') ?? '';
      setState(() {
        _userName = name;
      });
    } catch (e) {
      print('Error loading user name: $e');
    }
  }

  void _addInitialMessage() {
    _messages.add(
      ChatMessage(
        text: "Hi there! How can I help you today?",
        isUser: false,
        timestamp: DateTime.now(),
      ),
    );
  }

  void _handleQuickAction(String action) {
    String message = '';
    switch (action) {
      case 'symptoms':
        message = 'I want to check my symptoms';
        break;
      case 'prevention':
        message = 'Tell me about disease prevention';
        break;
      case 'nearest_centre':
        message = 'Find nearest healthcare center';
        break;
      case 'human_support':
        message = 'I want to talk to a human';
        break;
      case 'vaccination_schedule':
        message = 'I want to know about vaccination schedules and reminders';
        break;
    }
    if (message.isNotEmpty) {
      _sendMessage(message);
    }
  }

  @override
  Widget build(BuildContext context) {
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
        backgroundColor: const Color(0xFF2D2D2D),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Health Chat',
          style: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const ProfileScreen()),
                );
                // Refresh user name when returning from profile
                _loadUserName();
              },
              child: Container(
                padding: const EdgeInsets.all(12),
                child: _userName.isEmpty 
                  ? const Icon(Icons.person, color: Colors.white, size: 24)
                  : CircleAvatar(
                      radius: 12,
                      backgroundColor: const Color(0xFF00E676),
                      child: Text(
                        _userName.isNotEmpty ? _userName[0].toUpperCase() : 'U',
                        style: const TextStyle(
                          color: Colors.black,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Bot info
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            color: const Color(0xFF2D2D2D),
            child: const Text(
              'Health Bot',
              style: TextStyle(
                color: Colors.grey,
                fontSize: 14,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          // Messages
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                return _buildMessageBubble(_messages[index]);
              },
            ),
          ),
          // Input area
          _buildInputArea(),
        ],
      ),
      bottomNavigationBar: _buildBottomNavBar(),
      ),
    );
  }

  Widget _buildMessageBubble(ChatMessage message) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment:
            message.isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        children: [
          if (!message.isUser) ...[
            Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => _showBotInfo(),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  child: CircleAvatar(
                    radius: 16,
                    backgroundColor: const Color(0xFF00E676),
                    child: const Icon(
                      Icons.smart_toy,
                      color: Colors.white,
                      size: 16,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: GestureDetector(
              onLongPress: () => _showMessageOptions(message),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: message.isUser
                      ? const Color(0xFF00E676)
                      : const Color(0xFF2D2D2D),
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      color: (message.isUser ? const Color(0xFF00E676) : const Color(0xFF2D2D2D)).withOpacity(0.2),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Text(
                  message.text,
                  style: TextStyle(
                    color: message.isUser ? Colors.black87 : Colors.white,
                    fontSize: 16,
                    height: 1.4,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInputArea() {
    return Container(
      padding: const EdgeInsets.all(16),
      color: const Color(0xFF1A1A1A),
      child: Row(
        children: [
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: const Color(0xFF2D2D2D),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _messageController,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                      ),
                      decoration: InputDecoration(
                        hintText: 'Ask a question...',
                        hintStyle: TextStyle(
                          color: Colors.grey[400],
                          fontSize: 16,
                        ),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      onSubmitted: (text) => _sendMessage(text),
                      onChanged: (text) {
                        // Add typing indicator functionality here if needed
                      },
                      maxLines: null,
                      textInputAction: TextInputAction.send,
                    ),
                  ),
                  Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(20),
                      onTap: () {
                        // Voice recording functionality
                        _showMicDialog();
                      },
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 150),
                          child: const Icon(Icons.mic, color: Colors.grey, size: 24),
                        ),
                      ),
                    ),
                  ),
                  Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(20),
                      onTap: () {
                        // File attachment functionality
                        _showAttachmentOptions();
                      },
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 150),
                          child: const Icon(Icons.attach_file, color: Colors.grey, size: 24),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(24),
              onTap: () => _sendMessage(_messageController.text),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: const Color(0xFF00E676),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF00E676).withOpacity(0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.send,
                  color: Colors.white,
                  size: 20,
                ),
              ),
            ),
          ),
        ],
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
            Icons.chat_bubble,
            'Chat',
            0,
            () {}, // Current screen
          ),
          _buildNavItem(
            Icons.grid_view_rounded,
            'Menu',
            1,
            () => Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => const QuickMenuScreen()),
            ),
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

  void _sendMessage(String text) {
    if (text.trim().isEmpty) return;

    setState(() {
      _messages.add(ChatMessage(
        text: text,
        isUser: true,
        timestamp: DateTime.now(),
      ));
    });

    _messageController.clear();

    // Simulate bot response
    Future.delayed(const Duration(milliseconds: 1000), () {
      setState(() {
        _messages.add(ChatMessage(
          text: _getBotResponse(text),
          isUser: false,
          timestamp: DateTime.now(),
        ));
      });
      _scrollToBottom();
    });

    _scrollToBottom();
  }

  String _getBotResponse(String userMessage) {
    // Simple bot responses - you can integrate with actual AI API here
    if (userMessage.toLowerCase().contains('symptom')) {
      return "I can help you understand your symptoms. Please describe what you're experiencing, and I'll provide general information. Remember, this is not a substitute for professional medical advice.";
    } else if (userMessage.toLowerCase().contains('prevention')) {
      return "Prevention is key to good health! Here are some general tips: maintain good hygiene, eat a balanced diet, exercise regularly, get enough sleep, and stay up to date with vaccinations.";
    } else if (userMessage.toLowerCase().contains('center') || userMessage.toLowerCase().contains('hospital')) {
      return "I can help you find nearby healthcare facilities. Please share your location or specify the area you're looking for.";
    } else if (userMessage.toLowerCase().contains('emergency')) {
      return "If this is a medical emergency, please call emergency services immediately. I can provide emergency contact numbers if needed.";
    } else if (userMessage.toLowerCase().contains('vaccination') || userMessage.toLowerCase().contains('vaccine')) {
      return "Here's information about vaccination schedules:\n\n• Routine vaccinations for children and adults\n• COVID-19 boosters and updates\n• Travel vaccinations\n• Seasonal flu shots\n\nWould you like specific information about any particular vaccine or age group? I can also help you set reminders for upcoming vaccinations.";
    } else {
      return "Thank you for your question. I'm here to help with general health information. Could you please provide more details about what you'd like to know?";
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _showBotInfo() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF2D2D2D),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: const Row(
          children: [
            CircleAvatar(
              radius: 20,
              backgroundColor: Color(0xFF00E676),
              child: Icon(
                Icons.smart_toy,
                color: Colors.white,
                size: 20,
              ),
            ),
            SizedBox(width: 12),
            Text(
              'Health Bot',
              style: TextStyle(color: Colors.white),
            ),
          ],
        ),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Your AI Health Assistant',
              style: TextStyle(
                color: Color(0xFF00E676),
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'I can help you with:\n• Symptom checking\n• Health information\n• Finding healthcare centers\n• General medical queries',
              style: TextStyle(color: Colors.grey, height: 1.5),
            ),
            SizedBox(height: 12),
            Text(
              'Note: This is not a substitute for professional medical advice.',
              style: TextStyle(
                color: Colors.orange,
                fontSize: 12,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Got it',
              style: TextStyle(color: Color(0xFF00E676)),
            ),
          ),
        ],
      ),
    );
  }

  void _showMessageOptions(ChatMessage message) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF2D2D2D),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Message Options',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 20),
            ListTile(
              leading: const Icon(Icons.copy, color: Color(0xFF00E676)),
              title: const Text('Copy Text', style: TextStyle(color: Colors.white)),
              onTap: () {
                Navigator.pop(context);
                // Copy to clipboard functionality
              },
            ),
            if (message.isUser)
              ListTile(
                leading: const Icon(Icons.edit, color: Color(0xFF00E676)),
                title: const Text('Edit Message', style: TextStyle(color: Colors.white)),
                onTap: () {
                  Navigator.pop(context);
                  _messageController.text = message.text;
                },
              ),
            ListTile(
              leading: const Icon(Icons.share, color: Color(0xFF00E676)),
              title: const Text('Share Message', style: TextStyle(color: Colors.white)),
              onTap: () {
                Navigator.pop(context);
                // Share functionality
              },
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }

  void _showVaccinationScheduleDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF2D2D2D),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: const Row(
          children: [
            Icon(Icons.vaccines, color: Color(0xFF00E676)),
            SizedBox(width: 8),
            Text(
              'Vaccination Schedule',
              style: TextStyle(color: Colors.white),
            ),
          ],
        ),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Book your vaccination slot through WhatsApp',
              style: TextStyle(color: Colors.grey),
            ),
            SizedBox(height: 16),
            Text(
              'Available Services:',
              style: TextStyle(
                color: Color(0xFF00E676),
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 8),
            Text(
              '• Quick WhatsApp booking\n• Instant confirmation\n• Schedule reminders\n• Track vaccination history',
              style: TextStyle(color: Colors.grey, height: 1.5),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Cancel',
              style: TextStyle(color: Colors.grey),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _bookVaccinationOnWhatsApp();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF00E676),
              foregroundColor: Colors.black,
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.message, size: 18),
                SizedBox(width: 8),
                Text('Book on WhatsApp'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showMicDialog() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF2D2D2D),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: const Color(0xFF00E676).withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.mic,
                color: Color(0xFF00E676),
                size: 40,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Voice Recording',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Tap to start recording your voice message',
              style: TextStyle(
                color: Colors.grey,
                fontSize: 14,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text(
                    'Cancel',
                    style: TextStyle(color: Colors.grey),
                  ),
                ),
                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    // Add voice recording functionality here
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF00E676),
                    foregroundColor: Colors.black,
                  ),
                  child: const Text('Start Recording'),
                ),
              ],
            ),
          ],
        ),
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
    
    print("Attempting WhatsApp with message: $message");
    
    try {
      bool launched = false;
      
      // Method 1: Try WhatsApp Business first
      final String whatsappBusinessUrl = "https://wa.me/$phoneNumber?text=${Uri.encodeComponent(message)}";
      final Uri businessUri = Uri.parse(whatsappBusinessUrl);
      
      try {
        launched = await launchUrl(
          businessUri,
          mode: LaunchMode.externalNonBrowserApplication,
        );
        if (launched) {
          _showSuccessMessage("WhatsApp opened successfully!");
          return;
        }
      } catch (e) {
        print("WhatsApp Business failed: $e");
      }
      
      // Method 2: Try standard WhatsApp app scheme
      final String whatsappAppUrl = "whatsapp://send?phone=$phoneNumber&text=${Uri.encodeComponent(message)}";
      final Uri appUri = Uri.parse(whatsappAppUrl);
      
      try {
        launched = await launchUrl(
          appUri,
          mode: LaunchMode.externalNonBrowserApplication,
        );
        if (launched) {
          _showSuccessMessage("WhatsApp app opened!");
          return;
        }
      } catch (e) {
        print("WhatsApp app scheme failed: $e");
      }
      
      // Method 3: Try web WhatsApp in browser
      final String webWhatsappUrl = "https://web.whatsapp.com/send?phone=$phoneNumber&text=${Uri.encodeComponent(message)}";
      final Uri webUri = Uri.parse(webWhatsappUrl);
      
      try {
        launched = await launchUrl(
          webUri,
          mode: LaunchMode.externalApplication,
        );
        if (launched) {
          _showSuccessMessage("WhatsApp Web opened in browser!");
          return;
        }
      } catch (e) {
        print("WhatsApp Web failed: $e");
      }
      
      // Method 4: Force launch with system intent
      try {
        launched = await launchUrl(
          Uri.parse("https://wa.me/$phoneNumber?text=${Uri.encodeComponent(message)}"),
          mode: LaunchMode.platformDefault,
        );
        if (launched) {
          _showSuccessMessage("WhatsApp opened!");
          return;
        }
      } catch (e) {
        print("Platform default failed: $e");
      }
      
      // If all methods fail, show manual dialog
      _showManualWhatsAppDialog(phoneNumber, message);
      
    } catch (e) {
      print("All WhatsApp methods failed: $e");
      _showManualWhatsAppDialog(phoneNumber, message);
    }
  }
  
  void _showSuccessMessage(String message) {
    setState(() {
      _messages.add(ChatMessage(
        text: "✅ $message Please send the pre-filled message to complete your vaccination booking.",
        isUser: false,
        timestamp: DateTime.now(),
      ));
    });
    _scrollToBottom();
  }
  
  void _showManualWhatsAppDialog(String phoneNumber, String message) {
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
              'Manual WhatsApp Booking',
              style: TextStyle(color: Colors.white),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'WhatsApp could not be opened automatically. Choose an option:',
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 16),
            const Text(
              'Phone Number:',
              style: TextStyle(color: Color(0xFF00E676), fontWeight: FontWeight.bold),
            ),
            SelectableText(
              phoneNumber,
              style: const TextStyle(color: Colors.white, fontSize: 16),
            ),
            const SizedBox(height: 12),
            const Text(
              'Message:',
              style: TextStyle(color: Color(0xFF00E676), fontWeight: FontWeight.bold),
            ),
            SelectableText(
              message,
              style: const TextStyle(color: Colors.white, fontSize: 14),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () async {
              // Try to open phone dialer
              try {
                final Uri phoneUri = Uri.parse("tel:$phoneNumber");
                if (await canLaunchUrl(phoneUri)) {
                  await launchUrl(phoneUri);
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('📞 Phone dialer opened. Call to book vaccination slot.'),
                      backgroundColor: Color(0xFF00E676),
                    ),
                  );
                }
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Could not open phone dialer'),
                    backgroundColor: Colors.red,
                  ),
                );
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
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('📋 Details copied to clipboard!'),
                  backgroundColor: Color(0xFF00E676),
                ),
              );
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

  void _showAttachmentOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF2D2D2D),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Share Content',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildAttachmentOption(
                  Icons.camera_alt,
                  'Camera',
                  () {
                    Navigator.pop(context);
                    // Add camera functionality
                  },
                ),
                _buildAttachmentOption(
                  Icons.photo_library,
                  'Gallery',
                  () {
                    Navigator.pop(context);
                    // Add gallery functionality
                  },
                ),
                _buildAttachmentOption(
                  Icons.description,
                  'Document',
                  () {
                    Navigator.pop(context);
                    // Add document functionality
                  },
                ),
              ],
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildAttachmentOption(IconData icon, String label, VoidCallback onTap) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
          child: Column(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: const Color(0xFF00E676).withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  color: const Color(0xFF00E676),
                  size: 24,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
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
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }
}

class ChatMessage {
  final String text;
  final bool isUser;
  final DateTime timestamp;

  ChatMessage({
    required this.text,
    required this.isUser,
    required this.timestamp,
  });
}
