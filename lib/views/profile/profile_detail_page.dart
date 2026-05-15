import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import '../../controllers/user_controller.dart';

/// 个人信息详情页面
class ProfileDetailPage extends StatefulWidget {
  const ProfileDetailPage({super.key});

  @override
  State<ProfileDetailPage> createState() => _ProfileDetailPageState();
}

class _ProfileDetailPageState extends State<ProfileDetailPage> with TickerProviderStateMixin {
  final UserController _userController = UserController.to;
  final ImagePicker _imagePicker = ImagePicker();
  
  // Animation controllers
  late AnimationController _animationController;
  late List<Animation<double>> _fadeAnimations;
  late List<Animation<Offset>> _slideAnimations;

  @override
  void initState() {
    super.initState();
    _initAnimations();
  }
  
  void _initAnimations() {
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    
    _fadeAnimations = List.generate(4, (index) {
      return Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(
          parent: _animationController,
          curve: Interval(
            index * 0.15,
            0.6 + index * 0.1,
            curve: Curves.easeOut,
          ),
        ),
      );
    });
    
    _slideAnimations = List.generate(4, (index) {
      return Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero).animate(
        CurvedAnimation(
          parent: _animationController,
          curve: Interval(
            index * 0.15,
            0.6 + index * 0.1,
            curve: Curves.easeOut,
          ),
        ),
      );
    });
    
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  // Color helpers
  bool get _isDark => Theme.of(context).brightness == Brightness.dark;
  Color get _primaryColor => const Color(0xFF4CAF50);
  Color get _cardColor => _isDark ? const Color(0xFF1A2E1F) : Colors.white;
  Color get _textPrimary => _isDark ? Colors.white : const Color(0xFF17262A);
  Color get _textSecondary => _isDark ? Colors.white70 : const Color(0xFF4A6572);
  Color get _inputBgColor => _isDark ? const Color(0xFF243028) : const Color(0xFFF5F7FA);
  Color get _iconBgColor => _primaryColor.withValues(alpha: 0.1);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _isDark ? ProfileDetailColors.backgroundDark : ProfileDetailColors.backgroundLight,
      appBar: AppBar(
        title: const Text('个人信息'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: _textPrimary,
        actions: [
          IconButton(
            icon: Icon(Icons.edit, color: _primaryColor),
            onPressed: () => _showEditNameDialog(),
          ),
        ],
      ),
      extendBodyBehindAppBar: true,
      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildHeaderAnimated(0),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
              child: Column(
                children: [
                  _buildInfoSectionAnimated(1),
                  const SizedBox(height: 16),
                  _buildActionSectionAnimated(2),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderAnimated(int index) {
    return FadeTransition(
      opacity: _fadeAnimations[index],
      child: SlideTransition(
        position: _slideAnimations[index],
        child: _buildHeader(),
      ),
    );
  }

  Widget _buildInfoSectionAnimated(int index) {
    return FadeTransition(
      opacity: _fadeAnimations[index],
      child: SlideTransition(
        position: _slideAnimations[index],
        child: _buildInfoSection(),
      ),
    );
  }

  Widget _buildActionSectionAnimated(int index) {
    return FadeTransition(
      opacity: _fadeAnimations[index],
      child: SlideTransition(
        position: _slideAnimations[index],
        child: _buildActionSection(),
      ),
    );
  }

  Widget _buildHeader() {
    return Obx(() {
      final name = _userController.displayName;
      final uid = _userController.formattedUid;

      return Container(
        width: double.infinity,
        padding: const EdgeInsets.only(top: 60, bottom: 32),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              _primaryColor,
              _primaryColor.withValues(alpha: 0.7),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: const BorderRadius.only(
            bottomLeft: Radius.circular(24),
            bottomRight: Radius.circular(24),
          ),
          boxShadow: [
            BoxShadow(
              color: _primaryColor.withValues(alpha: 0.3),
              blurRadius: 16,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          children: [
            // Avatar - 96px with camera overlay
            GestureDetector(
              onTap: _showAvatarOptions,
              child: Stack(
                children: [
                  Container(
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 3),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.1),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Obx(() {
                      if (_userController.isUploadingAvatar) {
                        return Container(
                          width: 90,
                          height: 90,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white24,
                          ),
                          child: const Center(
                            child: SizedBox(
                              width: 30,
                              height: 30,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            ),
                          ),
                        );
                      }
                      final currentAvatar = _userController.avatar;
                      return CircleAvatar(
                        radius: 45,
                        backgroundColor: Colors.white24,
                        backgroundImage: currentAvatar.isNotEmpty ? NetworkImage(currentAvatar) : null,
                        child: currentAvatar.isEmpty
                            ? const Icon(Icons.person, size: 45, color: Colors.white)
                            : null,
                      );
                    }),
                  ),
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.camera_alt, size: 18, color: _primaryColor),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            // Name - 18px bold
            Text(
              name,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                'UID: $uid',
                style: const TextStyle(color: Colors.white, fontSize: 12),
              ),
            ),
            const SizedBox(height: 16),
            // Change avatar button
            InkWell(
              onTap: _showAvatarOptions,
              borderRadius: BorderRadius.circular(20),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '更换头像',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildInfoSection() {
    return Obx(() {
      return Container(
        decoration: BoxDecoration(
          color: _cardColor,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: _isDark ? 0.3 : 0.06),
              blurRadius: 16,
              offset: const Offset(4, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            _buildInfoItem(
              icon: Icons.person_outline,
              label: '昵称',
              value: _userController.displayName,
              onTap: () => _showEditNameDialog(),
            ),
            const Divider(height: 1),
            _buildInfoItem(
              icon: Icons.calendar_today,
              label: '年龄',
              value: '${_userController.age}岁',
              onTap: () => _showEditAgeDialog(),
            ),
            const Divider(height: 1),
            _buildInfoItem(
              icon: Icons.wc,
              label: '性别',
              value: _userController.gender,
              onTap: () => _showGenderSelector(),
            ),
            const Divider(height: 1),
            _buildInfoItem(
              icon: Icons.height,
              label: '身高',
              value: '${_userController.height.toInt()} cm',
              onTap: () => _showEditHeightDialog(),
            ),
            const Divider(height: 1),
            _buildInfoItem(
              icon: Icons.monitor_weight,
              label: '体重',
              value: '${_userController.weight.toStringAsFixed(1)} kg',
              onTap: () => _showEditWeightDialog(),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildActionSection() {
    return Container(
      decoration: BoxDecoration(
        color: _cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: _isDark ? 0.3 : 0.06),
            blurRadius: 16,
            offset: const Offset(4, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Obx(() {
            final email = _userController.email;
            final phone = _userController.phone;
            return Column(
              children: [
                _buildInfoItem(
                  icon: Icons.email_outlined,
                  label: '邮箱',
                  value: email.isNotEmpty ? _maskEmail(email) : '未绑定',
                  onTap: () => _showEmailInfo(email),
                ),
                const Divider(height: 1),
                _buildInfoItem(
                  icon: Icons.phone_android,
                  label: '手机',
                  value: phone.isNotEmpty ? _maskPhone(phone) : '未绑定',
                  onTap: () => _showBindPhoneDialog(),
                ),
              ],
            );
          }),
          const Divider(height: 1),
          _buildInfoItem(
            icon: Icons.photo_camera,
            label: '更换头像',
            value: '',
            showArrow: true,
            onTap: () => _showAvatarOptions(),
          ),
          const Divider(height: 1),
          _buildInfoItem(
            icon: Icons.qr_code,
            label: '我的二维码',
            value: '',
            showArrow: true,
            onTap: () => _showMyQRCode(),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoItem({
    required IconData icon,
    required String label,
    required String value,
    required VoidCallback onTap,
    bool showArrow = false,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: _iconBgColor,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: _primaryColor, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(fontSize: 14, color: _textPrimary),
                  ),
                  if (value.isNotEmpty)
                    Text(
                      value,
                      style: TextStyle(fontSize: 13, color: _textSecondary),
                    ),
                ],
              ),
            ),
            if (showArrow || value.isEmpty)
              Icon(Icons.chevron_right, color: _textSecondary),
          ],
        ),
      ),
    );
  }

  String _maskEmail(String email) {
    if (email.length <= 4) return email;
    final parts = email.split('@');
    final local = parts[0];
    final masked = local.substring(0, 2) + '***' + local.substring(local.length - 1);
    return '$masked@${parts[1]}';
  }

  String _maskPhone(String phone) {
    if (phone.length < 8) return phone;
    return '${phone.substring(0, 3)}****${phone.substring(phone.length - 4)}';
  }

  void _showAvatarOptions() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(Icons.photo_camera, color: _primaryColor),
              title: const Text('拍照'),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library, color: Colors.blue),
              title: const Text('从相册选择'),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.gallery);
              },
            ),
            if (_userController.avatar.isNotEmpty)
              ListTile(
                leading: const Icon(Icons.delete, color: Colors.red),
                title: const Text('移除头像'),
                onTap: () async {
                  Navigator.pop(context);
                  await _userController.updateAvatar('');
                  Get.snackbar('成功', '头像已移除', backgroundColor: _primaryColor, colorText: Colors.white);
                },
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final image = await _imagePicker.pickImage(source: source, maxWidth: 500, maxHeight: 500);
      if (image != null && mounted) {
        await _userController.updateAvatar(image.path);
        Get.snackbar('成功', '头像已更新', backgroundColor: _primaryColor, colorText: Colors.white);
      }
    } catch (e) {
      if (mounted) {
        Get.snackbar('错误', '头像上传失败: $e', backgroundColor: Colors.red, colorText: Colors.white);
      }
    }
  }

  void _showEditNameDialog() {
    final controller = TextEditingController(text: _userController.displayName);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('修改昵称'),
        content: TextField(
          controller: controller,
          decoration: InputDecoration(
            labelText: '昵称',
            hintText: '请输入新昵称',
            filled: true,
            fillColor: _inputBgColor,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
          ),
          maxLength: 20,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text('取消', style: TextStyle(color: _textSecondary))),
          ElevatedButton(
            onPressed: () async {
              if (controller.text.trim().isNotEmpty) {
                await _userController.updateProfile(nickname: controller.text.trim());
                Navigator.pop(context);
                Get.snackbar('成功', '昵称已修改', backgroundColor: _primaryColor, colorText: Colors.white);
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: _primaryColor,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
            ),
            child: const Text('保存', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showEditAgeDialog() {
    int age = _userController.age;
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text('修改年龄'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    icon: Icon(Icons.remove_circle, color: _primaryColor),
                    onPressed: age > 1 ? () => setDialogState(() => age--) : null,
                  ),
                  const SizedBox(width: 20),
                  Text('$age', style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
                  const Text(' 岁'),
                  const SizedBox(width: 20),
                  IconButton(
                    icon: Icon(Icons.add_circle, color: _primaryColor),
                    onPressed: age < 120 ? () => setDialogState(() => age++) : null,
                  ),
                ],
              ),
              Slider(
                value: age.toDouble(),
                min: 1,
                max: 120,
                activeColor: _primaryColor,
                onChanged: (v) => setDialogState(() => age = v.toInt()),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: Text('取消', style: TextStyle(color: _textSecondary))),
            ElevatedButton(
              onPressed: () async {
                await _userController.updateProfile(age: age);
                Navigator.pop(context);
                Get.snackbar('成功', '年龄已修改', backgroundColor: _primaryColor, colorText: Colors.white);
              },
              style: ElevatedButton.styleFrom(backgroundColor: _primaryColor),
              child: const Text('保存', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  void _showGenderSelector() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('选择性别'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.male, color: Colors.blue),
              title: const Text('男'),
              selected: _userController.gender == '男',
              onTap: () async {
                await _userController.updateProfile(gender: '男');
                Navigator.pop(context);
                Get.snackbar('成功', '性别已修改', backgroundColor: _primaryColor, colorText: Colors.white);
              },
            ),
            ListTile(
              leading: const Icon(Icons.female, color: Colors.pink),
              title: const Text('女'),
              selected: _userController.gender == '女',
              onTap: () async {
                await _userController.updateProfile(gender: '女');
                Navigator.pop(context);
                Get.snackbar('成功', '性别已修改', backgroundColor: _primaryColor, colorText: Colors.white);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showEditHeightDialog() {
    int height = _userController.height.toInt();
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text('修改身高'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    icon: Icon(Icons.remove_circle, color: _primaryColor),
                    onPressed: height > 50 ? () => setDialogState(() => height--) : null,
                  ),
                  const SizedBox(width: 20),
                  Text('$height', style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
                  const Text(' cm'),
                  const SizedBox(width: 20),
                  IconButton(
                    icon: Icon(Icons.add_circle, color: _primaryColor),
                    onPressed: height < 250 ? () => setDialogState(() => height++) : null,
                  ),
                ],
              ),
              Slider(
                value: height.toDouble(),
                min: 50,
                max: 250,
                activeColor: _primaryColor,
                onChanged: (v) => setDialogState(() => height = v.toInt()),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: Text('取消', style: TextStyle(color: _textSecondary))),
            ElevatedButton(
              onPressed: () async {
                await _userController.updateProfile(height: height.toDouble());
                Navigator.pop(context);
                Get.snackbar('成功', '身高已修改', backgroundColor: _primaryColor, colorText: Colors.white);
              },
              style: ElevatedButton.styleFrom(backgroundColor: _primaryColor),
              child: const Text('保存', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  void _showEditWeightDialog() {
    double weight = _userController.weight;
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text('修改体重'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    icon: Icon(Icons.remove_circle, color: _primaryColor),
                    onPressed: weight > 10 ? () => setDialogState(() => weight -= 0.5) : null,
                  ),
                  const SizedBox(width: 20),
                  Text(weight.toStringAsFixed(1), style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
                  const Text(' kg'),
                  const SizedBox(width: 20),
                  IconButton(
                    icon: Icon(Icons.add_circle, color: _primaryColor),
                    onPressed: weight < 300 ? () => setDialogState(() => weight += 0.5) : null,
                  ),
                ],
              ),
              Slider(
                value: weight,
                min: 10,
                max: 300,
                divisions: 580,
                activeColor: _primaryColor,
                onChanged: (v) => setDialogState(() => weight = v),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: Text('取消', style: TextStyle(color: _textSecondary))),
            ElevatedButton(
              onPressed: () async {
                await _userController.updateProfile(weight: weight);
                Navigator.pop(context);
                Get.snackbar('成功', '体重已修改', backgroundColor: _primaryColor, colorText: Colors.white);
              },
              style: ElevatedButton.styleFrom(backgroundColor: _primaryColor),
              child: const Text('保存', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  void _showEmailInfo(String email) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('邮箱信息'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('当前邮箱: $email'),
            const SizedBox(height: 16),
            Text('邮箱用于登录和找回密码，如需修改请联系客服。', style: TextStyle(color: _textSecondary)),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('知道了')),
        ],
      ),
    );
  }

  void _showBindPhoneDialog() {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('绑定手机'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: controller,
              decoration: InputDecoration(
                labelText: '手机号码',
                hintText: '请输入手机号',
                prefixText: '+86 ',
                filled: true,
                fillColor: _inputBgColor,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
              keyboardType: TextInputType.phone,
              maxLength: 11,
            ),
            const SizedBox(height: 8),
            Text('绑定手机可用于快速登录和接收通知', style: TextStyle(fontSize: 12, color: _textSecondary)),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text('取消', style: TextStyle(color: _textSecondary))),
          ElevatedButton(
            onPressed: () async {
              if (controller.text.trim().length == 11) {
                await _userController.updatePhone(controller.text.trim());
                Navigator.pop(context);
                Get.snackbar('成功', '手机绑定成功', backgroundColor: _primaryColor, colorText: Colors.white);
              } else {
                Get.snackbar('提示', '请输入正确的11位手机号', backgroundColor: Colors.orange, colorText: Colors.white);
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: _primaryColor,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
            ),
            child: const Text('绑定', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showMyQRCode() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('我的二维码'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: _isDark ? Colors.white24 : Colors.grey.shade200),
              ),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.qr_code_2, size: 100, color: _textSecondary),
                    const SizedBox(height: 8),
                    Obx(() => Text(
                      'UID: ${_userController.formattedUid}',
                      style: TextStyle(color: _textSecondary, fontWeight: FontWeight.bold),
                    )),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text('让好友扫描二维码添加你为好友', style: TextStyle(color: _textSecondary, fontSize: 13)),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('关闭')),
        ],
      ),
    );
  }
}

// Profile detail page colors
class ProfileDetailColors {
  static const Color primary = Color(0xFF4CAF50);
  static const Color backgroundLight = Color(0xFFF5F7FA);
  static const Color backgroundDark = Color(0xFF0D2818);
  static const Color cardDark = Color(0xFF1A2E1F);
}
