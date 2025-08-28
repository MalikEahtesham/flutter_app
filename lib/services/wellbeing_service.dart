import 'dart:math';

enum WellbeingMessageType {
  health,
  reminder,
  tip,
  alert,
}

class WellbeingMessage {
  final String id;
  final String content;
  final WellbeingMessageType type;
  final DateTime createdAt;
  final bool isRead;

  const WellbeingMessage({
    required this.id,
    required this.content,
    required this.type,
    required this.createdAt,
    this.isRead = false,
  });

  WellbeingMessage copyWith({
    String? id,
    String? content,
    WellbeingMessageType? type,
    DateTime? createdAt,
    bool? isRead,
  }) {
    return WellbeingMessage(
      id: id ?? this.id,
      content: content ?? this.content,
      type: type ?? this.type,
      createdAt: createdAt ?? this.createdAt,
      isRead: isRead ?? this.isRead,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'content': content,
      'type': type.name,
      'createdAt': createdAt.toIso8601String(),
      'isRead': isRead,
    };
  }

  factory WellbeingMessage.fromJson(Map<String, dynamic> json) {
    return WellbeingMessage(
      id: json['id'] as String,
      content: json['content'] as String,
      type: WellbeingMessageType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => WellbeingMessageType.tip,
      ),
      createdAt: DateTime.parse(json['createdAt'] as String),
      isRead: json['isRead'] as bool? ?? false,
    );
  }
}

class WellbeingService {
  static const List<String> _healthTips = [
    'Stay hydrated by drinking at least 8 glasses of water daily',
    'Take a 10-minute walk after meals to aid digestion',
    'Practice deep breathing exercises to reduce stress',
    'Aim for 7-9 hours of quality sleep each night',
    'Eat a variety of colorful fruits and vegetables',
    'Limit screen time before bedtime for better sleep',
    'Regular hand washing prevents many illnesses',
    'Maintain good posture while working at your desk',
  ];

  static const List<String> _healthReminders = [
    'Remember to take your daily vitamins',
    'Schedule your annual health checkup',
    'Don\'t forget to stretch during long work sessions',
    'Time for your weekly exercise routine',
    'Check your blood pressure regularly',
    'Update your emergency contact information',
    'Review your medication schedule with your doctor',
    'Book your dental cleaning appointment',
  ];

  static const List<String> _healthAlerts = [
    'High pollen count today - take precautions if you have allergies',
    'Flu season is approaching - consider getting vaccinated',
    'Heat wave warning - stay cool and hydrated',
    'Air quality is poor today - limit outdoor activities',
    'Cold weather alert - dress warmly and protect exposed skin',
  ];

  static const List<String> _generalHealth = [
    'Your mental health is just as important as your physical health',
    'Small daily habits can lead to big health improvements',
    'Listen to your body and rest when you need to',
    'A balanced diet is key to maintaining good health',
    'Regular exercise boosts both mood and energy levels',
    'Preventive care is the best investment in your health',
    'Stay connected with friends and family for emotional wellbeing',
    'Manage stress through relaxation techniques and hobbies',
  ];

  /// Simulate network delay
  Future<void> _delay() async {
    await Future.delayed(Duration(milliseconds: 500 + Random().nextInt(1000)));
  }

  /// Get dynamic wellbeing messages
  Future<List<WellbeingMessage>> getWellbeingMessages({int count = 3}) async {
    await _delay();

    final random = Random();
    final messages = <WellbeingMessage>[];
    final now = DateTime.now();

    // Generate random messages from different categories
    for (int i = 0; i < count; i++) {
      final messageType = WellbeingMessageType.values[random.nextInt(WellbeingMessageType.values.length)];
      String content;

      switch (messageType) {
        case WellbeingMessageType.health:
          content = _generalHealth[random.nextInt(_generalHealth.length)];
          break;
        case WellbeingMessageType.reminder:
          content = _healthReminders[random.nextInt(_healthReminders.length)];
          break;
        case WellbeingMessageType.tip:
          content = _healthTips[random.nextInt(_healthTips.length)];
          break;
        case WellbeingMessageType.alert:
          content = _healthAlerts[random.nextInt(_healthAlerts.length)];
          break;
      }

      messages.add(WellbeingMessage(
        id: 'msg_${now.millisecondsSinceEpoch}_$i',
        content: content,
        type: messageType,
        createdAt: now.subtract(Duration(hours: random.nextInt(24))),
      ));
    }

    // Sort by creation time (newest first)
    messages.sort((a, b) => b.createdAt.compareTo(a.createdAt));

    return messages;
  }

  /// Get personalized messages based on user profile
  Future<List<WellbeingMessage>> getPersonalizedMessages({
    required String userId,
    int count = 5,
  }) async {
    await _delay();

    // In a real app, this would fetch personalized messages based on:
    // - User's health conditions
    // - Medication schedules
    // - Appointment reminders
    // - Health goals and progress
    // - Seasonal health tips
    // - Location-based health alerts

    return getWellbeingMessages(count: count);
  }

  /// Mark message as read
  Future<void> markMessageAsRead(String messageId) async {
    await _delay();
    // In a real app, this would update the message status in the backend
  }

  /// Get unread message count
  Future<int> getUnreadMessageCount({required String userId}) async {
    await _delay();
    
    // Mock unread count
    return Random().nextInt(5);
  }

  /// Get health tips by category
  Future<List<WellbeingMessage>> getHealthTipsByCategory({
    required WellbeingMessageType category,
    int count = 10,
  }) async {
    await _delay();

    final random = Random();
    final messages = <WellbeingMessage>[];
    final now = DateTime.now();

    List<String> sourceList;
    switch (category) {
      case WellbeingMessageType.health:
        sourceList = _generalHealth;
        break;
      case WellbeingMessageType.reminder:
        sourceList = _healthReminders;
        break;
      case WellbeingMessageType.tip:
        sourceList = _healthTips;
        break;
      case WellbeingMessageType.alert:
        sourceList = _healthAlerts;
        break;
    }

    final selectedMessages = sourceList.take(count).toList();
    
    for (int i = 0; i < selectedMessages.length; i++) {
      messages.add(WellbeingMessage(
        id: 'cat_${category.name}_${now.millisecondsSinceEpoch}_$i',
        content: selectedMessages[i],
        type: category,
        createdAt: now.subtract(Duration(hours: random.nextInt(168))), // Within a week
      ));
    }

    return messages;
  }

  /// Refresh messages (simulate pull-to-refresh)
  Future<List<WellbeingMessage>> refreshMessages({int count = 3}) async {
    await _delay();
    return getWellbeingMessages(count: count);
  }
}
