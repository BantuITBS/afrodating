// lib/widgets/interaction/modals/chat_modal.dart
import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../models/profile.dart';
import '../../../models/message.dart';
import '../../../models/chat.dart';
import '../../../services/messaging/messaging_service.dart';
import '../../../providers/premium_status_provider.dart';
import '../../../providers/theme_provider.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/interaction_provider.dart';
import '../../../providers/safety_handle_provider.dart';
import 'safety_handle_modal.dart';
import '../../../core/constants/app_theme.dart';

class ChatModal extends ConsumerStatefulWidget {
  final Profile profile;
  final VoidCallback? onPaymentRequired;
  final VoidCallback onClose; // ADDED: Required onClose callback
  
  const ChatModal({
    super.key,
    required this.profile,
    this.onPaymentRequired,
    required this.onClose, // ADDED: Required onClose parameter
  });

  @override
  ConsumerState<ChatModal> createState() => _ChatModalState();
}

class _ChatModalState extends ConsumerState<ChatModal> {
  final TextEditingController _messageController = TextEditingController();
  final List<ChatMessage> _messages = [];
  final MessagingService _messagingService = MessagingService();
  final ScrollController _scrollController = ScrollController();
  
  int _freeMessageCount = 0;
  static const int _maxFreeMessages = 2;
  bool _meetupArranged = false;
  bool _isConnected = false;
  bool _isTyping = false;
  String? _conversationId;
  StreamSubscription<ChatMessage>? _messageSubscription;
  StreamSubscription<WebSocketEvent>? _eventSubscription;

  bool get _safetyHandleEnabled {
    if (_conversationId == null) return false;
    final safetyHandleState = ref.watch(safetyHandleActiveProvider(_conversationId!));
    return safetyHandleState;
  }

  SafetyHandle? get _activeSafetyHandle {
    if (_conversationId == null) return null;
    final safetyHandle = ref.watch(safetyHandleForConversationProvider(_conversationId!));
    return safetyHandle;
  }

  @override
  void initState() {
    super.initState();
    print('🔒 ChatModal initState called');
    _initializeChat();
  }

  Future<void> _initializeChat() async {
    print('🔒 Starting chat initialization...');
    
    try {
      await _connectToChat();
      await _loadInitialData();
      _setupMessageListeners();
      _setupEventListeners();
      
      print('✅ Chat initialization completed successfully');
      
    } catch (e) {
      print('❌ Chat initialization failed: $e');
      setState(() {
        _isConnected = false;
      });
    }
  }

  Future<void> _connectToChat() async {
    print('🔒 Attempting to connect to chat...');
    
    try {
      // REMOVED: Authentication requirements for testing
      print('🔒 Connecting without authentication (testing mode)');
      
      // Create a mock conversation ID for testing
      final mockConversationId = 'test-conversation-${DateTime.now().millisecondsSinceEpoch}';
      
      setState(() {
        _conversationId = mockConversationId;
        _isConnected = true;
      });
      
      print('✅ Chat connected successfully. Mock Conversation ID: $mockConversationId');
      
    } catch (e) {
      print('❌ Failed to connect to chat: $e');
      setState(() {
        _isConnected = false;
      });
    }
  }

  void _setupMessageListeners() {
    _messageSubscription = _messagingService.messageStream.listen(_handleIncomingMessage);
    print('✅ Message listeners setup');
  }

  void _setupEventListeners() {
    _eventSubscription = _messagingService.eventStream.listen(_handleWebSocketEvent);
    print('✅ Event listeners setup');
  }

  void _handleIncomingMessage(ChatMessage message) {
    if (message.conversationId == _conversationId) {
      setState(() {
        _messages.insert(0, message);
      });
      
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scrollController.hasClients) {
          _scrollController.animateTo(
            0,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
          );
        }
      });

      // Mock read receipt for testing
      if (message.senderId != 'current-user') {
        _sendReadReceipt(message);
      }
    }
  }

  void _handleWebSocketEvent(WebSocketEvent event) {
    print('🔒 WebSocket event received: ${event.type}');
    
    switch (event.type) {
      case WebSocketEventType.userTyping:
        if (event.data['userId'] == widget.profile.id) {
          setState(() {
            _isTyping = event.data['isTyping'] ?? false;
          });
        }
        break;
        
      case WebSocketEventType.userOnline:
        if (event.data['userId'] == widget.profile.id) {
          _updateUserOnlineStatus(true);
        }
        break;
        
      case WebSocketEventType.userOffline:
        if (event.data['userId'] == widget.profile.id) {
          _updateUserOnlineStatus(false);
        }
        break;
        
      case WebSocketEventType.safetyHandleActivated:
        final safetyHandle = SafetyHandle.fromJson(event.data);
        if (safetyHandle.conversationId == _conversationId) {
          print('✅ Safety handle activated via WebSocket');
        }
        break;
        
      case WebSocketEventType.safetyHandleDeactivated:
        if (event.data['safetyHandleId'] == _activeSafetyHandle?.id) {
          print('✅ Safety handle deactivated via WebSocket');
          if (_conversationId != null) {
            ref.read(safetyHandleProvider.notifier).deactivateSafetyHandle(_conversationId!);
          }
        }
        break;
        
      case WebSocketEventType.safetyAlert:
        _handleSafetyAlert(event.data);
        break;
        
      case WebSocketEventType.messageDelivered:
        _updateMessageStatus(event.data['messageId'], MessageStatus.delivered);
        break;
        
      case WebSocketEventType.messageRead:
        _updateMessageStatus(event.data['messageId'], MessageStatus.read);
        break;
        
      default:
        print('🔒 Unhandled WebSocket event type: ${event.type}');
    }
  }

  void _updateMessageStatus(String messageId, MessageStatus status) {
    setState(() {
      final index = _messages.indexWhere((msg) => msg.id == messageId);
      if (index != -1) {
        _messages[index] = _messages[index].copyWith(status: status);
      }
    });
  }

  void _sendReadReceipt(ChatMessage message) {
    if (!_isConnected || _conversationId == null) return;
    
    // Mock read receipt for testing
    print('📨 Mock read receipt sent for message: ${message.id}');
  }

  void _sendTypingIndicator(bool isTyping) {
    if (!_isConnected || _conversationId == null) return;
    
    // Mock typing indicator for testing
    print('⌨️ Mock typing indicator: $isTyping');
  }

  void _updateUserOnlineStatus(bool isOnline) {
    print('🔒 User ${widget.profile.username} is ${isOnline ? 'online' : 'offline'}');
  }

  Future<void> _loadInitialData() async {
    try {
      if (_conversationId != null) {
        print('🔒 Loading mock chat history for testing');
        
        // Add some mock messages for testing
        final mockMessages = [
          ChatMessage(
            id: 'msg-1',
            conversationId: _conversationId!,
            senderId: widget.profile.id,
            receiverId: 'current-user',
            content: 'Hey there! How are you? 👋',
            messageType: MessageType.text,
            timestamp: DateTime.now().subtract(const Duration(minutes: 5)),
            status: MessageStatus.read,
          ),
          ChatMessage(
            id: 'msg-2',
            conversationId: _conversationId!,
            senderId: 'current-user',
            receiverId: widget.profile.id,
            content: 'I\'m good! Nice to meet you 😊',
            messageType: MessageType.text,
            timestamp: DateTime.now().subtract(const Duration(minutes: 3)),
            status: MessageStatus.read,
          ),
        ];
        
        setState(() {
          _messages.addAll(mockMessages.reversed.toList());
        });
        
        print('✅ Loaded ${mockMessages.length} mock messages');
      } else {
        print('❌ Cannot load chat history: conversationId is null');
      }
    } catch (e) {
      print('❌ Failed to load chat history: $e');
    }
  }

  void _sendMessage() {
    if (!_isConnected) {
      print('❌ Cannot send message: Not connected to chat');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Not connected to chat. Please wait...'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (_conversationId == null) {
      print('❌ Cannot send message: No conversation ID');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Chat not properly initialized. Please close and reopen.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final premium = ref.read(premiumStatusProvider);
    final messageText = _messageController.text.trim();
    
    if (messageText.isEmpty) return;

    if (premium.isFree && _freeMessageCount >= _maxFreeMessages) {
      widget.onPaymentRequired?.call();
      return;
    }

    if (_containsMeetupKeywords(messageText) && !_meetupArranged) {
      _showMeetupSafetyAlert();
      _meetupArranged = true;
    }

    final message = ChatMessage(
      id: 'temp-${DateTime.now().millisecondsSinceEpoch}',
      conversationId: _conversationId!,
      senderId: 'current-user', // Mock user ID for testing
      receiverId: widget.profile.id,
      content: messageText,
      messageType: MessageType.text,
      timestamp: DateTime.now(),
      status: MessageStatus.sent,
    );

    setState(() {
      _messages.insert(0, message);
      if (premium.isFree) _freeMessageCount++;
    });

    _messageController.clear();
    _sendTypingIndicator(false);

    // Mock message sending for testing
    print('📤 Mock message sent: "$messageText"');
    
    // Simulate delivery after a short delay
    Future.delayed(const Duration(seconds: 1), () {
      _updateMessageStatus(message.id, MessageStatus.delivered);
    });
  }

  bool _containsMeetupKeywords(String message) {
    final keywords = [
      'meet', 'meetup', 'meeting', 'date', 'coffee', 'dinner', 'lunch',
      'drinks', 'movie', 'cinema', 'restaurant', 'bar', 'club', 'park',
      'mall', 'shopping', 'walk', 'stroll', 'hang out', 'get together',
      'see you', 'catch up', 'hook up', 'rendezvous'
    ];
    
    final lowerMessage = message.toLowerCase();
    return keywords.any((keyword) => lowerMessage.contains(keyword));
  }

  void _showMeetupSafetyAlert() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.security, color: Colors.orange, size: 24),
            SizedBox(width: 8),
            Text('Safety Alert - Meetup Arranged'),
          ],
        ),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '⚠️ Important Safety Notice',
              style: TextStyle(fontWeight: FontWeight.bold, color: Colors.orange),
            ),
            SizedBox(height: 12),
            Text(
              'You\'ve arranged to meet this member. For your safety:',
              style: TextStyle(fontSize: 14),
            ),
            SizedBox(height: 8),
            _SafetyFeatureItem(icon: Icons.public, text: 'Meet in public places only'),
            _SafetyFeatureItem(icon: Icons.people, text: 'Tell a friend about your plans'),
            _SafetyFeatureItem(icon: Icons.phone, text: 'Keep your phone charged and accessible'),
            _SafetyFeatureItem(icon: Icons.access_time, text: 'Set a time to check in with someone'),
            _SafetyFeatureItem(icon: Icons.local_taxi, text: 'Arrange your own transportation'),
            SizedBox(height: 12),
            Text(
              'Enable Safety Handle below for AfroDating safety monitoring.',
              style: TextStyle(fontSize: 12, color: Colors.grey, fontStyle: FontStyle.italic),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('I Understand'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _showSafetyHandleSetupModal();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orange,
              foregroundColor: Colors.white,
            ),
            child: const Text('Set Up Safety Handle'),
          ),
        ],
      ),
    );
  }

  void _showSafetyHandleSetupModal() {
    print('🔒 Attempting to show Safety Handle Modal');
    
    if (_conversationId == null) {
      print('❌ Cannot show Safety Handle Modal: conversationId is null');
      
      _initializeChat().then((_) {
        if (_conversationId != null) {
          _showSafetyHandleSetupModal();
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Cannot set up Safety Handle: Chat not properly initialized'),
              backgroundColor: Colors.red,
            ),
          );
        }
      });
      return;
    }
    
    if (widget.profile.id.isEmpty) {
      print('❌ Cannot show Safety Handle Modal: profile ID is empty');
      return;
    }
    
    print('🔒 Showing Safety Handle Modal with:');
    print('   - Conversation ID: $_conversationId');
    print('   - Target User ID: ${widget.profile.id}');
    print('   - Target Username: ${widget.profile.username}');
    
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) => SafetyHandleModal(
        conversationId: _conversationId!,
        targetUserId: widget.profile.id,
        targetUsername: widget.profile.username ?? 'Unknown User',
        onSafetyHandleActivated: () {
          print('✅ Safety Handle activated successfully!');
          
          final safetyMessage = ChatMessage(
            id: 'safety-handle-${DateTime.now().millisecondsSinceEpoch}',
            conversationId: _conversationId!,
            senderId: 'current-user',
            receiverId: widget.profile.id,
            content: 'I\'ve activated the Safety Handle for our meetup. Stay safe! 🔒',
            messageType: MessageType.safetyHandleActivated,
            timestamp: DateTime.now(),
            metadata: {
              'safety_handle_activated': true,
              'timestamp': DateTime.now().toIso8601String(),
            },
          );
          
          setState(() {
            _messages.insert(0, safetyMessage);
          });
          
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Row(
                children: [
                  Icon(Icons.security, color: Colors.white, size: 20),
                  SizedBox(width: 8),
                  Text('Safety Handle Activated Successfully!'),
                ],
              ),
              backgroundColor: Colors.green,
              duration: Duration(seconds: 3),
            ),
          );
        },
      ),
    ).then((_) {
      print('🔒 Safety Handle Modal closed');
    });
  }

  void _toggleSafetyHandle() {
    print('🔒 Safety Handle button clicked');
    print('🔒 Conversation ID: $_conversationId');
    print('🔒 Profile ID: ${widget.profile.id}');
    print('🔒 Profile Username: ${widget.profile.username}');
    
    _showSafetyHandleSetupModal();
  }

  void _handleSafetyAlert(Map<String, dynamic> alertData) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.warning, color: Colors.red, size: 24),
            SizedBox(width: 8),
            Text('Safety Alert'),
          ],
        ),
        content: Text(alertData['message'] ?? 'A safety alert has been triggered.'),
        actions: [
          if (alertData['requires_acknowledgment'] == true)
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('Acknowledge'),
            ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showPokeDialog() {
    final currentUserPremium = ref.read(premiumStatusProvider);
    final currentTier = _getMembershipLevelName(currentUserPremium.level).toLowerCase();
    String targetTier = 'gold';
    String message = '';

    if (currentTier == 'free') {
      targetTier = 'gold';
      message = '🌟 Encourage them to upgrade to Gold for better matching!';
    } else if (currentTier == 'gold') {
      targetTier = 'platinum';
      message = '💎 Suggest Platinum for the ultimate AfroDating experience!';
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Send Upgrade Poke'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              _sendPokeMessage(targetTier);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Poke sent for $targetTier upgrade!'),
                  backgroundColor: Colors.green,
                ),
              );
            },
            child: const Text('Send Poke'),
          ),
        ],
      ),
    );
  }

  void _sendPokeMessage(String targetTier) {
    final pokeMessage = ChatMessage(
      id: 'poke-${DateTime.now().millisecondsSinceEpoch}',
      conversationId: _conversationId!,
      senderId: 'current-user',
      receiverId: widget.profile.id,
      content: _getPokeMessage(targetTier),
      messageType: MessageType.system,
      timestamp: DateTime.now(),
    );
    
    setState(() {
      _messages.insert(0, pokeMessage);
    });
  }

  String _getPokeMessage(String upgradeType) {
    switch (upgradeType) {
      case 'gold':
        return '🌟 Your connection thinks you\'d make an amazing Gold member! Upgrade to unlock premium features.';
      case 'platinum':
        return '💎 Your connection believes you\'re Platinum material! Experience the highest level of AfroDating.';
      default:
        return '👋 Your connection sent you a poke!';
    }
  }

  String _getMembershipBadge(MembershipLevel level) {
    switch (level) {
      case MembershipLevel.platinum:
        return '💎 Platinum';
      case MembershipLevel.gold:
        return '🌟 Gold';
      case MembershipLevel.free:
        return '🆓 Free';
    }
  }

  Color _getMembershipColor(MembershipLevel level) {
    switch (level) {
      case MembershipLevel.platinum:
        return Colors.blueAccent;
      case MembershipLevel.gold:
        return Colors.amber;
      case MembershipLevel.free:
        return Colors.grey;
    }
  }

  String _getMembershipLevelName(MembershipLevel level) {
    switch (level) {
      case MembershipLevel.platinum:
        return 'platinum';
      case MembershipLevel.gold:
        return 'gold';
      case MembershipLevel.free:
        return 'free';
    }
  }

  MembershipLevel _getCurrentUserMembershipLevel() {
    final interaction = ref.read(interactionProvider);
    final currentUserProfile = interaction.currentUserProfile;
    
    if (currentUserProfile?.membershipLevel == MembershipLevel.platinum.name) {
      return MembershipLevel.platinum;
    } else if (currentUserProfile?.membershipLevel == MembershipLevel.gold.name) {
      return MembershipLevel.gold;
    } else {
      return MembershipLevel.free;
    }
  }

  bool _canSendMessage() {
    final currentLevel = _getCurrentUserMembershipLevel();
    
    if (currentLevel == MembershipLevel.free) {
      return _freeMessageCount < _maxFreeMessages;
    }
    
    return true;
  }

  String _getMessageLimitText() {
    final currentLevel = _getCurrentUserMembershipLevel();
    
    if (currentLevel == MembershipLevel.free) {
      return '$_freeMessageCount/$_maxFreeMessages';
    } else if (currentLevel == MembershipLevel.gold) {
      return '🌟 Unlimited';
    } else {
      return '💎 Unlimited';
    }
  }

  void _handleInputChange(String text) {
    if (!_isConnected) return;
    
    if (text.isNotEmpty && !_isTyping) {
      _sendTypingIndicator(true);
    } else if (text.isEmpty && _isTyping) {
      _sendTypingIndicator(false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final premium = ref.watch(premiumStatusProvider);
    final themeNotifier = ref.watch(themeProvider);
    final isDarkMode = themeNotifier.isDarkMode;
    
    final currentUserLevel = premium.level;
    final canSendMessage = currentUserLevel != MembershipLevel.free || _freeMessageCount < _maxFreeMessages;
    final messageLimitText = currentUserLevel == MembershipLevel.free 
        ? '$_freeMessageCount/$_maxFreeMessages'
        : currentUserLevel == MembershipLevel.gold 
            ? '🌟 Unlimited'
            : '💎 Unlimited';

    // UPDATED: Increased opacity from 0.4 to 0.6 (20% less transparent)
    final modalBackground = isDarkMode 
        ? AppTheme.dark.scaffoldBackgroundColor.withOpacity(0.6) // CHANGED: 40% → 60% transparency
        : AppTheme.light.colorScheme.background.withOpacity(0.6); // CHANGED: 40% → 60% transparency

    final headerBackground = isDarkMode 
        ? AppTheme.dark.cardColor.withOpacity(0.6) // CHANGED: 40% → 60% transparency
        : AppTheme.light.colorScheme.primary.withOpacity(0.6); // CHANGED: 40% → 60% transparency

    final textColor = isDarkMode 
        ? Colors.white 
        : AppTheme.light.textTheme.bodyLarge!.color!;

    final secondaryTextColor = isDarkMode 
        ? Colors.white70 
        : AppTheme.light.textTheme.bodyLarge!.color!.withOpacity(0.7);

    final inputBackground = isDarkMode 
        ? Colors.white.withOpacity(0.1) 
        : AppTheme.light.colorScheme.surface;

    return Container(
      width: MediaQuery.of(context).size.width * 0.5,
      height: MediaQuery.of(context).size.height * 0.8,
      decoration: BoxDecoration(
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(20),
          bottomLeft: Radius.circular(20),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 0),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(20),
          bottomLeft: Radius.circular(20),
        ),
        child: BackdropFilter(
          filter: ColorFilter.mode(
            Colors.black.withOpacity(0.1),
            BlendMode.darken,
          ),
          child: Container(
            decoration: BoxDecoration(
              color: modalBackground,
            ),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: headerBackground,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(20),
                    ),
                    border: Border(
                      bottom: BorderSide(
                        color: isDarkMode ? Colors.white12 : Colors.grey[300]!,
                      ),
                    ),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Tooltip(
                            message: isDarkMode ? 'Switch to Light Mode' : 'Switch to Dark Mode',
                            child: IconButton(
                              icon: Icon(
                                isDarkMode ? Icons.light_mode : Icons.dark_mode,
                                color: isDarkMode ? Colors.amber : AppTheme.light.iconTheme.color,
                                size: 20,
                              ),
                              onPressed: () {
                                ref.read(themeProvider.notifier).toggleTheme();
                              },
                            ),
                          ),
                          
                          const SizedBox(width: 8),
                          
                          if (kDebugMode)
                            Tooltip(
                              message: 'Test Safety Handle Modal',
                              child: IconButton(
                                icon: Icon(Icons.bug_report, color: AppTheme.accentLavender, size: 20),
                                onPressed: () {
                                  print('🐛 Test button pressed - forcing modal display');
                                  _showSafetyHandleSetupModal();
                                },
                              ),
                            ),
                          
                          if (kDebugMode) const SizedBox(width: 8),
                          
                          Tooltip(
                            message: _safetyHandleEnabled 
                                ? 'Safety Handle Active - AfroDating Safety Monitoring'
                                : 'Set Up Safety Handle for Meetup Protection',
                            child: GestureDetector(
                              onTap: _toggleSafetyHandle,
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  color: _safetyHandleEnabled 
                                      ? Colors.green.withOpacity(0.2)
                                      : Colors.orange.withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: _safetyHandleEnabled ? Colors.green : Colors.orange,
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      _safetyHandleEnabled ? Icons.security : Icons.security_outlined,
                                      color: _safetyHandleEnabled ? Colors.green : Colors.orange,
                                      size: 16,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      'Safety Handle',
                                      style: TextStyle(
                                        color: _safetyHandleEnabled ? Colors.green : Colors.orange,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    if (!_safetyHandleEnabled)
                                      const Icon(Icons.arrow_drop_down, size: 16),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          
                          const Spacer(),
                          
                          Row(
                            children: [
                              Icon(
                                _isConnected ? Icons.wifi : Icons.wifi_off,
                                color: _isConnected ? Colors.green : Colors.red,
                                size: 16,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                _isConnected ? 'CONNECTED' : 'DISCONNECTED',
                                style: TextStyle(
                                  color: _isConnected ? Colors.green : Colors.red,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(width: 16),

                          // ADDED: Close button
                          Tooltip(
                            message: 'Close Chat',
                            child: IconButton(
                              icon: const Icon(Icons.close, color: Colors.white, size: 20),
                              onPressed: widget.onClose, // FIXED: Uses the onClose callback
                            ),
                          ),
                        ],
                      ),
                      
                      const SizedBox(height: 12),
                      
                      Row(
                        children: [
                          CircleAvatar(
                            backgroundImage: AssetImage(
                              widget.profile.profilePicture ?? 'assets/images/default_avatar.png'
                            ),
                            radius: 20,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  widget.profile.username ?? 'Unknown User',
                                  style: TextStyle(
                                    color: textColor,
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: _getMembershipColor(currentUserLevel).withOpacity(0.1),
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(
                                          color: _getMembershipColor(currentUserLevel),
                                        ),
                                      ),
                                      child: Text(
                                        _getMembershipBadge(currentUserLevel),
                                        style: TextStyle(
                                          color: _getMembershipColor(currentUserLevel),
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      _isConnected ? 'Online' : 'Offline',
                                      style: TextStyle(
                                        color: _isConnected ? Colors.green : Colors.grey,
                                        fontSize: 12,
                                      ),
                                    ),
                                    if (_isTyping) ...[
                                      const SizedBox(width: 8),
                                      Text(
                                        'typing...',
                                        style: TextStyle(
                                          color: Colors.orange,
                                          fontSize: 12,
                                          fontStyle: FontStyle.italic,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ],
                            ),
                          ),
                          
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: currentUserLevel == MembershipLevel.free 
                                  ? Colors.orange.withOpacity(0.2)
                                  : _getMembershipColor(currentUserLevel).withOpacity(0.2),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: currentUserLevel == MembershipLevel.free 
                                    ? Colors.orange 
                                    : _getMembershipColor(currentUserLevel),
                              ),
                            ),
                            child: Text(
                              messageLimitText,
                              style: TextStyle(
                                color: currentUserLevel == MembershipLevel.free 
                                    ? Colors.orange 
                                    : _getMembershipColor(currentUserLevel),
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                
                if (!_safetyHandleEnabled)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.orange.withOpacity(0.1),
                      border: Border(
                        bottom: BorderSide(color: Colors.orange.withOpacity(0.3)),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.warning_amber, color: Colors.orange, size: 16),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            '⚠️ IMPORTANT: Enable Safety Handle when arranging meetups. AfroDating monitors for criminal activity and ensures member safety.',
                            style: TextStyle(
                              color: Colors.orange,
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                            ),
                            maxLines: 2,
                          ),
                        ),
                      ],
                    ),
                  ),
                
                Expanded(
                  child: _messages.isEmpty && !_isTyping
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.chat_bubble_outline,
                                color: secondaryTextColor,
                                size: 48,
                              ),
                              const SizedBox(height: 16),
                              Text(
                                _isConnected ? 'Start a conversation!' : 'Connecting to chat...',
                                style: TextStyle(
                                  color: secondaryTextColor,
                                  fontSize: 16,
                                ),
                              ),
                              const SizedBox(height: 8),
                              if (!_isConnected)
                                ElevatedButton(
                                  onPressed: _initializeChat,
                                  child: const Text('Retry Connection'),
                                ),
                              if (!_safetyHandleEnabled && _isConnected)
                                Text(
                                  'Remember to enable Safety Handle before meeting',
                                  style: TextStyle(
                                    color: Colors.orange,
                                    fontSize: 12,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                            ],
                          ),
                        )
                      : Column(
                          children: [
                            if (_isTyping)
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                child: Row(
                                  children: [
                                    CircleAvatar(
                                      backgroundImage: AssetImage(
                                        widget.profile.profilePicture ?? 'assets/images/default_avatar.png'
                                      ),
                                      radius: 16,
                                    ),
                                    const SizedBox(width: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                                      decoration: BoxDecoration(
                                        color: isDarkMode ? Colors.white.withOpacity(0.1) : Colors.grey[300]!,
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Row(
                                        children: [
                                          Container(
                                            width: 8,
                                            height: 8,
                                            margin: const EdgeInsets.only(right: 4),
                                            decoration: BoxDecoration(
                                              color: Colors.grey,
                                              borderRadius: BorderRadius.circular(4),
                                            ),
                                          ),
                                          Container(
                                            width: 8,
                                            height: 8,
                                            margin: const EdgeInsets.only(right: 4),
                                            decoration: BoxDecoration(
                                              color: Colors.grey,
                                              borderRadius: BorderRadius.circular(4),
                                            ),
                                          ),
                                          Container(
                                            width: 8,
                                            height: 8,
                                            decoration: BoxDecoration(
                                              color: Colors.grey,
                                              borderRadius: BorderRadius.circular(4),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            Expanded(
                              child: ListView.builder(
                                controller: _scrollController,
                                padding: const EdgeInsets.all(16),
                                reverse: true,
                                itemCount: _messages.length,
                                itemBuilder: (context, index) {
                                  final message = _messages[index];
                                  return _buildMessageBubble(
                                    message, 
                                    isDarkMode, 
                                    textColor, 
                                    modalBackground,
                                    secondaryTextColor,
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                ),
                
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: headerBackground,
                    border: Border(
                      top: BorderSide(
                        color: isDarkMode ? Colors.white12 : Colors.grey[300]!,
                      ),
                    ),
                  ),
                  child: Column(
                    children: [
                      if (!_isConnected)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          decoration: BoxDecoration(
                            color: Colors.red.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.wifi_off, color: Colors.red, size: 16),
                              const SizedBox(width: 8),
                              Text(
                                'Connecting...',
                                style: TextStyle(
                                  color: Colors.red,
                                  fontSize: 12,
                                ),
                              ),
                              const SizedBox(width: 16),
                              TextButton(
                                onPressed: _initializeChat,
                                style: TextButton.styleFrom(
                                  padding: EdgeInsets.zero,
                                  minimumSize: Size.zero,
                                ),
                                child: Text(
                                  'Retry',
                                  style: TextStyle(
                                    color: Colors.red,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _messageController,
                              style: TextStyle(color: textColor),
                              decoration: InputDecoration(
                                hintText: !_isConnected
                                    ? 'Connecting to chat...'
                                    : !canSendMessage
                                        ? 'Upgrade to send more messages'
                                        : 'Type a message...',
                                hintStyle: TextStyle(
                                  color: !_isConnected
                                      ? Colors.red
                                      : !canSendMessage
                                          ? Colors.orange
                                          : secondaryTextColor,
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(25),
                                  borderSide: BorderSide.none,
                                ),
                                filled: true,
                                fillColor: inputBackground,
                                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                              ),
                              onChanged: _handleInputChange,
                              onSubmitted: (_) => _sendMessage(),
                              enabled: _isConnected && canSendMessage,
                            ),
                          ),
                          const SizedBox(width: 8),
                          CircleAvatar(
                            backgroundColor: (!_isConnected || !canSendMessage)
                                ? Colors.grey
                                : AppTheme.dark.colorScheme.secondary, // Use the pink accent color
                            child: IconButton(
                              icon: const Icon(Icons.send, color: Colors.white, size: 20),
                              onPressed: (!_isConnected || !canSendMessage)
                                  ? () {
                                      if (!_isConnected) {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          const SnackBar(
                                            content: Text('Please wait for connection...'),
                                            backgroundColor: Colors.red,
                                          ),
                                        );
                                      } else if (!canSendMessage) {
                                        widget.onPaymentRequired?.call();
                                      }
                                    }
                                  : _sendMessage,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMessageBubble(
    ChatMessage message, 
    bool isDarkMode, 
    Color textColor, 
    Color modalBackground,
    Color secondaryTextColor,
  ) {
    final isMe = message.senderId == 'current-user';
    final isSystem = message.messageType == MessageType.system || 
                    message.messageType == MessageType.safetyHandleActivated ||
                    message.messageType == MessageType.safetyAlert;

    if (isSystem) {
      return Container(
        margin: const EdgeInsets.symmetric(vertical: 8),
        child: Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: _getSystemMessageColor(message.messageType).withOpacity(0.1),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: _getSystemMessageColor(message.messageType).withOpacity(0.3)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(_getSystemMessageIcon(message.messageType), 
                     color: _getSystemMessageColor(message.messageType), 
                     size: 14),
                const SizedBox(width: 8),
                Text(
                  message.content,
                  style: TextStyle(
                    color: _getSystemMessageColor(message.messageType),
                    fontSize: 12,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }
    
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!isMe)
            CircleAvatar(
              backgroundImage: AssetImage(
                widget.profile.profilePicture ?? 'assets/images/default_avatar.png'
              ),
              radius: 16,
            ),
          const SizedBox(width: 8),
          Flexible(
            child: Column(
              crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    color: isMe 
                      ? AppTheme.dark.colorScheme.secondary // Use the pink accent color
                      : (isDarkMode ? Colors.white.withOpacity(0.1) : Colors.grey[300]!),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    message.content,
                    style: TextStyle(
                      color: isMe ? Colors.white : textColor,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _formatTime(message.timestamp),
                      style: TextStyle(
                        color: secondaryTextColor,
                        fontSize: 10,
                      ),
                    ),
                    if (isMe) ...[
                      const SizedBox(width: 4),
                      Icon(
                        _getMessageStatusIcon(message.status),
                        color: _getMessageStatusColor(message.status),
                        size: 12,
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          if (isMe)
            const SizedBox(width: 8),
          if (isMe)
            CircleAvatar(
              backgroundImage: const AssetImage('assets/images/default_avatar.png'),
              radius: 16,
            ),
        ],
      ),
    );
  }

  Color _getSystemMessageColor(MessageType messageType) {
    switch (messageType) {
      case MessageType.safetyHandleActivated:
        return Colors.green;
      case MessageType.safetyAlert:
        return Colors.red;
      case MessageType.paymentRequired:
        return Colors.orange;
      default:
        return Colors.blue;
    }
  }

  IconData _getSystemMessageIcon(MessageType messageType) {
    switch (messageType) {
      case MessageType.safetyHandleActivated:
        return Icons.security;
      case MessageType.safetyAlert:
        return Icons.warning;
      case MessageType.paymentRequired:
        return Icons.payment;
      default:
        return Icons.info;
    }
  }

  IconData _getMessageStatusIcon(MessageStatus status) {
    switch (status) {
      case MessageStatus.sent:
        return Icons.check;
      case MessageStatus.delivered:
        return Icons.done_all;
      case MessageStatus.read:
        return Icons.done_all;
      case MessageStatus.failed:
        return Icons.error;
    }
  }

  Color _getMessageStatusColor(MessageStatus status) {
    switch (status) {
      case MessageStatus.sent:
        return Colors.grey;
      case MessageStatus.delivered:
        return Colors.grey;
      case MessageStatus.read:
        return Colors.blue;
      case MessageStatus.failed:
        return Colors.red;
    }
  }

  String _formatTime(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);
    
    if (difference.inMinutes < 1) {
      return 'now';
    } else if (difference.inHours < 1) {
      return '${difference.inMinutes}m';
    } else if (difference.inDays < 1) {
      return '${difference.inHours}h';
    } else {
      return '${timestamp.day}/${timestamp.month}';
    }
  }

  @override
  void dispose() {
    print('🔒 ChatModal dispose called');
    _messageController.dispose();
    _scrollController.dispose();
    _messageSubscription?.cancel();
    _eventSubscription?.cancel();
    super.dispose();
  }
}

class _SafetyFeatureItem extends StatelessWidget {
  final IconData icon;
  final String text;

  const _SafetyFeatureItem({
    required this.icon,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Colors.orange, size: 16),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 14),
            ),
          ),
        ],
      )
      );
  }
}