import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../services/auth_service.dart';
import '../../services/invite_service.dart';
import '../../services/biometric_service.dart';
import '../../services/settings_service.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final BiometricService _biometricService = BiometricService.instance;
  final SettingsService _settingsService = SettingsService.instance;
  
  bool _obscurePassword = true;
  bool _isLoading = false;
  bool _isRegisterMode = false; // 注册模式切换
  bool _obscureConfirmPassword = true;
  final _confirmPasswordController = TextEditingController();
  final _inviteCodeController = TextEditingController();
  
  // 生物识别相关
  bool _biometricEnabled = false;
  bool _biometricAvailable = false;
  String _biometricTypeName = '生物识别';

@override
  void initState() {
    super.initState();
    try {
      _checkBiometricLogin();
    } catch (e, stack) {
      debugPrint('[LoginPage] 初始化异常: $e');
      debugPrint('[LoginPage] 堆栈: $stack');
    }
  }

  Future<void> _checkBiometricLogin() async {
    await _settingsService.init();
    final isAvailable = await _biometricService.isDeviceSupported();
    final biometricName = await _biometricService.getBiometricTypeName();
    final isEnabled = _settingsService.biometricLogin;
    
    if (mounted) {
      setState(() {
        _biometricAvailable = isAvailable;
        _biometricEnabled = isEnabled && isAvailable;
        _biometricTypeName = biometricName;
      });
      
      // 如果生物识别已启用，自动尝试登录
      if (_biometricEnabled) {
        _handleBiometricLogin();
      }
    }
  }

  Future<void> _handleBiometricLogin() async {
    final success = await _biometricService.authenticate(
      reason: '使用 $_biometricTypeName 登录黄精健康',
    );
    
    if (success) {
      // 验证成功，直接跳转
      await _navigateToNextPage();
    }
  }

@override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _inviteCodeController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    if (_isRegisterMode) {
      // 注册模式
      await _handleRegister();
    } else {
      // 登录模式
      await _handleLogin();
    }

    setState(() => _isLoading = false);
  }

  /// 检查并跳转页面
  Future<void> _navigateToNextPage() async {
    // 检查是否需要完善资料
    final isSetupNeeded = await AuthService.instance.isProfileSetupNeeded();

    if (isSetupNeeded) {
      // 需要完善资料
      Get.offAllNamed('/profile-setup', arguments: {'isFirstTime': true});
    } else {
      // 直接跳转到主页
      Get.offAllNamed('/home');
    }
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final result = await AuthService.instance.signIn(
      email: _emailController.text.trim(),
      password: _passwordController.text,
    );

    setState(() => _isLoading = false);

    if (result.isSuccess) {
      // 检查是否需要完善资料
      await _navigateToNextPage();
    } else {
      Get.snackbar(
        '登录失败',
        result.message,
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red.shade50,
        colorText: Colors.red.shade700,
        margin: const EdgeInsets.all(16),
        borderRadius: 12,
        icon: Icon(Icons.error_outline, color: Colors.red.shade700),
      );
    }
  }

  Future<void> _handleRegister() async {
    final inviteCode = _inviteCodeController.text.trim();
    
    // 验证邀请码（如果填写了）
    if (inviteCode.isNotEmpty) {
      final inviteResult = await InviteService.instance.validateInviteCode(inviteCode);
      if (!inviteResult.isValid) {
        Get.snackbar(
          '邀请码无效',
          inviteResult.message,
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.red.shade50,
          colorText: Colors.red.shade700,
          margin: const EdgeInsets.all(16),
          borderRadius: 12,
        );
        return;
      }
    }

    final result = await AuthService.instance.signUp(
      email: _emailController.text.trim(),
      password: _passwordController.text,
    );

    if (result.isSuccess) {
      // 如果有邀请码，记录邀请关系
      if (inviteCode.isNotEmpty) {
        final inviteResult = await InviteService.instance.validateInviteCode(inviteCode);
        if (inviteResult.isValid && inviteResult.inviterId != null) {
          await InviteService.instance.recordInviteUsage(
            inviteResult.inviterId!,
            result.user?.id ?? '',
          );
        }
      }
      
      Get.snackbar(
        '注册成功',
        '欢迎加入黄精健康！',
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.green.shade50,
        colorText: Colors.green.shade700,
        margin: const EdgeInsets.all(16),
        borderRadius: 12,
        icon: Icon(Icons.check_circle_outline, color: Colors.green.shade700),
      );
      
      // 注册成功后自动登录
      final loginResult = await AuthService.instance.signIn(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );
      
      if (loginResult.isSuccess) {
        // 检查是否需要完善资料（首次注册需要完善）
        Get.offAllNamed('/profile-setup', arguments: {'isFirstTime': true});
      } else {
        // 登录失败，回到登录页面
        setState(() => _isRegisterMode = false);
      }
    } else {
      Get.snackbar(
        '注册失败',
        result.message,
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red.shade50,
        colorText: Colors.red.shade700,
        margin: const EdgeInsets.all(16),
        borderRadius: 12,
        icon: Icon(Icons.error_outline, color: Colors.red.shade700),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    try {
      return Scaffold(
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 60),
                  // Logo & 标题
                  _buildHeader(),
                  const SizedBox(height: 60),
                  // 邮箱输入框
                  _buildEmailField(),
                  const SizedBox(height: 20),
                  // 密码输入框
                  _buildPasswordField(),
                  // 注册模式：确认密码和邀请码
                  if (_isRegisterMode) ...[
                    const SizedBox(height: 20),
                    _buildConfirmPasswordField(),
                    const SizedBox(height: 20),
                    _buildInviteCodeField(),
                  ],
                  if (!_isRegisterMode) ...[
                    const SizedBox(height: 12),
                    _buildForgotPassword(),
                  ],
                  const SizedBox(height: 32),
                  // 提交按钮
                  _buildSubmitButton(),
                  // 生物识别登录按钮
                  _buildBiometricButton(),
                  const SizedBox(height: 24),
                  // 切换登录/注册
                  _buildToggleLink(),
                ],
              ),
            ),
          ),
        ),
      );
    } catch (e, stack) {
      debugPrint('[LoginPage] 构建异常: $e');
      debugPrint('[LoginPage] 堆栈: $stack');
      // 返回一个简单的错误占位符，避免白屏
      return Scaffold(
        body: Center(
          child: Text(
            '页面加载异常',
            style: TextStyle(color: Colors.red),
          ),
        ),
      );
    }
  }

  Widget _buildHeader() {
    return Column(
      children: [
        Container(
          width: 100,
          height: 100,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.teal.shade400, Colors.teal.shade600],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(25),
            boxShadow: [
              BoxShadow(
                color: Colors.teal.withValues(alpha: 0.3),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: const Icon(
            Icons.favorite,
            size: 50,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 24),
        Text(
          _isRegisterMode ? '创建账号' : '黄精健康',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: Colors.grey.shade800,
            letterSpacing: 1,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          _isRegisterMode ? '填写信息完成注册' : '登录以继续',
          style: TextStyle(
            fontSize: 16,
            color: Colors.grey.shade500,
          ),
        ),
      ],
    );
  }

  Widget _buildEmailField() {
    return TextFormField(
      controller: _emailController,
      keyboardType: TextInputType.emailAddress,
      textInputAction: TextInputAction.next,
      decoration: InputDecoration(
        labelText: '邮箱',
        hintText: '请输入邮箱',
        prefixIcon: Icon(Icons.email_outlined, color: Colors.teal.shade400),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.teal.shade400, width: 2),
        ),
        filled: true,
        fillColor: Colors.grey.shade50,
      ),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return '请输入邮箱';
        }
        if (!GetUtils.isEmail(value)) {
          return '请输入有效的邮箱地址';
        }
        return null;
      },
    );
  }

  Widget _buildPasswordField() {
    return TextFormField(
      controller: _passwordController,
      obscureText: _obscurePassword,
      textInputAction: _isRegisterMode ? TextInputAction.next : TextInputAction.done,
      onFieldSubmitted: (_) {
        if (_isRegisterMode) {
          // Focus next field
        } else {
          _handleSubmit();
        }
      },
      decoration: InputDecoration(
        labelText: '密码',
        hintText: '请输入密码',
        prefixIcon: Icon(Icons.lock_outlined, color: Colors.teal.shade400),
        suffixIcon: IconButton(
          icon: Icon(
            _obscurePassword ? Icons.visibility_off : Icons.visibility,
            color: Colors.grey.shade400,
          ),
          onPressed: () {
            setState(() => _obscurePassword = !_obscurePassword);
          },
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.teal.shade400, width: 2),
        ),
        filled: true,
        fillColor: Colors.grey.shade50,
      ),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return '请输入密码';
        }
        if (_isRegisterMode && value.length < 6) {
          return '密码至少需要6个字符';
        }
        return null;
      },
    );
  }

  Widget _buildConfirmPasswordField() {
    return TextFormField(
      controller: _confirmPasswordController,
      obscureText: _obscureConfirmPassword,
      textInputAction: TextInputAction.next,
      decoration: InputDecoration(
        labelText: '确认密码',
        hintText: '请再次输入密码',
        prefixIcon: Icon(Icons.lock_outlined, color: Colors.teal.shade400),
        suffixIcon: IconButton(
          icon: Icon(
            _obscureConfirmPassword ? Icons.visibility_off : Icons.visibility,
            color: Colors.grey.shade400,
          ),
          onPressed: () {
            setState(() => _obscureConfirmPassword = !_obscureConfirmPassword);
          },
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.teal.shade400, width: 2),
        ),
        filled: true,
        fillColor: Colors.grey.shade50,
      ),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return '请确认密码';
        }
        if (value != _passwordController.text) {
          return '两次输入的密码不一致';
        }
        return null;
      },
    );
  }

  Widget _buildInviteCodeField() {
    return TextFormField(
      controller: _inviteCodeController,
      textCapitalization: TextCapitalization.characters,
      textInputAction: TextInputAction.done,
      onFieldSubmitted: (_) => _handleSubmit(),
      decoration: InputDecoration(
        labelText: '邀请码（选填）',
        hintText: '请输入邀请码',
        prefixIcon: Icon(Icons.card_giftcard, color: Colors.orange.shade400),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.teal.shade400, width: 2),
        ),
        filled: true,
        fillColor: Colors.orange.shade50,
      ),
    );
  }

  Widget _buildForgotPassword() {
    return Align(
      alignment: Alignment.centerRight,
      child: TextButton(
        onPressed: () {
          Get.snackbar(
            '提示',
            '请联系管理员重置密码',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.amber.shade50,
            colorText: Colors.amber.shade800,
            margin: const EdgeInsets.all(16),
            borderRadius: 12,
          );
        },
        child: Text(
          '忘记密码？',
          style: TextStyle(color: Colors.teal.shade600),
        ),
      ),
    );
  }

  Widget _buildSubmitButton() {
    return Container(
      height: 56,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.teal.shade400, Colors.teal.shade600],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.teal.withValues(alpha: 0.3),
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
                _isRegisterMode ? '注 册' : '登 录',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  letterSpacing: 4,
                ),
              ),
      ),
    );
  }

  Widget _buildBiometricButton() {
    // 只在登录模式且生物识别可用时显示
    if (_isRegisterMode || !_biometricAvailable) {
      return const SizedBox.shrink();
    }

    return Column(
      children: [
        if (_biometricEnabled) ...[
          const SizedBox(height: 16),
          const Text(
            '或',
            style: TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 16),
          GestureDetector(
            onTap: _isLoading ? null : _handleBiometricLogin,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 32),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey[300]!),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    _biometricTypeName == '面容ID' ? Icons.face : Icons.fingerprint,
                    color: Colors.teal,
                    size: 24,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '使用 $_biometricTypeName 登录',
                    style: TextStyle(
                      color: Colors.teal.shade700,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ] else ...[
          const SizedBox(height: 24),
          Text(
            '开启生物识别，快速登录',
            style: TextStyle(
              color: Colors.grey[500],
              fontSize: 12,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildToggleLink() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          _isRegisterMode ? '已有账号？' : '还没有账号？',
          style: TextStyle(color: Colors.grey.shade600),
        ),
        TextButton(
          onPressed: () {
            setState(() {
              _isRegisterMode = !_isRegisterMode;
              _formKey.currentState?.reset();
            });
          },
          child: Text(
            _isRegisterMode ? '立即登录' : '立即注册',
            style: TextStyle(
              color: Colors.teal.shade600,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }
}
