import 'package:flutter/material.dart';
import '../models/chat_models.dart';

/// 聊天服务 - 提供完整聊天功能
class ChatService {
  static ChatService? _instance;
  static ChatService get instance => _instance ??= ChatService._();

  ChatService._();

  // 当前用户ID
  String get currentUserId => 'user_001';
  String get currentUserName => '当前用户';
  String get currentUserAvatar => '';

  // 好友分组列表
  final List<FriendGroup> _friendGroups = [
    FriendGroup(id: 'group_1', name: '家人', friends: []),
    FriendGroup(id: 'group_2', name: '同事', friends: []),
    FriendGroup(id: 'group_3', name: '运动伙伴', friends: []),
    FriendGroup(id: 'group_4', name: '同学', friends: []),
  ];

  // 好友列表
  final List<Contact> _allFriends = [];

  // 群聊列表
  final List<Group> _groups = [];

  // 消息缓存
  final Map<String, List<Message>> _messagesCache = {};

  // 搜索历史
  final List<String> _searchHistory = [];

  // ==================== 好友分组管理 ====================

  /// 获取所有好友分组
  List<FriendGroup> getFriendGroups() {
    return _friendGroups.map((g) {
      final friends = _allFriends.where((f) => f.groupId == g.id).toList();
      return g.copyWith(friends: friends);
    }).toList();
  }

  /// 获取所有分组（包括未分组）
  List<FriendGroup> getAllGroups() {
    return _friendGroups;
  }

  /// 添加好友分组
  void addFriendGroup(String name) {
    final id = 'group_${DateTime.now().millisecondsSinceEpoch}';
    _friendGroups.add(FriendGroup(id: id, name: name, friends: []));
  }

  /// 删除好友分组（好友会移到未分组）
  void deleteFriendGroup(String groupId) {
    _friendGroups.removeWhere((g) => g.id == groupId);
    // 将该分组的好友移到第一个分组
    if (_friendGroups.isNotEmpty) {
      for (var friend in _allFriends) {
        if (friend.groupId == groupId) {
          friend.groupId = _friendGroups.first.id;
        }
      }
    }
  }

  /// 重命名好友分组
  void renameFriendGroup(String groupId, String newName) {
    final index = _friendGroups.indexWhere((g) => g.id == groupId);
    if (index != -1) {
      _friendGroups[index] = _friendGroups[index].copyWith(name: newName);
    }
  }

  /// 添加好友
  void addFriend(Contact contact, {String? groupId}) {
    final newContact = contact.copyWith(
      groupId: groupId ?? _friendGroups.first.id,
      lastMessageTime: DateTime.now(),
    );
    _allFriends.add(newContact);
  }

  /// 删除好友
  void removeFriend(String friendId) {
    _allFriends.removeWhere((f) => f.id == friendId);
  }

  /// 将好友移到指定分组
  void moveFriendToGroup(String friendId, String newGroupId) {
    final index = _allFriends.indexWhere((f) => f.id == friendId);
    if (index != -1) {
      _allFriends[index] = _allFriends[index].copyWith(groupId: newGroupId);
    }
  }

  /// 获取所有好友
  List<Contact> getAllFriends() => _allFriends;

  /// 获取好友列表（用于聊天）
  List<Contact> getContacts() => _allFriends;

  // ==================== 群聊管理 ====================

  /// 获取群聊列表
  List<Group> getGroups() => _groups;

  /// 创建群聊
  Group createGroup(String name, {String? description, List<String>? memberIds}) {
    final id = 'group_${DateTime.now().millisecondsSinceEpoch}';
    final members = memberIds ?? [];
    final group = Group(
      id: id,
      name: name,
      avatar: '',
      description: description,
      memberCount: members.length + 1, // +1 是创建者
      memberIds: [currentUserId, ...members],
    );
    _groups.add(group);
    return group;
  }

  /// 删除群聊
  void deleteGroup(String groupId) {
    _groups.removeWhere((g) => g.id == groupId);
    _messagesCache.remove(groupId);
  }

  /// 添加群成员
  void addGroupMember(String groupId, String memberId) {
    final index = _groups.indexWhere((g) => g.id == groupId);
    if (index != -1) {
      final group = _groups[index];
      if (!group.memberIds.contains(memberId)) {
        final newMemberIds = [...group.memberIds, memberId];
        _groups[index] = group.copyWith(
          memberIds: newMemberIds,
          memberCount: newMemberIds.length,
        );
      }
    }
  }

  /// 移除群成员
  void removeGroupMember(String groupId, String memberId) {
    final index = _groups.indexWhere((g) => g.id == groupId);
    if (index != -1) {
      final group = _groups[index];
      final newMemberIds = group.memberIds.where((id) => id != memberId).toList();
      _groups[index] = group.copyWith(
        memberIds: newMemberIds,
        memberCount: newMemberIds.length,
      );
    }
  }

  /// 获取群组成员
  List<Contact> getGroupMembers(String groupId) {
    final group = getGroupById(groupId);
    if (group == null) return [];
    return _allFriends.where((f) => group.memberIds.contains(f.id)).toList();
  }

  // ==================== 消息管理 ====================

  /// 获取与某好友的聊天消息
  List<Message> getMessages(String contactId) {
    if (_messagesCache.containsKey(contactId)) {
      return _messagesCache[contactId]!;
    }
    final messages = _generateMockMessages(contactId);
    _messagesCache[contactId] = messages;
    return messages;
  }

  /// 获取群聊消息
  List<Message> getGroupMessages(String groupId) {
    if (_messagesCache.containsKey(groupId)) {
      return _messagesCache[groupId]!;
    }
    final messages = _generateGroupMockMessages(groupId);
    _messagesCache[groupId] = messages;
    return messages;
  }

  /// 发送消息
  Future<Message> sendMessage(String targetId, String content, {bool isGroup = false, MessageType type = MessageType.text, String? imageUrl}) async {
    final message = Message(
      id: 'msg_${DateTime.now().millisecondsSinceEpoch}',
      senderId: currentUserId,
      senderName: currentUserName,
      content: content,
      timestamp: DateTime.now(),
      type: type,
      status: MessageStatus.sent,
      imageUrl: imageUrl,
    );

    if (_messagesCache.containsKey(targetId)) {
      _messagesCache[targetId]!.add(message);
    } else {
      _messagesCache[targetId] = [message];
    }

    // 更新联系人最后消息
    final contactIndex = _allFriends.indexWhere((f) => f.id == targetId);
    if (contactIndex != -1) {
      _allFriends[contactIndex] = _allFriends[contactIndex].copyWith(
        lastMessage: content,
        lastMessageTime: DateTime.now(),
      );
    }

    // 更新群组最后消息
    final groupIndex = _groups.indexWhere((g) => g.id == targetId);
    if (groupIndex != -1) {
      _groups[groupIndex] = _groups[groupIndex].copyWith(
        lastMessage: '$currentUserName：$content',
        lastMessageTime: DateTime.now(),
      );
    }

    return message;
  }

  // ==================== 搜索功能 ====================

  /// 搜索聊天记录
  List<Message> searchMessages(String keyword) {
    final results = <Message>[];
    for (var messages in _messagesCache.values) {
      results.addAll(messages.where((m) =>
        m.content.toLowerCase().contains(keyword.toLowerCase())
      ));
    }
    results.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return results;
  }

  /// 搜索好友
  List<Contact> searchFriends(String keyword) {
    return _allFriends.where((f) =>
      f.name.toLowerCase().contains(keyword.toLowerCase()) ||
      f.id.toLowerCase().contains(keyword.toLowerCase())
    ).toList();
  }

  /// 搜索群聊
  List<Group> searchGroups(String keyword) {
    return _groups.where((g) =>
      g.name.toLowerCase().contains(keyword.toLowerCase()) ||
      g.id.toLowerCase().contains(keyword.toLowerCase())
    ).toList();
  }

  /// 全面搜索
  SearchResult searchAll(String keyword) {
    _addToSearchHistory(keyword);
    return SearchResult(
      friends: searchFriends(keyword),
      groups: searchGroups(keyword),
      messages: searchMessages(keyword),
    );
  }

  /// 添加搜索历史
  void _addToSearchHistory(String keyword) {
    if (keyword.isEmpty) return;
    _searchHistory.remove(keyword);
    _searchHistory.insert(0, keyword);
    if (_searchHistory.length > 20) {
      _searchHistory.removeLast();
    }
  }

  /// 获取搜索历史
  List<String> getSearchHistory() => List.from(_searchHistory);

  /// 清空搜索历史
  void clearSearchHistory() {
    _searchHistory.clear();
  }

  // ==================== 朋友圈 ====================

  /// 获取朋友圈动态
  List<Moment> getMoments() {
    return [
      Moment(
        id: 'moment_001',
        userId: 'friend_001',
        userName: '张三',
        userAvatar: '',
        content: '今天完成了10公里跑步，感觉很棒！坚持运动，保持健康的生活方式。',
        images: [],
        timestamp: DateTime.now().subtract(Duration(hours: 2)),
        likeCount: 25,
        commentCount: 8,
        isLiked: true,
      ),
      Moment(
        id: 'moment_002',
        userId: 'friend_003',
        userName: '王五',
        userAvatar: '',
        content: '分享今天的健康早餐：燕麦粥+水果+坚果，营养均衡开启美好一天！',
        images: [],
        timestamp: DateTime.now().subtract(Duration(hours: 5)),
        likeCount: 18,
        commentCount: 5,
        isLiked: false,
      ),
    ];
  }

  // ==================== 工具方法 ====================

  /// 根据ID获取联系人
  Contact? getContactById(String id) {
    try {
      return _allFriends.firstWhere((f) => f.id == id);
    } catch (e) {
      return null;
    }
  }

  /// 根据ID获取群组
  Group? getGroupById(String id) {
    try {
      return _groups.firstWhere((g) => g.id == id);
    } catch (e) {
      return null;
    }
  }

  /// 生成头像颜色
  static Color getAvatarColor(String name) {
    final colors = [
      Colors.blue, Colors.green, Colors.orange, Colors.purple,
      Colors.pink, Colors.teal, Colors.indigo, Colors.red,
      Colors.cyan, Colors.amber, Colors.lime, Colors.deepOrange,
    ];
    return colors[name.hashCode.abs() % colors.length];
  }

  /// 生成模拟消息
  List<Message> _generateMockMessages(String contactId) {
    try {
      final friend = _allFriends.firstWhere((f) => f.id == contactId);
      return [
        Message(
          id: 'msg_1',
          senderId: currentUserId,
          senderName: currentUserName,
          content: '你好！',
          timestamp: DateTime.now().subtract(Duration(hours: 2)),
          status: MessageStatus.read,
        ),
        Message(
          id: 'msg_2',
          senderId: contactId,
          senderName: friend.name,
          content: '你好啊！最近怎么样？',
          timestamp: DateTime.now().subtract(Duration(hours: 1, minutes: 55)),
        ),
      ];
    } catch (e) {
      return [];
    }
  }

  /// 生成群聊模拟消息
  List<Message> _generateGroupMockMessages(String groupId) {
    try {
      final group = _groups.firstWhere((g) => g.id == groupId);
      return [
        Message(
          id: 'gmsg_1',
          senderId: 'friend_001',
          senderName: '张三',
          content: '大家好！',
          timestamp: DateTime.now().subtract(Duration(hours: 1)),
        ),
        Message(
          id: 'gmsg_2',
          senderId: currentUserId,
          senderName: currentUserName,
          content: '欢迎！',
          timestamp: DateTime.now().subtract(Duration(minutes: 50)),
          status: MessageStatus.read,
        ),
      ];
    } catch (e) {
      return [];
    }
  }
}
