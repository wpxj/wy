import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../../controllers/user_controller.dart';

class ProfileSetupPage extends StatefulWidget {
  final bool isFirstTime;

  const ProfileSetupPage({super.key, this.isFirstTime = true});

  @override
  State<ProfileSetupPage> createState() => _ProfileSetupPageState();
}

class _ProfileSetupPageState extends State<ProfileSetupPage> {
  final _formKey = GlobalKey<FormState>();
  final _nicknameController = TextEditingController();
  final _ageController = TextEditingController();
  final _heightController = TextEditingController();
  final _weightController = TextEditingController();

  String _gender = '男';
  bool _isLoading = false;
  bool _isFirstTime = true; // 通过 Get.arguments 获取

  final List<String> _genderOptions = ['男', '女'];

  // 保存原始值，用于部分更新
  String _originalNickname = '';
  int _originalAge = 25;
  String _originalGender = '男';
  double _originalHeight = 170;
  double _originalWeight = 65;

  @override
  void initState() {
    super.initState();
    // 从 Get.arguments 获取 isFirstTime 参数
    final args = Get.arguments;
    if (args != null && args is Map) {
      _isFirstTime = args['isFirstTime'] ?? true;
    } else {
      _isFirstTime = widget.isFirstTime;
    }

    if (!_isFirstTime) {
      _loadCurrentProfile();
    }
  }

  Future<void> _loadCurrentProfile() async {
    // 等待 UserController 加载完成
    await UserController.to.loadUserProfile();
    final controller = UserController.to;
    
    if (mounted) {
      setState(() {
        _nicknameController.text = controller.nickname;
        _ageController.text = controller.age.toString();
        _heightController.text = controller.height.toString();
        _weightController.text = controller.weight.toString();
        _gender = controller.gender;

        // 保存原始值
        _originalNickname = _nicknameController.text;
        _originalAge = controller.age;
        _originalGender = _gender;
        _originalHeight = controller.height;
        _originalWeight = controller.weight;
      });
    }
  }

  @override
  void dispose() {
    _nicknameController.dispose();
    _ageController.dispose();
    _heightController.dispose();
    _weightController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final nickname = _nicknameController.text.trim();
    final age = int.tryParse(_ageController.text) ?? 25;
    final height = double.tryParse(_heightController.text) ?? 170;
    final weight = double.tryParse(_weightController.text) ?? 65;

    final userController = UserController.to;
    bool success;

    // 如果是首次设置，使用完整保存
    // 如果是编辑，使用部分更新
    if (_isFirstTime) {
      success = await userController.saveProfile(
        nickname: nickname,
        age: age,
        gender: _gender,
        height: height,
        weight: weight,
      );
    } else {
      // 只更新有变化的字段
      success = await userController.updateProfile(
        nickname: nickname.isNotEmpty && nickname != _originalNickname ? nickname : null,
        age: age != _originalAge ? age : null,
        gender: _gender != _originalGender ? _gender : null,
        height: height != _originalHeight ? height : null,
        weight: weight != _originalWeight ? weight : null,
      );
    }

    setState(() => _isLoading = false);

    if (success) {
      // 如果是首次设置，跳转到主页
      if (_isFirstTime) {
        Get.offAllNamed('/home');
        Get.snackbar(
          '保存成功',
          '您的个人信息已保存',
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.green.shade50,
          colorText: Colors.green.shade700,
        );
      } else {
        // 先退出，再显示提示（提示会显示在个人中心页面）
        Get.back(result: true);
        Get.snackbar(
          '保存成功',
          '您的个人信息已更新',
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.green.shade50,
          colorText: Colors.green.shade700,
        );
      }
    } else {
      Get.snackbar(
        '保存失败',
        '请稍后重试',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red.shade50,
        colorText: Colors.red.shade700,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: Text(_isFirstTime ? '完善您的资料' : '编辑个人资料'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0,
        automaticallyImplyLeading: !_isFirstTime,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 欢迎提示（首次设置时显示）
              if (_isFirstTime) ...[
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF4CAF50), Color(0xFF8BC34A)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.favorite,
                        size: 48,
                        color: Colors.white,
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        '欢迎使用黄精健康',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '填写以下信息，帮助我们更好地为您服务',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.9),
                          fontSize: 14,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
              ],

              // 表单卡片
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 10,
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '基本信息',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 20),

                    // 昵称
                    _buildTextField(
                      controller: _nicknameController,
                      label: '昵称',
                      hint: '请输入您的昵称',
                      icon: Icons.person_outline,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return '请输入昵称';
                        }
                        if (value.length < 2) {
                          return '昵称至少2个字符';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    // 性别选择
                    _buildGenderSelector(),
                    const SizedBox(height: 16),

                    // 年龄
                    _buildTextField(
                      controller: _ageController,
                      label: '年龄',
                      hint: '请输入您的年龄',
                      icon: Icons.cake_outlined,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return '请输入年龄';
                        }
                        final age = int.tryParse(value);
                        if (age == null || age < 1 || age > 120) {
                          return '请输入有效的年龄 (1-120)';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    // 身高
                    _buildTextField(
                      controller: _heightController,
                      label: '身高 (cm)',
                      hint: '请输入您的身高',
                      icon: Icons.height,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,1}')),
                      ],
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return '请输入身高';
                        }
                        final height = double.tryParse(value);
                        if (height == null || height < 50 || height > 250) {
                          return '请输入有效的身高 (50-250cm)';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    // 体重
                    _buildTextField(
                      controller: _weightController,
                      label: '体重 (kg)',
                      hint: '请输入您的体重',
                      icon: Icons.monitor_weight_outlined,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,1}')),
                      ],
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return '请输入体重';
                        }
                        final weight = double.tryParse(value);
                        if (weight == null || weight < 10 || weight > 300) {
                          return '请输入有效的体重 (10-300kg)';
                        }
                        return null;
                      },
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // 提交按钮
              Container(
                height: 56,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF4CAF50), Color(0xFF8BC34A)],
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                  ),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF4CAF50).withValues(alpha: 0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _handleSubmit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : Text(
                          _isFirstTime ? '开始使用' : '保存',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                ),
              ),

              // 跳过按钮（首次设置时显示）
              if (_isFirstTime) ...[
                const SizedBox(height: 16),
                TextButton(
                  onPressed: () => Get.offAllNamed('/home'),
                  child: const Text(
                    '稍后填写',
                    style: TextStyle(color: Colors.grey),
                  ),
                ),
              ],

              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    TextInputType? keyboardType,
    List<TextInputFormatter>? inputFormatters,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon, color: Colors.green),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.green, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.red),
        ),
        filled: true,
        fillColor: Colors.grey.shade50,
      ),
      validator: validator,
    );
  }

  Widget _buildGenderSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.wc, color: Colors.green, size: 20),
            const SizedBox(width: 8),
            Text(
              '性别',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey.shade700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: _genderOptions.map((gender) {
            final isSelected = _gender == gender;
            return Expanded(
              child: GestureDetector(
                onTap: () => setState(() => _gender = gender),
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    color: isSelected ? Colors.green : Colors.grey.shade50,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isSelected ? Colors.green : Colors.grey.shade300,
                    ),
                  ),
                  child: Text(
                    gender,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: isSelected ? Colors.white : Colors.grey.shade700,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}
