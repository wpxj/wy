import 'dart:async';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../services/chat_service.dart';
import '../../services/chat_remote_service.dart' as remote;
import '../../models/chat_models.dart';
import '../moments/moments_page.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:huangjing_health_v2/widgets/loading_indicator.dart';

/// 聊天页面 - 仿微信/QQ界面
class ChatPage extends StatefulWidget {
  const ChatPage({super.key});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  int _selectedIndex = 0;
  final ChatService _chatService = ChatService.instance;
  final remote.ChatRemoteService _chatRemoteService = remote.ChatRemoteService();
  Contact? _selectedContact;
  Group? _selectedGroup;
  final TextEditingController _searchController = TextEditingController();
  List<remote.Contact> _remoteContacts = [];
  StreamSubscription<List<remote.ChatMessage>>? _messageSubscription;

  final List<_NavItem> _navItems = [
    _NavItem(icon: Icons.chat_bubble_outline, activeIcon: Icons.chat_bubble, label: '聊天'),
    _NavItem(icon: Icons.person_outline, activeIcon: Icons.person, label: '好友'),
    _NavItem(icon: Icons.group_outlined, activeIcon: Icons.group, label: '群聊'),
    _NavItem(icon: Icons.person_add_outlined, activeIcon: Icons.person_add, label: '添加'),
    _NavItem(icon: Icons.photo_camera_outlined, activeIcon: Icons.photo_camera, label: '朋友圈'),
  ];

  @override
  void initState() {
    super.initState();
    _loadRemoteConversations();
    _subscribeToMessages();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _messageSubscription?.cancel();
    super.dispose();
  }

  /// 加载远程会话列表
  Future<void> _loadRemoteConversations() async {
    try {
      final conversations = await _chatRemoteService.getConversations();
      setState(() {
        _remoteContacts = conversations;
      });
    } catch (e) {
      debugPrint('加载远程会话失败: $e');
      // 失败时使用本地缓存
    }
  }

  /// 订阅新消息
  void _subscribeToMessages() {
    _messageSubscription = _chatRemoteService.subscribeToMessages().listen((messages) {
      if (messages.isNotEmpty) {
        _handleNewMessages(messages);
      }
    }, onError: (error) {
      debugPrint('消息订阅错误: $error');
    });
  }

  /// 处理新消息
  void _handleNewMessages(List<remote.ChatMessage> messages) {
    for (final message in messages) {
      // 更新会话列表中的最后一条消息和未读数
      _updateConversationWithNewMessage(message);
      
      // 如果当前在该聊天页面，标记为已读
      if (_isCurrentChat(message)) {
        _markMessageAsRead(message);
      }
    }
    setState(() {});
  }

  /// 更新会话列表
  void _updateConversationWithNewMessage(remote.ChatMessage message) {
    final contactId = message.receiverId ?? message.senderId;
    
    
    // 这里需要根据实际情况更新本地缓存
    // 暂时只更新远程联系人列表
    setState(() {
      // 更新远程联系人列表
      for (final contact in _remoteContacts) {
        if (contact.friendUserId == contactId) {
          // 更新最后消息和时间
          // 注意：这里需要创建新的Contact对象，因为Contact是不可变的
        }
      }
    });
  }

  /// 检查是否是当前聊天
  bool _isCurrentChat(remote.ChatMessage message) {
    if (_selectedContact != null) {
      return message.receiverId == _selectedContact!.id || 
             message.senderId == _selectedContact!.id;
    } else if (_selectedGroup != null && message.groupId != null) {
      return message.groupId == _selectedGroup!.id;
    }
    return false;
  }

  /// 标记消息为已读
  void _markMessageAsRead(remote.ChatMessage message) {
    try {
      if (message.groupId != null) {
        _chatRemoteService.markAsRead(groupId: message.groupId);
      } else {
        final contactId = message.senderId;
        _chatRemoteService.markAsRead(contactId: contactId);
      }
    } catch (e) {
      debugPrint('标记消息为已读失败: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      body: Row(
        children: [
          _buildLeftNav(),
          Expanded(child: _buildContent()),
        ],
      ),
    );
  }

  Widget _buildLeftNav() {
    return Container(
      width: 70,
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(2, 0),
          ),
        ],
      ),
      child: Column(
        children: [
          const SizedBox(height: 20),
          Container(
            width: 45,
            height: 45,
            decoration: BoxDecoration(
              color: Colors.teal,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.person, color: Colors.white, size: 28),
          ),
          const SizedBox(height: 30),
          Expanded(
            child: Column(
              children: List.generate(_navItems.length, (index) {
                final item = _navItems[index];
                final isSelected = _selectedIndex == index;
                return _buildNavItem(item, index, isSelected);
              }),
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildNavItem(_NavItem item, int index, bool isSelected) {
    return GestureDetector(
      onTap: () => setState(() {
        _selectedIndex = index;
        if (index != 0 && index != 2) {
          _selectedContact = null;
          _selectedGroup = null;
        }
      }),
      child: Container(
        width: 70,
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? Colors.teal.withValues(alpha: 0.1) : Colors.transparent,
          border: Border(
            left: BorderSide(color: isSelected ? Colors.teal : Colors.transparent, width: 3),
          ),
        ),
        child: Column(
          children: [
            Icon(isSelected ? item.activeIcon : item.icon, color: isSelected ? Colors.teal : Colors.grey, size: 26),
            const SizedBox(height: 4),
            Text(item.label, style: TextStyle(fontSize: 11, color: isSelected ? Colors.teal : Colors.grey, fontWeight: isSelected ? FontWeight.w500 : FontWeight.normal)),
          ],
        ),
      ),
    );
  }

  Widget _buildContent() {
    switch (_selectedIndex) {
      case 0: return _buildChatList();
      case 1: return _buildFriendList();
      case 2: return _buildGroupList();
      case 3: return _buildAddPage();
      case 4: return const MomentsPage();
      default: return _buildChatList();
    }
  }

  // ==================== 聊天列表 ====================
  Widget _buildChatList() {
    // 优先使用远程数据，如果远程数据为空则使用本地缓存
    final contacts = _remoteContacts.isNotEmpty ? _remoteContacts : _chatService.getContacts();
    if (_selectedContact != null) {
      return _ChatDetailView(
        contact: _selectedContact!,
        onBack: () => setState(() => _selectedContact = null),
        onSendPhoto: _takePhoto,
        chatRemoteService: _chatRemoteService,
      );
    }
    return Container(
      color: Colors.white,
      child: Column(
        children: [
          _buildHeader('聊天', actions: [
            IconButton(icon: const Icon(Icons.search), onPressed: () => _showSearchDialog()),
          ]),
          Expanded(child: contacts.isEmpty ? _buildEmptyState('暂无聊天记录\n点击搜索添加好友开始聊天', Icons.chat_bubble_outline)
              : ListView.separated(itemCount: contacts.length, separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (context, index) => _buildChatListItem(contacts[index] as Contact))),
        ],
      ),
    );
  }

  Widget _buildChatListItem(Contact contact) {
    return ListTile(
      leading: _buildAvatar(contact.name, contact.avatar),
      title: Text(contact.name, style: const TextStyle(fontWeight: FontWeight.w500)),
      subtitle: Text(contact.lastMessage ?? '', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: Colors.grey[600], fontSize: 13)),
      trailing: _buildTrailing(contact.unreadCount, contact.lastMessageTime),
      onTap: () => setState(() => _selectedContact = contact),
    );
  }

  Widget _buildTrailing(int unreadCount, DateTime? time) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        if (time != null) Text(_formatTime(time), style: TextStyle(color: Colors.grey[500], fontSize: 12)),
        if (unreadCount > 0) ...[
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(color: Colors.red, borderRadius: BorderRadius.circular(10)),
            child: Text('$unreadCount', style: const TextStyle(color: Colors.white, fontSize: 11)),
          ),
        ],
      ],
    );
  }

  // ==================== 好友列表 ====================
  Widget _buildFriendList() {
    final groups = _chatService.getFriendGroups();
    return Container(
      color: Colors.white,
      child: Column(
        children: [
          _buildHeader('好友', actions: [
            IconButton(icon: const Icon(Icons.add), onPressed: () => _showAddFriendDialog()),
            IconButton(icon: const Icon(Icons.create_new_folder), onPressed: () => _showAddGroupDialog()),
          ]),
          Expanded(child: groups.isEmpty ? _buildEmptyState('暂无好友\n点击上方添加好友', Icons.person_outline)
              : ListView.builder(itemCount: groups.length,
                  itemBuilder: (context, index) {
                    final group = groups[index];
                    return _buildFriendGroupTile(group);
                  })),
        ],
      ),
    );
  }

  Widget _buildFriendGroupTile(FriendGroup group) {
    return GestureDetector(
      onLongPress: () => _showGroupOptionsDialog(group),
      child: ExpansionTile(
        title: Row(
          children: [
            Text(group.name, style: const TextStyle(fontWeight: FontWeight.w500)),
            const SizedBox(width: 8),
            Text('(${group.friends.length})', style: TextStyle(color: Colors.grey[600], fontSize: 13)),
          ],
        ),
        leading: const Icon(Icons.folder, color: Colors.teal),
        initiallyExpanded: group.isExpanded,
        children: group.friends.isEmpty
            ? [ListTile(dense: true, title: Text('暂无好友', style: TextStyle(color: Colors.grey[500])))]
            : group.friends.map((f) => _buildFriendItem(f, group.id)).toList(),
      ),
    );
  }

  Widget _buildFriendItem(Contact contact, String groupId) {
    return ListTile(
      leading: _buildAvatar(contact.name, contact.avatar),
      title: Text(contact.name),
      subtitle: Text(contact.signature ?? '', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: Colors.grey[500], fontSize: 12)),
      trailing: PopupMenuButton(
        itemBuilder: (context) => [
          const PopupMenuItem(value: 'chat', child: Text('发消息')),
          const PopupMenuItem(value: 'move', child: Text('移动分组')),
          const PopupMenuItem(value: 'delete', child: Text('删除好友')),
        ],
        onSelected: (value) {
          if (value == 'chat') { setState(() => _selectedContact = contact); }
          else if (value == 'move') { _showMoveFriendDialog(contact); }
          else if (value == 'delete') { _confirmDeleteFriend(contact); }
        },
      ),
      onTap: () => setState(() => _selectedContact = contact),
    );
  }

  // ==================== 群聊列表 ====================
  Widget _buildGroupList() {
    final groups = _chatService.getGroups();
    if (_selectedGroup != null) {
      return _GroupDetailView(
        group: _selectedGroup!,
        onBack: () => setState(() => _selectedGroup = null),
        onInviteMembers: () => _showInviteMembersDialog(_selectedGroup!),
        onTakePhoto: _takePhoto,
      );
    }
    return Container(
      color: Colors.white,
      child: Column(
        children: [
          _buildHeader('群聊', actions: [
            IconButton(icon: const Icon(Icons.add), onPressed: () => _showCreateGroupDialog()),
          ]),
          Expanded(child: groups.isEmpty ? _buildEmptyState('暂无群聊\n点击上方创建群聊', Icons.group_outlined)
              : ListView.separated(itemCount: groups.length, separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (context, index) => _buildGroupItem(groups[index]))),
        ],
      ),
    );
  }

  Widget _buildGroupItem(Group group) {
    return ListTile(
      leading: _buildGroupAvatar(group.name, group.avatar),
      title: Text(group.name, style: const TextStyle(fontWeight: FontWeight.w500)),
      subtitle: Text('${group.memberCount}位成员', style: TextStyle(color: Colors.grey[600], fontSize: 13)),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (group.unreadCount > 0)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(color: Colors.red, borderRadius: BorderRadius.circular(10)),
              child: Text('${group.unreadCount}', style: const TextStyle(color: Colors.white, fontSize: 11)),
            ),
          const SizedBox(width: 8),
          PopupMenuButton(
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'invite', child: Text('邀请好友')),
              const PopupMenuItem(value: 'members', child: Text('查看成员')),
              const PopupMenuItem(value: 'delete', child: Text('删除群聊')),
            ],
            onSelected: (value) {
              if (value == 'invite') { _showInviteMembersDialog(group); }
              else if (value == 'members') { _showGroupMembersDialog(group); }
              else if (value == 'delete') { _confirmDeleteGroup(group); }
            },
          ),
        ],
      ),
      onTap: () => setState(() => _selectedGroup = group),
    );
  }

  // ==================== 添加页面 ====================
  Widget _buildAddPage() {
    return Container(
      color: Colors.white,
      child: Column(
        children: [
          _buildHeader('添加'),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _buildAddItem(Icons.person_add, '添加好友', '通过ID搜索添加好友', () => _showAddFriendDialog()),
                _buildAddItem(Icons.group_add, '创建群聊', '创建新的群组', () => _showCreateGroupDialog()),
                _buildAddItem(Icons.qr_code, '扫一扫', '扫描二维码添加好友或群聊', () => _showQRScanner()),
                _buildAddItem(Icons.share, '分享群聊', '将群聊分享给好友', () => _showShareGroupDialog()),
                const Divider(height: 32),
                const Text('搜索', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
                const SizedBox(height: 12),
                _buildSearchBar(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(color: Colors.grey[100], borderRadius: BorderRadius.circular(8)),
      child: Row(
        children: [
          const Icon(Icons.search, color: Colors.grey),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: _searchController,
              decoration: const InputDecoration(hintText: '搜索好友ID、群号、聊天记录', border: InputBorder.none),
              onSubmitted: (value) {
                if (value.isNotEmpty) _performSearch(value);
              },
            ),
          ),
          IconButton(icon: const Icon(Icons.clear, color: Colors.grey), onPressed: () => _searchController.clear()),
        ],
      ),
    );
  }

  Widget _buildAddItem(IconData icon, String title, String subtitle, VoidCallback onTap) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(color: Colors.teal.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
        child: Icon(icon, color: Colors.teal),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
      subtitle: Text(subtitle, style: TextStyle(color: Colors.grey[600], fontSize: 12)),
      trailing: const Icon(Icons.chevron_right, color: Colors.grey),
      onTap: onTap,
    );
  }

  // ==================== 通用组件 ====================
  Widget _buildHeader(String title, {List<Widget>? actions}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: const BoxDecoration(color: Colors.white, border: Border(bottom: BorderSide(color: Colors.grey, width: 0.5))),
      child: Row(
        children: [
          Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const Spacer(),
          if (actions != null) ...actions,
        ],
      ),
    );
  }

  Widget _buildAvatar(String name, String? avatar) {
    if (avatar != null && avatar.isNotEmpty) return CircleAvatar(backgroundImage: NetworkImage(avatar));
    final color = ChatService.getAvatarColor(name);
    return CircleAvatar(backgroundColor: color.withValues(alpha: 0.2), child: Text(name.isNotEmpty ? name[0] : '?', style: TextStyle(color: color, fontWeight: FontWeight.bold)));
  }

  Widget _buildGroupAvatar(String name, String? avatar) {
    if (avatar != null && avatar.isNotEmpty) return CircleAvatar(backgroundImage: NetworkImage(avatar));
    return CircleAvatar(backgroundColor: Colors.teal.withValues(alpha: 0.2), child: Text(name.isNotEmpty ? name[0] : '?', style: const TextStyle(color: Colors.teal, fontWeight: FontWeight.bold)));
  }

  Widget _buildEmptyState(String message, IconData icon) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // 种子发芽动画
          Container(
            width: 100,
            height: 100,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color(0xFF4CAF50),
                  Color(0xFF81C784),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.greenAccent,
                  blurRadius: 10,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: const Center(
              child: Icon(
                Icons.eco,
                size: 60,
                color: Colors.white,
              ),
            ),
          )
              .animate(
                onPlay: (controller) => controller.repeat(reverse: true),
              )
              .scale(
                begin: const Offset(0.8, 0.8),
                end: const Offset(1.1, 1.1),
                duration: const Duration(milliseconds: 1200),
                curve: Curves.easeInOut,
              )
              .fadeIn(duration: const Duration(milliseconds: 800)),
          const SizedBox(height: 24),
          const Text(
            '还没有聊天记录，开始对话吧',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey,
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }

  String _formatTime(DateTime? time) {
    if (time == null) return '';
    final diff = DateTime.now().difference(time);
    if (diff.inMinutes < 1) return '刚刚';
    if (diff.inMinutes < 60) return '${diff.inMinutes}分钟前';
    if (diff.inHours < 24) return '${diff.inHours}小时前';
    if (diff.inDays < 7) return '${diff.inDays}天前';
    return '${time.month}/${time.day}';
  }

  // ==================== 对话框 ====================
  void _showAddFriendDialog() {
    final idController = TextEditingController();
    final nameController = TextEditingController();
    String? selectedGroupId = _chatService.getAllGroups().firstOrNull?.id;
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('添加好友'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: idController, decoration: const InputDecoration(labelText: '好友ID', hintText: '输入好友ID')),
              const SizedBox(height: 12),
              TextField(controller: nameController, decoration: const InputDecoration(labelText: '好友昵称', hintText: '输入好友昵称')),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: selectedGroupId,
                decoration: const InputDecoration(labelText: '选择分组'),
                items: _chatService.getAllGroups().map((g) => DropdownMenuItem(value: g.id, child: Text(g.name))).toList(),
                onChanged: (value) => setDialogState(() => selectedGroupId = value),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('取消')),
            ElevatedButton(
              onPressed: () {
                if (idController.text.isNotEmpty && nameController.text.isNotEmpty) {
                  _chatService.addFriend(
                    Contact(id: idController.text, name: nameController.text, avatar: '', signature: null),
                    groupId: selectedGroupId,
                  );
                  Navigator.pop(context);
                  setState(() {});
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('好友添加成功')));
                }
              },
              child: const Text('添加'),
            ),
          ],
        ),
      ),
    );
  }

  void _showAddGroupDialog() {
    final nameController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('添加分组'),
        content: TextField(controller: nameController, decoration: const InputDecoration(labelText: '分组名称', hintText: '输入分组名称')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('取消')),
          ElevatedButton(
            onPressed: () {
              if (nameController.text.isNotEmpty) {
                _chatService.addFriendGroup(nameController.text);
                Navigator.pop(context);
                setState(() {});
              }
            },
            child: const Text('添加'),
          ),
        ],
      ),
    );
  }

  void _showCreateGroupDialog() {
    final nameController = TextEditingController();
    final descController = TextEditingController();
    final selectedMembers = <String>[];
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('创建群聊'),
          content: SizedBox(
            width: double.maxFinite,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: nameController, decoration: const InputDecoration(labelText: '群名称', hintText: '输入群名称')),
                const SizedBox(height: 12),
                TextField(controller: descController, decoration: const InputDecoration(labelText: '群描述(可选)', hintText: '输入群描述')),
                const SizedBox(height: 12),
                const Text('选择成员:', style: TextStyle(fontWeight: FontWeight.w500)),
                const SizedBox(height: 8),
                SizedBox(
                  height: 150,
                  child: ListView(
                    children: _chatService.getAllFriends().map((f) => CheckboxListTile(
                      title: Text(f.name),
                      value: selectedMembers.contains(f.id),
                      onChanged: (checked) {
                        setDialogState(() {
                          if (checked == true) { selectedMembers.add(f.id); }
                          else { selectedMembers.remove(f.id); }
                        });
                      },
                    )).toList(),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('取消')),
            ElevatedButton(
              onPressed: () {
                if (nameController.text.isNotEmpty) {
                  _chatService.createGroup(nameController.text, description: descController.text, memberIds: selectedMembers);
                  Navigator.pop(context);
                  setState(() {});
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('群聊创建成功')));
                }
              },
              child: const Text('创建'),
            ),
          ],
        ),
      ),
    );
  }

  void _showInviteMembersDialog(Group group) {
    final selectedMembers = <String>[];
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('邀请好友入群'),
          content: SizedBox(
            height: 300,
            width: double.maxFinite,
            child: ListView(
              children: _chatService.getAllFriends()
                  .where((f) => !group.memberIds.contains(f.id))
                  .map((f) => CheckboxListTile(
                    title: Text(f.name),
                    subtitle: Text('ID: ${f.id}'),
                    value: selectedMembers.contains(f.id),
                    onChanged: (checked) {
                      setDialogState(() {
                        if (checked == true) { selectedMembers.add(f.id); }
                        else { selectedMembers.remove(f.id); }
                      });
                    },
                  )).toList(),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('取消')),
            ElevatedButton(
              onPressed: () {
                for (var memberId in selectedMembers) {
                  _chatService.addGroupMember(group.id, memberId);
                }
                Navigator.pop(context);
                setState(() {});
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('邀请成功')));
              },
              child: const Text('邀请'),
            ),
          ],
        ),
      ),
    );
  }

  void _showGroupMembersDialog(Group group) {
    final members = _chatService.getGroupMembers(group.id);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('${group.name} 成员列表'),
        content: SizedBox(
          height: 300,
          width: double.maxFinite,
          child: ListView.builder(
            itemCount: members.length + 1,
            itemBuilder: (context, index) {
              if (index == 0) return ListTile(leading: const CircleAvatar(child: Icon(Icons.person)), title: const Text('我 (创建者)'));
              final member = members[index - 1];
              return ListTile(
                leading: _buildAvatar(member.name, member.avatar),
                title: Text(member.name),
                trailing: IconButton(icon: const Icon(Icons.remove_circle_outline, color: Colors.red), onPressed: () {
                  _chatService.removeGroupMember(group.id, member.id);
                  Navigator.pop(context);
                  setState(() {});
                }),
              );
            },
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('关闭')),
        ],
      ),
    );
  }

  void _showMoveFriendDialog(Contact friend) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('移动分组'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: _chatService.getAllGroups().map((g) => ListTile(
            leading: Icon(g.id == friend.groupId ? Icons.check : Icons.folder, color: g.id == friend.groupId ? Colors.teal : Colors.grey),
            title: Text(g.name),
            onTap: () {
              _chatService.moveFriendToGroup(friend.id, g.id);
              Navigator.pop(context);
              setState(() {});
            },
          )).toList(),
        ),
      ),
    );
  }

  void _showGroupOptionsDialog(FriendGroup group) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(group.name),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(leading: const Icon(Icons.edit), title: const Text('重命名'), onTap: () {
              Navigator.pop(context);
              _showRenameGroupDialog(group);
            }),
            ListTile(leading: const Icon(Icons.delete, color: Colors.red), title: const Text('删除分组'), onTap: () {
              Navigator.pop(context);
              _confirmDeleteGroup_(group);
            }),
          ],
        ),
      ),
    );
  }

  void _showRenameGroupDialog(FriendGroup group) {
    final controller = TextEditingController(text: group.name);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('重命名分组'),
        content: TextField(controller: controller, decoration: const InputDecoration(labelText: '分组名称')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('取消')),
          ElevatedButton(
            onPressed: () {
              if (controller.text.isNotEmpty) {
                _chatService.renameFriendGroup(group.id, controller.text);
                Navigator.pop(context);
                setState(() {});
              }
            },
            child: const Text('确定'),
          ),
        ],
      ),
    );
  }

  void _confirmDeleteFriend(Contact friend) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('删除好友'),
        content: Text('确定删除好友 ${friend.name} 吗？'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('取消')),
          ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.red), onPressed: () {
            _chatService.removeFriend(friend.id);
            Navigator.pop(context);
            setState(() {});
          }, child: const Text('删除')),
        ],
      ),
    );
  }

  void _confirmDeleteGroup(Group group) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('删除群聊'),
        content: Text('确定删除群聊 ${group.name} 吗？'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('取消')),
          ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.red), onPressed: () {
            _chatService.deleteGroup(group.id);
            Navigator.pop(context);
            setState(() {});
          }, child: const Text('删除')),
        ],
      ),
    );
  }

  void _confirmDeleteGroup_(FriendGroup group) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('删除分组'),
        content: Text('确定删除分组 ${group.name} 吗？好友将移至第一个分组。'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('取消')),
          ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.red), onPressed: () {
            _chatService.deleteFriendGroup(group.id);
            Navigator.pop(context);
            setState(() {});
          }, child: const Text('删除')),
        ],
      ),
    );
  }

  void _showSearchDialog() {
    final controller = TextEditingController();
    SearchResult? result;
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('搜索'),
          content: SizedBox(
            width: double.maxFinite,
            height: 400,
            child: Column(
              children: [
                TextField(controller: controller, decoration: InputDecoration(
                  hintText: '搜索好友ID、群号、聊天记录',
                  suffixIcon: IconButton(icon: const Icon(Icons.search), onPressed: () {
                    if (controller.text.isNotEmpty) {
                      setDialogState(() => result = _chatService.searchAll(controller.text));
                    }
                  }),
                ), onSubmitted: (value) {
                  if (value.isNotEmpty) setDialogState(() => result = _chatService.searchAll(value));
                }),
                const SizedBox(height: 16),
                if (result != null)
                  Expanded(
                    child: result!.isEmpty
                        ? const Center(child: Text('未找到结果'))
                        : ListView(
                            children: [
                              if (result!.friends.isNotEmpty) ...[
                                const Text('好友', style: TextStyle(fontWeight: FontWeight.bold)),
                                ...result!.friends.map((f) => ListTile(leading: _buildAvatar(f.name, f.avatar), title: Text(f.name), subtitle: Text('ID: ${f.id}'))),
                              ],
                              if (result!.groups.isNotEmpty) ...[
                                const SizedBox(height: 8),
                                const Text('群聊', style: TextStyle(fontWeight: FontWeight.bold)),
                                ...result!.groups.map((g) => ListTile(leading: _buildGroupAvatar(g.name, g.avatar), title: Text(g.name), subtitle: Text('ID: ${g.id}'))),
                              ],
                              if (result!.messages.isNotEmpty) ...[
                                const SizedBox(height: 8),
                                const Text('聊天记录', style: TextStyle(fontWeight: FontWeight.bold)),
                                ...result!.messages.take(10).map((m) => ListTile(
                                  dense: true,
                                  title: Text(m.content, maxLines: 1, overflow: TextOverflow.ellipsis),
                                  subtitle: Text('${m.senderName} - ${_formatTime(m.timestamp)}'),
                                )),
                              ],
                            ],
                          ),
                  ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('关闭')),
          ],
        ),
      ),
    );
  }

  void _performSearch(String keyword) {
    _showSearchDialog();
  }

  void _showQRScanner() {
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('扫一扫功能需要相机权限')));
  }

  void _showShareGroupDialog() {
    final groups = _chatService.getGroups();
    if (groups.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('暂无群聊可分享')));
      return;
    }
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('分享群聊'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: groups.map((g) => ListTile(
            leading: _buildGroupAvatar(g.name, g.avatar),
            title: Text(g.name),
            subtitle: Text('群号: ${g.id}'),
            onTap: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('群号 ${g.id} 已复制到剪贴板')));
            },
          )).toList(),
        ),
      ),
    );
  }

  Future<void> _takePhoto() async {
    try {
      final picker = ImagePicker();
      final image = await picker.pickImage(source: ImageSource.camera);
      if (image != null) {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('照片拍摄成功')));
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('相机权限不足: $e')));
    }
  }
}

class _NavItem {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  _NavItem({required this.icon, required this.activeIcon, required this.label});
}

// ==================== 私聊详情页 ====================
class _ChatDetailView extends StatefulWidget {
  final Contact contact;
  final VoidCallback onBack;
  final Function()? onSendPhoto;
  final remote.ChatRemoteService? chatRemoteService;
  const _ChatDetailView({
    required this.contact, 
    required this.onBack, 
    this.onSendPhoto,
    this.chatRemoteService,
  });

  @override
  State<_ChatDetailView> createState() => _ChatDetailViewState();
}

class _ChatDetailViewState extends State<_ChatDetailView> {
  final TextEditingController _inputController = TextEditingController();
  final ChatService _chatService = ChatService.instance;
  final ScrollController _scrollController = ScrollController();
  List<Message> _messages = [];
  List<remote.ChatMessage> _remoteMessages = [];
  bool _isLoading = false;
  bool _useRemote = false;

  @override
  void initState() {
    super.initState();
    _loadMessages();
    _markAsRead();
  }

  void _loadMessages() async {
    setState(() => _isLoading = true);
    
    try {
      // 尝试加载远程消息
      if (widget.chatRemoteService != null) {
        final remoteMessages = await widget.chatRemoteService!.getMessages(
          contactId: widget.contact.id,
          limit: 50,
        );
        
        if (remoteMessages.isNotEmpty) {
          setState(() {
            _remoteMessages = remoteMessages;
            _useRemote = true;
          });
        } else {
          // 远程无数据，使用本地缓存
          setState(() {
            _messages = _chatService.getMessages(widget.contact.id);
            _useRemote = false;
          });
        }
      } else {
        // 无远程服务，使用本地缓存
        setState(() {
          _messages = _chatService.getMessages(widget.contact.id);
          _useRemote = false;
        });
      }
    } catch (e) {
      debugPrint('加载远程消息失败: $e，使用本地缓存');
      // 网络错误，使用本地缓存
      setState(() {
        _messages = _chatService.getMessages(widget.contact.id);
        _useRemote = false;
      });
    } finally {
      setState(() => _isLoading = false);
    }
  }

  /// 标记消息为已读
  void _markAsRead() {
    if (widget.chatRemoteService != null) {
      try {
        widget.chatRemoteService!.markAsRead(contactId: widget.contact.id);
      } catch (e) {
        debugPrint('标记消息为已读失败: $e');
      }
    }
  }

  @override
  void dispose() {
    _inputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _takePhoto() async {
    try {
      final picker = ImagePicker();
      final image = await picker.pickImage(source: ImageSource.camera);
      if (image != null && mounted) {
        try {
          // 优先使用远程服务发送
          if (widget.chatRemoteService != null) {
            await widget.chatRemoteService!.sendMessage(
              content: '[图片]',
              receiverId: widget.contact.id,
              messageType: 'image',
              imageUrl: image.path,
            );
            
            // 发送成功后更新本地UI
            if (_useRemote) {
              _loadMessages();
            } else {
              _chatService.sendMessage(widget.contact.id, '[图片]', type: MessageType.image, imageUrl: image.path);
              setState(() {
                _messages = _chatService.getMessages(widget.contact.id);
              });
            }
          } else {
            // 无远程服务，使用本地存储
            _chatService.sendMessage(widget.contact.id, '[图片]', type: MessageType.image, imageUrl: image.path);
            setState(() {
              _messages = _chatService.getMessages(widget.contact.id);
            });
          }
          
          _scrollToBottom();
        } catch (e) {
          // 网络不可用时回退到本地存储
          debugPrint('远程发送图片失败: $e，使用本地存储');
          _chatService.sendMessage(widget.contact.id, '[图片]', type: MessageType.image, imageUrl: image.path);
          setState(() {
            _messages = _chatService.getMessages(widget.contact.id);
          });
          _scrollToBottom();
          
          // 给用户提示
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('图片已保存到本地，网络恢复后同步')),
            );
          }
        }
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('相机权限不足: $e')));
    }
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) _scrollController.animateTo(_scrollController.position.maxScrollExtent, duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
    });
  }

  @override
  Widget build(BuildContext context) {
    final displayMessages = _useRemote ? _remoteMessages : _messages;
    
    return Container(
      color: const Color(0xFFF5F7FA),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            decoration: const BoxDecoration(color: Colors.white, border: Border(bottom: BorderSide(color: Colors.grey, width: 0.5))),
            child: Row(
              children: [
                IconButton(icon: const Icon(Icons.arrow_back_ios), onPressed: widget.onBack),
                Expanded(child: Text(widget.contact.name, textAlign: TextAlign.center, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
                IconButton(icon: const Icon(Icons.more_horiz), onPressed: () {}),
              ],
            ),
          ),
          if (_isLoading)
            Expanded(child: Center(child: LoadingIndicator())),
          if (!_isLoading)
            Expanded(child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              itemCount: displayMessages.length,
              itemBuilder: (context, index) {
                if (_useRemote) {
                  final msg = displayMessages[index] as remote.ChatMessage;
                  final isMe = msg.senderId == _chatService.currentUserId;
                  return _buildRemoteMessageBubble(msg, isMe);
                } else {
                  final msg = displayMessages[index] as Message;
                  final isMe = msg.senderId == _chatService.currentUserId;
                  return _buildMessageBubble(msg, isMe);
                }
              },
            )),
          _buildInputArea(),
        ],
      ),
    );
  }

  Widget _buildMessageBubble(Message msg, bool isMe) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
        children: [
          if (!isMe) _buildAvatar(msg.senderName),
          const SizedBox(width: 8),
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: isMe ? Colors.teal : Colors.white,
                borderRadius: BorderRadius.circular(8),
                boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 5, offset: const Offset(0, 2))],
              ),
              child: msg.type == MessageType.image && msg.imageUrl != null
                  ? Image.network(msg.imageUrl!, errorBuilder: (_, _, _) => const Icon(Icons.image))
                  : Text(msg.content, style: TextStyle(color: isMe ? Colors.white : Colors.black87)),
            ),
          ),
          const SizedBox(width: 8),
          if (isMe) _buildAvatar(msg.senderName),
        ],
      ),
    );
  }

  Widget _buildRemoteMessageBubble(remote.ChatMessage msg, bool isMe) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
        children: [
          if (!isMe) _buildAvatar(msg.senderId), // 使用senderId作为名称
          const SizedBox(width: 8),
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: isMe ? Colors.teal : Colors.white,
                borderRadius: BorderRadius.circular(8),
                boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 5, offset: const Offset(0, 2))],
              ),
              child: msg.messageType == 'image' && msg.imageUrl != null
                  ? Image.network(msg.imageUrl!, errorBuilder: (_, _, _) => const Icon(Icons.image))
                  : Text(msg.content, style: TextStyle(color: isMe ? Colors.white : Colors.black87)),
            ),
          ),
          const SizedBox(width: 8),
          if (isMe) _buildAvatar(msg.senderId), // 使用senderId作为名称
        ],
      ),
    );
  }

  Widget _buildAvatar(String name) {
    final color = ChatService.getAvatarColor(name);
    return CircleAvatar(radius: 18, backgroundColor: color.withValues(alpha: 0.2), child: Text(name.isNotEmpty ? name[0] : '?', style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 14)));
  }

  Widget _buildInputArea() {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: const BoxDecoration(color: Colors.white, border: Border(top: BorderSide(color: Colors.grey, width: 0.5))),
      child: Row(
        children: [
          Expanded(child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(color: Colors.grey[100], borderRadius: BorderRadius.circular(20)),
            child: TextField(controller: _inputController, decoration: const InputDecoration(hintText: '输入消息...', border: InputBorder.none), maxLines: 3, minLines: 1),
          )),
          const SizedBox(width: 8),
          IconButton(icon: const Icon(Icons.camera_alt, color: Colors.teal), onPressed: _takePhoto),
          IconButton(icon: const Icon(Icons.send, color: Colors.teal), onPressed: () async {
            final text = _inputController.text.trim();
            if (text.isNotEmpty) {
              try {
                // 优先使用远程服务发送
                if (widget.chatRemoteService != null) {
                  await widget.chatRemoteService!.sendMessage(
                    content: text,
                    receiverId: widget.contact.id,
                  );
                  
                  // 发送成功后更新本地UI
                  if (_useRemote) {
                    // 重新加载远程消息
                    _loadMessages();
                  } else {
                    // 更新本地缓存
                    _chatService.sendMessage(widget.contact.id, text);
                    setState(() {
                      _messages = _chatService.getMessages(widget.contact.id);
                    });
                  }
                } else {
                  // 无远程服务，使用本地存储
                  _chatService.sendMessage(widget.contact.id, text);
                  setState(() {
                    _messages = _chatService.getMessages(widget.contact.id);
                  });
                }
                
                _inputController.clear();
                _scrollToBottom();
              } catch (e) {
                // 网络不可用时回退到本地存储
                debugPrint('远程发送失败: $e，使用本地存储');
                _chatService.sendMessage(widget.contact.id, text);
                setState(() {
                  _messages = _chatService.getMessages(widget.contact.id);
                });
                _inputController.clear();
                _scrollToBottom();
                
                // 给用户提示
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('消息已保存到本地，网络恢复后同步')),
                  );
                }
              }
            }
          }),
        ],
      ),
    );
  }
}

// ==================== 群聊详情页 ====================
class _GroupDetailView extends StatefulWidget {
  final Group group;
  final VoidCallback onBack;
  final Function()? onInviteMembers;
  final Function()? onTakePhoto;
  const _GroupDetailView({required this.group, required this.onBack, this.onInviteMembers, this.onTakePhoto});

  @override
  State<_GroupDetailView> createState() => _GroupDetailViewState();
}

class _GroupDetailViewState extends State<_GroupDetailView> {
  final TextEditingController _inputController = TextEditingController();
  final ChatService _chatService = ChatService.instance;
  final ScrollController _scrollController = ScrollController();
  List<Message> _messages = [];

  @override
  void initState() {
    super.initState();
    _loadMessages();
  }

  void _loadMessages() => setState(() => _messages = _chatService.getGroupMessages(widget.group.id));

  @override
  void dispose() {
    _inputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) _scrollController.animateTo(_scrollController.position.maxScrollExtent, duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFF5F7FA),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            decoration: const BoxDecoration(color: Colors.white, border: Border(bottom: BorderSide(color: Colors.grey, width: 0.5))),
            child: Row(
              children: [
                IconButton(icon: const Icon(Icons.arrow_back_ios), onPressed: widget.onBack),
                Expanded(child: Column(children: [
                  Text(widget.group.name, textAlign: TextAlign.center, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  Text('${widget.group.memberCount}位成员', style: TextStyle(fontSize: 12, color: Colors.grey[600])),
                ])),
                IconButton(icon: const Icon(Icons.person_add), onPressed: widget.onInviteMembers),
                IconButton(icon: const Icon(Icons.more_horiz), onPressed: () {}),
              ],
            ),
          ),
          Expanded(child: ListView.builder(controller: _scrollController, padding: const EdgeInsets.all(16), itemCount: _messages.length, itemBuilder: (context, index) {
            final msg = _messages[index];
            final isMe = msg.senderId == _chatService.currentUserId;
            return _buildGroupMessageBubble(msg, isMe);
          })),
          _buildInputArea(),
        ],
      ),
    );
  }

  Widget _buildGroupMessageBubble(Message msg, bool isMe) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!isMe) _buildAvatar(msg.senderName),
          const SizedBox(width: 8),
          Flexible(child: Column(
            crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
            children: [
              if (!isMe) Padding(padding: const EdgeInsets.only(bottom: 4), child: Text(msg.senderName, style: TextStyle(fontSize: 12, color: Colors.grey[600]))),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(color: isMe ? Colors.teal : Colors.white, borderRadius: BorderRadius.circular(8), boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 5, offset: const Offset(0, 2))]),
                child: Text(msg.content, style: TextStyle(color: isMe ? Colors.white : Colors.black87)),
              ),
            ],
          )),
          const SizedBox(width: 8),
          if (isMe) _buildAvatar(msg.senderName),
        ],
      ),
    );
  }

  Widget _buildAvatar(String name) {
    final color = ChatService.getAvatarColor(name);
    return CircleAvatar(radius: 18, backgroundColor: color.withValues(alpha: 0.2), child: Text(name.isNotEmpty ? name[0] : '?', style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 14)));
  }

  Widget _buildInputArea() {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: const BoxDecoration(color: Colors.white, border: Border(top: BorderSide(color: Colors.grey, width: 0.5))),
      child: Row(
        children: [
          Expanded(child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(color: Colors.grey[100], borderRadius: BorderRadius.circular(20)),
            child: TextField(controller: _inputController, decoration: const InputDecoration(hintText: '输入群消息...', border: InputBorder.none), maxLines: 3, minLines: 1),
          )),
          const SizedBox(width: 8),
          IconButton(icon: const Icon(Icons.camera_alt, color: Colors.teal), onPressed: widget.onTakePhoto),
          IconButton(icon: const Icon(Icons.send, color: Colors.teal), onPressed: () {
            final text = _inputController.text.trim();
            if (text.isNotEmpty) {
              _chatService.sendMessage(widget.group.id, text, isGroup: true);
              _inputController.clear();
              _loadMessages();
              _scrollToBottom();
            }
          }),
        ],
      ),
    );
  }
}
