import 'package:flutter/material.dart';
import 'package:flutter_contacts/flutter_contacts.dart';
import 'package:sanaa_artl/core/services/connectivity_service.dart';
import 'package:sanaa_artl/core/services/notification_service.dart';
import 'package:sanaa_artl/core/utils/database/database_constants.dart';
import 'package:sanaa_artl/core/utils/database/database_helper.dart';

import '../models/chat_model.dart';

class ChatProvider extends ChangeNotifier {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  List<Conversation> _conversations = [];
  List<ChatMessage> _currentMessages = [];
  bool _isLoading = false;

  // المتغيرات الجديدة للفلاتر
  List<Conversation> _availableUsers = [];
  String _activeUserFilter = 'followers'; // الفلتر الافتراضي

  List<Conversation> get conversations => _conversations;
  List<ChatMessage> get currentMessages => _currentMessages;
  bool get isLoading => _isLoading;
  List<Conversation> get availableUsers => _availableUsers;
  String get activeUserFilter => _activeUserFilter;

  ChatProvider() {
    _setupConnectivityListener();
  }

  void _setupConnectivityListener() {
    ConnectivityService().isConnected.addListener(() {
      if (ConnectivityService().isConnected.value) {
        syncPendingMessages();
      }
    });
  }

  Future<void> setUserFilter(String filterId) async {
    _activeUserFilter = filterId;
    await loadAvailableUsers(); // إعادة تحميل القائمة بناءً على الفلتر المختار
  }

  Future<void> loadConversations() async {
    _isLoading = true;
    notifyListeners();

    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      DatabaseConstants.tableConversations,
      orderBy: '${DatabaseConstants.colUpdatedAt} DESC',
    );

    _conversations = maps.map((map) => Conversation.fromMap(map)).toList();
    _isLoading = false;
    notifyListeners();
  }

  Future<void> loadMessages(int conversationId) async {
    _isLoading = true;
    notifyListeners();

    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      DatabaseConstants.tableMessages,
      where: '${DatabaseConstants.colConversationId} = ?',
      whereArgs: [conversationId],
      orderBy: '${DatabaseConstants.colTimestamp} ASC',
    );

    _currentMessages = maps.map((map) => ChatMessage.fromMap(map)).toList();
    _isLoading = false;
    notifyListeners();
  }

  Future<void> sendMessage({
    required String receiverId,
    required String receiverName,
    String? receiverImage,
    required String senderId,
    required String text,
  }) async {
    final db = await _dbHelper.database;
    final now = DateTime.now();

    final List<Map<String, dynamic>> existing = await db.query(
      DatabaseConstants.tableConversations,
      where: '${DatabaseConstants.colReceiverId} = ?',
      whereArgs: [receiverId],
    );

    int conversationId;
    if (existing.isEmpty) {
      conversationId = await db.insert(DatabaseConstants.tableConversations, {
        DatabaseConstants.colReceiverId: receiverId,
        DatabaseConstants.colReceiverName: receiverName,
        DatabaseConstants.colReceiverImage: receiverImage,
        DatabaseConstants.colLastMessage: text,
        DatabaseConstants.colLastMessageTime: now.toIso8601String(),
        DatabaseConstants.colCreatedAt: now.toIso8601String(),
        DatabaseConstants.colUpdatedAt: now.toIso8601String(),
      });
    } else {
      conversationId = existing.first[DatabaseConstants.colId];
      await db.update(
        DatabaseConstants.tableConversations,
        {
          DatabaseConstants.colLastMessage: text,
          DatabaseConstants.colLastMessageTime: now.toIso8601String(),
          DatabaseConstants.colUpdatedAt: now.toIso8601String(),
        },
        where: '${DatabaseConstants.colId} = ?',
        whereArgs: [conversationId],
      );
    }

    final isOnline = await ConnectivityService().checkCurrentStatus();

    final message = ChatMessage(
      conversationId: conversationId,
      senderId: senderId,
      messageText: text,
      timestamp: now,
      syncStatus: isOnline ? 'synced' : 'pending',
    );

    if (!isOnline) {
      await NotificationService().showNotification(
        id: 2,
        title: 'جاري الانتظار للإرسال',
        body: 'سيتم إرسال الرسالة عند الاتصال بالانترنت',
        isPersistent: true,
      );
    }

    await db.insert(DatabaseConstants.tableMessages, message.toMap());
    await loadConversations();

    if (_currentMessages.isEmpty ||
        (_currentMessages.isNotEmpty &&
            _currentMessages.first.conversationId == conversationId)) {
      await loadMessages(conversationId);
    }
  }

  Future<void> deleteConversation(int id) async {
    final db = await _dbHelper.database;
    await db.delete(
      DatabaseConstants.tableConversations,
      where: '${DatabaseConstants.colId} = ?',
      whereArgs: [id],
    );
    await loadConversations();
  }

  Future<void> syncPendingMessages() async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      DatabaseConstants.tableMessages,
      where: 'sync_status = ?',
      whereArgs: ['pending'],
    );

    final pending = maps.map((map) => ChatMessage.fromMap(map)).toList();
    if (pending.isEmpty) return;

    for (var msg in pending) {
      try {
        await Future.delayed(const Duration(seconds: 1));
        await db.update(
          DatabaseConstants.tableMessages,
          {'sync_status': 'synced'},
          where: 'id = ?',
          whereArgs: [msg.id],
        );

        if (_currentMessages.any((m) => m.id == msg.id)) {
          await loadMessages(msg.conversationId);
        }

        await NotificationService().showNotification(
          id: msg.id ?? 999,
          title: 'تم إرسال الرسالة ✅',
          body: 'تم إرسال رسالتك: "${msg.messageText}"',
        );
        await NotificationService().cancelNotification(2);
      } catch (e) {}
    }
    await loadConversations();
  }

  // --- تحميل المستخدمين بناءً على الفلتر (بيانات تجريبية) ---
  Future<void> loadAvailableUsers() async {
    _isLoading = true;
    _availableUsers = [];
    notifyListeners();

    final now = DateTime.now();

    if (_activeUserFilter == 'followers') {
      _availableUsers = [
        Conversation(
          receiverId: "101",
          receiverName: "أحمد علي (متابع)",
          createdAt: now,
          updatedAt: now,
        ),
        Conversation(
          receiverId: "102",
          receiverName: "يسرى هاشم (متابع)",
          createdAt: now,
          updatedAt: now,
        ),
      ];
    } else if (_activeUserFilter == 'following') {
      _availableUsers = [
        Conversation(
          receiverId: "201",
          receiverName: "سارة محمد (تتابعها)",
          createdAt: now,
          updatedAt: now,
        ),
        Conversation(
          receiverId: "202",
          receiverName: "مؤسسة صنعاء (تتابعها)",
          createdAt: now,
          updatedAt: now,
        ),
      ];
    } else if (_activeUserFilter == 'contacts') {
      try {
        if (await FlutterContacts.requestPermission()) {
          // جلب جهات الاتصال التي لديها أرقام هواتف بسرعة بدون جلب الصور
          final contacts = await FlutterContacts.getContacts(
            withProperties: true,
            withPhoto:
                false, // تعيين هذا إلى false لإيقاف جلب الصور وتسريع العملية
          );

          _availableUsers = contacts
              .where((c) => c.phones.isNotEmpty)
              .map(
                (c) => Conversation(
                  receiverId: c.id,
                  receiverName: c.displayName,
                  receiverImage: null, // يمكن تطويره لاحقاً لجلب الصورة
                  createdAt: now,
                  updatedAt: now,
                ),
              )
              .toList();
        }
      } catch (e) {
        debugPrint('Error fetching real contacts: $e');
        // في حالة الخطأ يمكن البقاء على القائمة فارغة أو إظهار رسالة
      }
    }

    _isLoading = false;
    notifyListeners();
  }
}
