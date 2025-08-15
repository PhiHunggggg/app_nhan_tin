import 'package:app_nhan_tin/view/update_password.dart';
import 'package:flutter/material.dart';
import 'chat_screen.dart';
import '../db/user_database.dart'; // nơi chứa danh sách người dùng
import '../services/auth_service.dart';
import '../view/login_screen.dart';
import '../model/user.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import '../view/update_profile_screen.dart';
class ContactListScreen extends StatefulWidget {
  final String currentUserId;
  const ContactListScreen({required this.currentUserId, super.key});

  @override
  State<ContactListScreen> createState() => _ContactListScreenState();
}

class _ContactListScreenState extends State<ContactListScreen> {
  final AuthService _authService = AuthService();
  final ImagePicker _picker = ImagePicker();
  File? _avatarImage;
  late User? currentUser;
  bool isLoading = true;
  List<User> users=[];
  @override
  void initState() {
    super.initState();
    _loadUsersplus();
    _loadCurrentUser();
  }
  void _loadUsersplus() async {
    final list = await UserDatabase.instance.getAllUsers();
    for (var user in list) {
      print('User: id=${user.id}, name=${user.name}, email=${user.gmail}');
    }
    setState(() {
      users = list.where((user) => user.id.toString() != widget.currentUserId).toList();
    });
  }
  Future<void> _loadCurrentUser() async {
    final user = await UserDatabase.instance.getUserById(widget.currentUserId); // hoặc getById
    setState(() {
      currentUser = user;
    });
  }
  Future<void> _updateProfile() async{
    final updatedUser = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => UpdateProfileScreen(currentUser: currentUser),
      ),
    );
    await _loadCurrentUser();
    if (updatedUser != null) {
      setState(() {
        currentUser = updatedUser;
      });
    }
}
  Future<void> _updatePassword() async{
    final updatedUser = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => UpdatePassword(currentUser: currentUser),
      ),
    );
    await _loadCurrentUser();
    if (updatedUser != null) {
      setState(() {
        currentUser = updatedUser;
      });
    }
  }
  Future<void> _updateAvatar() async {
    if (_avatarImage != null && currentUser != null) {
      // Cập nhật đường dẫn ảnh vào currentUser
      User updatedUser = User(
        id: currentUser!.id,
        name: currentUser!.name,
        gmail: currentUser!.gmail,
        password: currentUser!.password,
        sex: currentUser!.sex,
        phone: currentUser!.phone,
        avatar: _avatarImage!.path,
        dateOfBirth: currentUser!.dateOfBirth,
      );

      await UserDatabase.instance.updateUser(updatedUser); // Cập nhật DB
      await _loadCurrentUser();
      setState(() {
        currentUser = updatedUser; // Cập nhật trong giao diện
      });
    }
  }

  Future<void> _showImagePickerOptions() async {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        height: 162,
        child: Column(
          children: [
            const Text("Chọn ảnh đại diện", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildImageSourceOption(
                  icon: Icons.camera_alt,
                  label: "Camera",
                  onTap: () => _pickImage(ImageSource.camera),
                ),
                _buildImageSourceOption(
                  icon: Icons.photo_library,
                  label: "Thư viện",
                  onTap: () => _pickImage(ImageSource.gallery),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }
  Future<void> _pickImage(ImageSource source) async {
    final pickedFile = await _picker.pickImage(source: source);
    if (pickedFile != null) {
      setState(() {
        _avatarImage = File(pickedFile.path);
      });
      await _updateAvatar(); // Gọi sau khi chọn ảnh xong
    }
  }
  Widget _buildImageSourceOption({required IconData icon, required String label, required Function() onTap}) {
    return GestureDetector(
      onTap: () {
        Navigator.pop(context);
        onTap();
      },
      child: Column(
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: Colors.blue.shade100,
            child: Icon(icon, size: 30, color: Colors.blueAccent),
          ),
          const SizedBox(height: 8),
          Text(label),
        ],
      ),
    );
  }
  @override
  Widget build(BuildContext context) {
    if (currentUser == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }
    return Scaffold(
      appBar: AppBar(
          title: InkWell(
            onTap: () {
              _updateProfile();
            },
            child: Row(
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundImage: currentUser?.avatar != null
                      ? FileImage(File(currentUser!.avatar!))
                      : AssetImage('assets/images/avatar.jpg') as ImageProvider,
                ),
                const SizedBox(width: 10),
                Text(
                  currentUser!.name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
              ],
            ),
          ),
          backgroundColor: Colors.green,
          actions: [
            PopupMenuButton<String>(
              icon: Icon(Icons.more_vert, color: Colors.white),
              onSelected: (value) {
                switch (value) {
                  case 'password':
                    _updatePassword();
                    break;
                  case 'avatar':
                  // Xử lý đổi avatar
                    _showImagePickerOptions();
                    break;
                  case 'logout':
                  // Xử lý đăng xuất
                    _authService.logout();
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (_) => const LoginScreen()),
                    );
                    break;
                }
              },
              itemBuilder: (BuildContext context) => [
                const  PopupMenuItem<String>(
                  value: 'password',
                  child: Row(
                    children: [
                      SizedBox(width: 10,),
                      Text(
                        'Đổi mật khẩu',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      SizedBox(width: 13),
                      Icon(Icons.lock),
                    ],
                  ),
                ),
                const  PopupMenuItem<String>(
                  value: 'avatar',
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(width: 20,),
                      Text(
                        'Đổi avatar',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      SizedBox(width: 17),
                      Icon(Icons.account_circle_outlined),
                    ],
                  ),
                ),
                const  PopupMenuItem<String>(
                  value: 'logout',
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(width: 20,),
                    Text(
                    'Đăng xuất',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                    ),
                      SizedBox(width: 20),
                      Icon(Icons.logout_rounded),
                    ],
                  ),
                ),
              ],
            )
            ]
      ),
      body: ListView.builder(
        itemCount: users.length,
        itemBuilder: (context, index) {
          final user = users[index];
          return ListTile(
            contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            leading: CircleAvatar(
              radius: 24,
              backgroundImage: user.avatar != null
                  ? FileImage(File(user.avatar!)) // hoặc NetworkImage nếu là URL
                  : AssetImage('assets/images/avatar.jpg') as ImageProvider,
            ),
            title: Text(
              user.name,
              style: TextStyle(fontWeight: FontWeight.bold,color: Colors.black87),
            ),
            subtitle: user.gmail != null ? Text(user.gmail) : null,
            trailing: Icon(Icons.chat_bubble_outline),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ChatScreen(
                    currentUser: currentUser,
                    receiver: user,
                  ),
                ),
              );
            },
          );
        },
      )
    );
  }
}

