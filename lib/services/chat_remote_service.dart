import 'dart:async';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../core/supabase_client.dart';

/// 聊天消息模型
class ChatMessage {
  final String id;
  final String senderId;
  final String? receiverId;
  final String? groupId;
  final String content;
  final String messageType;
  final String status;
  final DateTime createdAt;
  final String? imageUrl;

  ChatMessage({
    required this.id,
    required this.senderId,
    this.receiverId,
    this.groupId,
    required this.content,
    this.messageType = 'text',
    this.status = 'sent',
    required this.createdAt,
    this.imageUrl,
  });

  factory ChatMessage.fromMap(Map<String, dynamic> map) {
    return ChatMessage(
      id: map['id'] as String,
      senderId: map['sender_id'] as String,
      receiverId: map['receiver_id'] as String?,
      groupId: map['group_id'] as String?,
      content: map['content'] as String,
      messageType: map['message_type'] as String? ?? 'text',
      status: map['status'] as String? ?? 'sent',
      createdAt: DateTime.parse(map['created_at'] as String),
      imageUrl: map['image_url'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'sender_id': senderId,
      'receiver_id': receiverId,
      'group_id': groupId,
      'content': content,
      'message_type': messageType,
      'status': status,
      'created_at': createdAt.toIso8601String(),
      'image_url': imageUrl,
    };
  }
}

/// 联系人模型
class Contact {
  final String id;
  final String userId;
  final String friendUserId;
  final String name;
  final String? avatar;
  final String? signature;
  final String? groupId;
  final String? lastMessage;
  final DateTime? lastMessageTime;
  final int unreadCount;

  Contact({
    required this.id,
    required this.userId,
    required this.friendUserId,
    required this.name,
    this.avatar,
    this.signature,
    this.groupId,
    this.lastMessage,
    this.lastMessageTime,
    this.unreadCount = 0,
  });

  factory Contact.fromMap(Map<String, dynamic> map) {
    return Contact(
      id: map['id'] as String,
      userId: map['user_id'] as String,
      friendUserId: map['friend_user_id'] as String,
      name: map['name'] as String,
      avatar: map['avatar'] as String?,
      signature: map['signature'] as String?,
      groupId: map['group_id'] as String?,
      lastMessage: map['last_message'] as String?,
      lastMessageTime: map['last_message_time'] != null 
          ? DateTime.parse(map['last_message_time'] as String) 
          : null,
      unreadCount: (map['unread_count'] as int?) ?? 0,
    );
  }
}

/// 聊天数据远程服务 - 与Supabase数据库交互
class ChatRemoteService {
  SupabaseClient get _client => SupabaseService.instance.client;

  // ========== 好友分组 ==========

  /// 获取用户的好友分组
  Future<List<Map<String, dynamic>>> getFriendGroups() async {
    try {
      final userId = _client.auth.currentUser?.id;
      if (userId == null) return [];

      final response = await _client
          .from('friend_groups')
          .select()
          .eq('user_id', userId)
          .order('sort_order');

      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      throw Exception('获取好友分组失败: $e');
    }
  }

  /// 创建好友分组
  Future<void> createFriendGroup(String name) async {
    try {
      final userId = _client.auth.currentUser?.id;
      if (userId == null) return;

      await _client.from('friend_groups').insert({
        'user_id': userId,
        'name': name,
      });
    } catch (e) {
      throw Exception('创建好友分组失败: $e');
    }
  }

  /// 删除好友分组
  Future<void> deleteFriendGroup(String groupId) async {
    try {
      await _client.from('friend_groups').delete().eq('id', groupId);
    } catch (e) {
      throw Exception('删除好友分组失败: $e');
    }
  }

  /// 重命名好友分组
  Future<void> renameFriendGroup(String groupId, String newName) async {
    try {
      await _client.from('friend_groups').update({'name': newName}).eq('id', groupId);
    } catch (e) {
      throw Exception('重命名好友分组失败: $e');
    }
  }

  // ========== 联系人 ==========

  /// 获取用户的所有联系人
  Future<List<Map<String, dynamic>>> getContacts() async {
    try {
      final userId = _client.auth.currentUser?.id;
      if (userId == null) return [];

      final response = await _client
          .from('contacts')
          .select('*, friend_groups(name)')
          .eq('user_id', userId)
          .order('last_message_time', ascending: false);

      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      throw Exception('获取联系人失败: $e');
    }
  }

  /// 获取会话列表
  Future<List<Contact>> getConversations() async {
    try {
      final userId = _client.auth.currentUser?.id;
      if (userId == null) return [];

      final response = await _client
          .from('contacts')
          .select()
          .eq('user_id', userId)
          .order('last_message_time', ascending: false);

      return response.map((map) => Contact.fromMap(map)).toList();
    } catch (e) {
      throw Exception('获取会话列表失败: $e');
    }
  }

  /// 添加联系人
  Future<void> addContact({
    required String name,
    String? avatar,
    String? signature,
    String? groupId,
  }) async {
    try {
      final userId = _client.auth.currentUser?.id;
      if (userId == null) return;

      await _client.from('contacts').insert({
        'user_id': userId,
        'name': name,
        'avatar': avatar,
        'signature': signature,
        'group_id': groupId,
      });
    } catch (e) {
      throw Exception('添加联系人失败: $e');
    }
  }

  /// 更新联系人
  Future<void> updateContact(String contactId, Map<String, dynamic> data) async {
    try {
      await _client.from('contacts').update(data).eq('id', contactId);
    } catch (e) {
      throw Exception('更新联系人失败: $e');
    }
  }

  /// 删除联系人
  Future<void> deleteContact(String contactId) async {
    try {
      await _client.from('contacts').delete().eq('id', contactId);
    } catch (e) {
      throw Exception('删除联系人失败: $e');
    }
  }

  /// 将联系人移到指定分组
  Future<void> moveContactToGroup(String contactId, String groupId) async {
    try {
      await _client.from('contacts').update({'group_id': groupId}).eq('id', contactId);
    } catch (e) {
      throw Exception('移动联系人失败: $e');
    }
  }

  // ========== 群聊 ==========

  /// 获取用户加入的群聊
  Future<List<Map<String, dynamic>>> getGroups() async {
    try {
      final userId = _client.auth.currentUser?.id;
      if (userId == null) return [];

      final response = await _client
          .from('chat_groups')
          .select('*, group_members(count)')
          .eq('group_members.user_id', userId);

      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      throw Exception('获取群聊失败: $e');
    }
  }

  /// 创建群聊
  Future<String> createGroup({
    required String name,
    String? description,
    List<String>? memberIds,
  }) async {
    try {
      final userId = _client.auth.currentUser?.id;
      if (userId == null) return '';

      final groupResponse = await _client.from('chat_groups').insert({
        'name': name,
        'description': description,
        'creator_id': userId,
      }).select().single();

      final groupId = groupResponse['id'];

      // 添加创建者为成员
      await _client.from('group_members').insert({
        'group_id': groupId,
        'user_id': userId,
        'role': 'admin',
      });

      // 添加其他成员
      if (memberIds != null && memberIds.isNotEmpty) {
        final members = memberIds.map((id) => {
          'group_id': groupId,
          'user_id': id,
          'role': 'member',
        }).toList();
        await _client.from('group_members').insert(members);
      }

      return groupId;
    } catch (e) {
      throw Exception('创建群聊失败: $e');
    }
  }

  /// 获取群组成员
  Future<List<Map<String, dynamic>>> getGroupMembers(String groupId) async {
    try {
      final response = await _client
          .from('group_members')
          .select('*, profiles(nickname, avatar)')
          .eq('group_id', groupId);

      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      throw Exception('获取群组成员失败: $e');
    }
  }

  /// 添加群成员
  Future<void> addGroupMember(String groupId, String userId) async {
    try {
      await _client.from('group_members').insert({
        'group_id': groupId,
        'user_id': userId,
      });
    } catch (e) {
      throw Exception('添加群成员失败: $e');
    }
  }

  /// 退出群聊
  Future<void> leaveGroup(String groupId) async {
    try {
      final userId = _client.auth.currentUser?.id;
      if (userId == null) return;

      await _client.from('group_members').delete()
          .eq('group_id', groupId)
          .eq('user_id', userId);
    } catch (e) {
      throw Exception('退出群聊失败: $e');
    }
  }

  // ========== 消息 ==========

  /// 获取消息
  Future<List<ChatMessage>> getMessages({
    String? contactId,
    String? groupId,
    int limit = 50,
  }) async {
    try {
      final userId = _client.auth.currentUser?.id;
      if (userId == null) return [];

      List<Map<String, dynamic>> response;

      if (contactId != null) {
        // 私聊：按 sender_id + receiver_id 双向查询
        final sentResponse = await _client
            .from('chat_messages')
            .select()
            .eq('sender_id', userId)
            .eq('receiver_id', contactId)
            .order('created_at', ascending: true)
            .limit(limit);

        final receivedResponse = await _client
            .from('chat_messages')
            .select()
            .eq('sender_id', contactId)
            .eq('receiver_id', userId)
            .order('created_at', ascending: true)
            .limit(limit);

        final allMessages = [
          ...List<Map<String, dynamic>>.from(sentResponse),
          ...List<Map<String, dynamic>>.from(receivedResponse),
        ];
        allMessages.sort((a, b) =>
            DateTime.parse(a['created_at'] as String).compareTo(DateTime.parse(b['created_at'] as String)));
        response = allMessages.take(limit).toList();
      } else if (groupId != null) {
        // 群聊：按 group_id 查询
        response = await _client
            .from('chat_messages')
            .select()
            .eq('group_id', groupId)
            .order('created_at', ascending: true)
            .limit(limit);
      } else {
        return [];
      }

      return response.map((map) => ChatMessage.fromMap(map)).toList();
    } catch (e) {
      throw Exception('获取消息失败: $e');
    }
  }

  /// 发送消息
  Future<ChatMessage> sendMessage({
    required String content,
    String messageType = 'text',
    String? receiverId,
    String? groupId,
    String? imageUrl,
  }) async {
    try {
      final userId = _client.auth.currentUser?.id;
      if (userId == null) throw Exception('用户未登录');

      // 如果 group_id 不为空，receiver_id 设为 null；反之亦然
      final Map<String, dynamic> messageData = {
        'sender_id': userId,
        'content': content,
        'message_type': messageType,
        'status': 'sent',
        'image_url': imageUrl,
      };

      if (groupId != null) {
        messageData['group_id'] = groupId;
        messageData['receiver_id'] = null;
      } else if (receiverId != null) {
        messageData['receiver_id'] = receiverId;
        messageData['group_id'] = null;
      } else {
        throw Exception('必须指定 receiverId 或 groupId');
      }

      final response = await _client.from('chat_messages')
          .insert(messageData)
          .select()
          .single();

      // 更新联系人的最后消息（仅私聊）
      if (receiverId != null) {
        await _client.from('contacts').update({
          'last_message': content,
          'last_message_time': DateTime.now().toIso8601String(),
        }).eq('friend_user_id', receiverId).eq('user_id', userId);
      }

      return ChatMessage.fromMap(response);
    } catch (e) {
      throw Exception('发送消息失败: $e');
    }
  }

  /// 标记消息为已读
  Future<void> markAsRead({
    String? contactId,
    String? groupId,
  }) async {
    try {
      final userId = _client.auth.currentUser?.id;
      if (userId == null) return;

      if (contactId != null) {
        // 私聊：更新 sender_id + receiver_id 匹配的消息
        await _client.from('chat_messages').update({'status': 'read'})
            .eq('sender_id', contactId)
            .eq('receiver_id', userId);
      } else if (groupId != null) {
        // 群聊：更新 group_id 匹配的消息
        await _client.from('chat_messages').update({'status': 'read'})
            .eq('group_id', groupId)
            .neq('sender_id', userId); // 不标记自己发送的消息
      }
    } catch (e) {
      throw Exception('标记消息为已读失败: $e');
    }
  }

  /// 订阅新消息
  Stream<List<ChatMessage>> subscribeToMessages() {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return const Stream.empty();

    final controller = StreamController<List<ChatMessage>>();
    
    final subscription = _client
        .channel('chat_messages')
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'chat_messages',
          callback: (payload) {
            final record = payload.newRecord;
            if (record != null) {
              final message = ChatMessage.fromMap(record);
              // 过滤当前用户的消息
              if (message.senderId == userId || 
                  message.receiverId == userId || 
                  (message.groupId != null)) {
                // 对于群聊消息，需要检查用户是否在群组中
                if (message.groupId != null) {
                  _isUserInGroup(userId, message.groupId!).then((isInGroup) {
                    if (isInGroup) {
                      controller.add([message]);
                    }
                  });
                } else {
                  controller.add([message]);
                }
              }
            }
          },
        )
        .subscribe();

    // 返回stream
    return controller.stream;
  }

  /// 检查用户是否在群组中
  Future<bool> _isUserInGroup(String userId, String groupId) async {
    try {
      final response = await _client
          .from('group_members')
          .select()
          .eq('group_id', groupId)
          .eq('user_id', userId)
          .limit(1);
      
      return response.isNotEmpty;
    } catch (e) {
      return false;
    }
  }

  /// 搜索消息
  Future<List<Map<String, dynamic>>> searchMessages(String keyword) async {
    try {
      final userId = _client.auth.currentUser?.id;
      if (userId == null) return [];

      final response = await _client
          .from('chat_messages')
          .select()
          .or('and(sender_id.eq.$userId,content.ilike.%$keyword%),and(receiver_id.eq.$userId,content.ilike.%$keyword%),and(group_id.isnot.null,content.ilike.%$keyword%)')
          .order('created_at', ascending: false)
          .limit(100);

      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      throw Exception('搜索消息失败: $e');
    }
  }
}
