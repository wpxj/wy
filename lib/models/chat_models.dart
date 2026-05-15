/// 聊天数据模型

/// 联系人模型
class Contact {
  final String id;
  final String name;
  final String avatar;
  final String? signature;
  final int unreadCount;
  final DateTime? lastMessageTime;
  final String? lastMessage;
  String? groupId; // 所属分组ID

  Contact({
    required this.id,
    required this.name,
    required this.avatar,
    this.signature,
    this.unreadCount = 0,
    this.lastMessageTime,
    this.lastMessage,
    this.groupId,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'avatar': avatar,
    'signature': signature,
    'unreadCount': unreadCount,
    'lastMessageTime': lastMessageTime?.toIso8601String(),
    'lastMessage': lastMessage,
    'groupId': groupId,
  };

  factory Contact.fromJson(Map<String, dynamic> json) => Contact(
    id: json['id'],
    name: json['name'],
    avatar: json['avatar'],
    signature: json['signature'],
    unreadCount: json['unreadCount'] ?? 0,
    lastMessageTime: json['lastMessageTime'] != null
        ? DateTime.parse(json['lastMessageTime'])
        : null,
    lastMessage: json['lastMessage'],
    groupId: json['groupId'],
  );

  Contact copyWith({
    String? id,
    String? name,
    String? avatar,
    String? signature,
    int? unreadCount,
    DateTime? lastMessageTime,
    String? lastMessage,
    String? groupId,
  }) {
    return Contact(
      id: id ?? this.id,
      name: name ?? this.name,
      avatar: avatar ?? this.avatar,
      signature: signature ?? this.signature,
      unreadCount: unreadCount ?? this.unreadCount,
      lastMessageTime: lastMessageTime ?? this.lastMessageTime,
      lastMessage: lastMessage ?? this.lastMessage,
      groupId: groupId ?? this.groupId,
    );
  }
}

/// 群聊模型
class Group {
  final String id;
  final String name;
  final String avatar;
  final String? description;
  final int memberCount;
  final int unreadCount;
  final DateTime? lastMessageTime;
  final String? lastMessage;
  final List<String> memberIds; // 成员ID列表

  Group({
    required this.id,
    required this.name,
    required this.avatar,
    this.description,
    this.memberCount = 0,
    this.unreadCount = 0,
    this.lastMessageTime,
    this.lastMessage,
    List<String>? memberIds,
  }) : memberIds = memberIds ?? [];

  Group copyWith({
    String? id,
    String? name,
    String? avatar,
    String? description,
    int? memberCount,
    int? unreadCount,
    DateTime? lastMessageTime,
    String? lastMessage,
    List<String>? memberIds,
  }) {
    return Group(
      id: id ?? this.id,
      name: name ?? this.name,
      avatar: avatar ?? this.avatar,
      description: description ?? this.description,
      memberCount: memberCount ?? this.memberCount,
      unreadCount: unreadCount ?? this.unreadCount,
      lastMessageTime: lastMessageTime ?? this.lastMessageTime,
      lastMessage: lastMessage ?? this.lastMessage,
      memberIds: memberIds ?? this.memberIds,
    );
  }
}

/// 消息模型
class Message {
  final String id;
  final String senderId;
  final String senderName;
  final String content;
  final DateTime timestamp;
  final MessageType type;
  final MessageStatus status;
  final String? imageUrl;

  Message({
    required this.id,
    required this.senderId,
    required this.senderName,
    required this.content,
    required this.timestamp,
    this.type = MessageType.text,
    this.status = MessageStatus.sent,
    this.imageUrl,
  });
}

enum MessageType { text, image, voice, video }

enum MessageStatus { sending, sent, delivered, read }

/// 好友分组模型
class FriendGroup {
  final String id;
  final String name;
  final List<Contact> friends;
  final bool isExpanded;

  FriendGroup({
    required this.id,
    required this.name,
    required this.friends,
    this.isExpanded = true,
  });

  FriendGroup copyWith({
    String? id,
    String? name,
    List<Contact>? friends,
    bool? isExpanded,
  }) {
    return FriendGroup(
      id: id ?? this.id,
      name: name ?? this.name,
      friends: friends ?? this.friends,
      isExpanded: isExpanded ?? this.isExpanded,
    );
  }
}

/// 朋友圈动态模型
class Moment {
  final String id;
  final String userId;
  final String userName;
  final String userAvatar;
  final String content;
  final List<String> images;
  final DateTime timestamp;
  final int likeCount;
  final int commentCount;
  final bool isLiked;
  final List<Comment> comments;

  Moment({
    required this.id,
    required this.userId,
    required this.userName,
    required this.userAvatar,
    required this.content,
    this.images = const [],
    required this.timestamp,
    this.likeCount = 0,
    this.commentCount = 0,
    this.isLiked = false,
    this.comments = const [],
  });
}

/// 评论模型
class Comment {
  final String id;
  final String userId;
  final String userName;
  final String content;
  final DateTime timestamp;

  Comment({
    required this.id,
    required this.userId,
    required this.userName,
    required this.content,
    required this.timestamp,
  });
}

/// 搜索结果模型
class SearchResult {
  final List<Contact> friends;
  final List<Group> groups;
  final List<Message> messages;

  SearchResult({
    this.friends = const [],
    this.groups = const [],
    this.messages = const [],
  });

  bool get isEmpty => friends.isEmpty && groups.isEmpty && messages.isEmpty;
  int get totalCount => friends.length + groups.length + messages.length;
}

/// 群组成员模型
class GroupMember {
  final String id;
  final String name;
  final String avatar;
  final String? role; // admin, member

  GroupMember({
    required this.id,
    required this.name,
    required this.avatar,
    this.role,
  });
}
