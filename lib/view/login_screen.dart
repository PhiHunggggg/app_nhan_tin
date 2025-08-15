import 'package:app_nhan_tin/view/register.dart';
import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../services/socket_service.dart';
import '../db/user_database.dart';
import 'contact_list_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _userIdController = TextEditingController();
  final AuthService _authService = AuthService();
  final TextEditingController _passwordController = TextEditingController();
  bool _isObscure = true;
  final _formKey = GlobalKey<FormState>();
  void _login() async {
    if (!_formKey.currentState!.validate()) {
      return; // Không hợp lệ, không đăng nhập
    }
    final userId = _userIdController.text.trim();
    final password = _passwordController.text.trim();

    bool success = await UserDatabase.instance.loginUser(userId, password);
    if (!success) {
      showDialog(
        context: context,
        builder: (context) =>
            AlertDialog(
              title: const Text('Đăng nhập thất bại'),
              content: const Text('Sai tài khoản hoặc mật khẩu.'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('OK'),
                ),
              ],
            ),
      );
      return;
    }
    // Lưu thông tin đăng nhập
    await _authService.login(userId);

    // Kết nối socket
    SocketService().connect(userId: userId);

    // Chuyển sang màn hình chat
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => ContactListScreen(currentUserId: userId),
      ),
    );
  }
    void _register() async {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const RegisterScreen()),
      );
    }
  @override
  void dispose() {
    _userIdController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: const Text(
              'Rainy',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white
            ),
          ),
        backgroundColor: Colors.orange,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),

        child: Form(
          key: _formKey,
          child: Column(
          children: [
            const SizedBox(height: 20),
            const Text(
              'Nhập ID người dùng để đăng nhập',
              style: TextStyle(fontSize: 18),
            ),
            const SizedBox(height: 40),
            TextFormField(
              controller: _userIdController,
              decoration: const InputDecoration(
                labelText: 'User ID',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(100)),
                )
              ),
              keyboardType: TextInputType.visiblePassword,
              autofocus: true,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Vui lòng nhập ID người dùng';
                }
                return null;
              }
            ),
            const SizedBox(height: 30),
            TextFormField(
              controller: _passwordController,
              obscureText: _isObscure,
              decoration: InputDecoration(
                labelText: 'Password',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(100)),
                ),
                suffixIcon: IconButton(
                  onPressed: () {
                    setState(() {
                      _isObscure = !_isObscure;
                    });
                  },
                  icon: Icon(
                    _isObscure?Icons.visibility:Icons.visibility_off,
                  ),
                )
              ),
              keyboardType: TextInputType.text,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Vui lòng nhập mật khẩu';
                }
                return null;
              }
            ),
            const SizedBox(height: 30),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton(
                  onPressed: _login,
                  style: ButtonStyle(
                    backgroundColor: MaterialStateProperty.all<Color>(Colors.deepOrange),
                    fixedSize: MaterialStateProperty.all<Size>(const Size(130, 40)),
                  ),
                  child: const Text('Đăng nhập',style: TextStyle(color: Colors.white,fontSize: 16,fontWeight: FontWeight.bold),),
                ),
                const SizedBox(width: 40),
                ElevatedButton(
                    onPressed: _register,
                  style: ButtonStyle(
                    backgroundColor: MaterialStateProperty.all<Color>(Colors.white),
                    fixedSize: MaterialStateProperty.all<Size>(const Size(130, 40)),

                  ),
                    child: const Text('Đăng ký',style: TextStyle(color: Colors.blueAccent,fontSize: 16,fontWeight: FontWeight.bold),),
                ),
              ],
            ),
          ],
        ),
        ),
      ),
    );
  }
}
