import 'package:app_nhan_tin/model/user.dart';
import 'package:flutter/material.dart';
import '../db/user_database.dart'; // nơi chứa danh sách người dùng
import '../services/auth_service.dart';
import 'package:intl/intl.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

class UpdateProfileScreen extends StatefulWidget {
  final User? currentUser;
  const UpdateProfileScreen({super.key, this.currentUser});
  @override
  State<UpdateProfileScreen> createState() => _UpdateProfileScreenState();
}

class _UpdateProfileScreenState extends State<UpdateProfileScreen> {
  final AuthService _authService = AuthService();
  final _formKey = GlobalKey<FormState>();
  final _dateofBirthController = TextEditingController();
  final _emailcontroller = TextEditingController();
  final _passwordcontroller = TextEditingController();
  final _passwordrepeatcontroller = TextEditingController();
  final _phonecontroller = TextEditingController();
  final _namecontroller = TextEditingController();
  String? _avatarImage;
  final ImagePicker _picker = ImagePicker();
  String? _email;
  String? _password;
  int? _gentle= 2;
  String ? _name;
  bool _isagree = false;
  bool _isObscure = true;
  String? _phone;
  String? _userid;
  DateTime _dateofBirth = DateTime.now();
  final _useridcontroller = TextEditingController();
  @override
  void initState() {
  super.initState();
  if (widget.currentUser != null) {
    _namecontroller.text = widget.currentUser!.name;
    _emailcontroller.text = widget.currentUser!.gmail;
    _phonecontroller.text = widget.currentUser!.phone;
    _useridcontroller.text = widget.currentUser!.id!; // vì id là String
    _dateofBirthController.text = widget.currentUser!.dateOfBirth!;

    if(widget.currentUser!.sex==1){
      _gentle = 1;
    }else{
      _gentle = 0;
    }
  }
  }
  Future<void> _update() async {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();
      User updatedUser = User(
        id: widget.currentUser!.id,
        name: _namecontroller.text,
        gmail: _emailcontroller.text,
        sex: _gentle,
        phone: _phonecontroller.text,
        avatar: _avatarImage ?? widget.currentUser?.avatar ?? "",
        dateOfBirth: _dateofBirthController.text,
        password: widget.currentUser!.password,
      );

      await UserDatabase.instance.updateUser(updatedUser); // Cập nhật DB
      Navigator.pop(context, updatedUser); // Trở về trang trước);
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
//hàm lấy ảnh từ nguồn nào đó
  Future<void> _pickImage(ImageSource source) async {
    final pickedFile = await _picker.pickImage(source: source);
    if (pickedFile != null) {
      setState(() {
        widget.currentUser!.avatar = pickedFile.path;
        _avatarImage = pickedFile.path;
      }
      );
    }else{
      setState(() {
        widget.currentUser!.avatar = widget.currentUser!.avatar;
        _avatarImage = widget.currentUser!.avatar;
      });
    }
  }
  @override
  Widget build(BuildContext context) {
  return Scaffold(
    appBar: AppBar(
      title: const Text(
        'Thông tin người dùng',
        style: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.bold,
          color: Colors.white
        ),
      ),
        backgroundColor: Colors.deepOrange,
      ),
    body:SafeArea( child :SingleChildScrollView(
      padding: EdgeInsets.all(17.0),
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            GestureDetector(
              onTap: _showImagePickerOptions,
              child: SizedBox(
                width: 120,  // = 2 * radius
                height: 120,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    CircleAvatar(
                      radius: 60,
                      backgroundImage: widget.currentUser?.avatar != null
                          ? FileImage(File(widget.currentUser!.avatar!))
                          : const AssetImage("assets/images/avatar.jpg") as ImageProvider,
                    ),
                    Positioned(
                      bottom: 8,
                      right: 0,
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.grey.withOpacity(0.6),
                          shape: BoxShape.circle,
                        ),
                        padding: const EdgeInsets.all(6),
                        child: const Icon(
                          Icons.camera_alt,
                          size: 20,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 16),
  TextFormField(
  controller: _namecontroller,
  onSaved: (value) {
  _name = value;
  },
  keyboardType: TextInputType.text,
  validator: (value) {
  if (value!.isEmpty) {
  return "Vui lòng nhập họ tên";
  } else {
  return null;
  }
  },
  decoration: InputDecoration(
  labelText: "Họ và tên",
  hintText: "Nhập họ và tên",
  border: OutlineInputBorder(
  borderRadius: BorderRadius.circular(100),
  ),
  prefixIcon: Icon(Icons.person),
  suffixIcon: IconButton(
  onPressed: () {
  _namecontroller.clear();
  },
  icon: Icon(Icons.clear),
  ),
  filled: true,
  fillColor: Colors.white60,
  ),
  ),
  SizedBox(height: 8),
  Row(
  children: [
  SizedBox(width: 9),
  Text("Giới tính",
  style: TextStyle(
  fontSize: 19, fontWeight: FontWeight.bold))
  ],
  ),
  FormField<int>(
  initialValue: 1,
  onSaved: (value){
  _gentle = value;
  },
  validator: (value) {
  if (value == null) {
  return "Vui lòng chọn giới tính";
  }
  return null;
  },
  builder: (FormFieldState<int> state) {
  return Column(
  crossAxisAlignment: CrossAxisAlignment.start,
  children: [
  Row(
  children: [
  Expanded(
  child: RadioListTile<int>(
  title: Text('Nam'),
  value: 1,
  groupValue: state.value,
  onChanged: (value) {
  state.didChange(value); // Không cần setState
  }
  ),
  ),
  Expanded(
  child: RadioListTile<int>(
  title: Text('Nữ'),
  value: 0,
  groupValue: state.value,
  onChanged: (value) {
  state.didChange(value);
  },
  ),
  ),
  ],
  ),
  if (state.hasError)
  Padding(
  padding: EdgeInsets.only(top: 8.0),
  child: Text(
  state.errorText!,
  style: TextStyle(color: Colors.red),
  ),
  ),
  ],
  );
  },
  ),
  SizedBox(height: 10),
  TextFormField(
  controller: _dateofBirthController,
  decoration: InputDecoration(
  labelText: "Ngày sinh",
  filled: true,
  fillColor: Colors.white60,
  hintText: "Chọn ngày sinh của bạn",
  border: OutlineInputBorder(
  borderRadius: BorderRadius.circular(100),
  ),
  suffixIcon: Icon(Icons.calendar_today),
  ),
  readOnly: true,
  onTap: () async {
  DateTime? pickedDate = await showDatePicker(
  context: context,
  firstDate: DateTime(1900),
  lastDate: DateTime(2025));
  if (pickedDate != null) {
  String formattedDate =
  DateFormat('dd/MM/yyyy').format(pickedDate);
  setState(() {
  _dateofBirthController.text = formattedDate;
  _dateofBirth = pickedDate;
  });
  }
  },
  validator: (value) {
  if (value!.isEmpty) {
  return "Vui lòng chọn ngày sinh";
  } else {
  return null;
  }
  },
  ),
  SizedBox(height: 25),
  TextFormField(
  controller: _emailcontroller,
  onSaved: (value) {
  _email = value;
  },
  keyboardType: TextInputType.visiblePassword,
  validator: (value) {
  if (value!.isEmpty) {
  return "Vui lòng nhập email";
  } else if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$')
      .hasMatch(value)) {
  return "Email không hợp lệ";
  } else {
  return null;
  }
  },
  decoration: InputDecoration(
  labelText: "Email",
  hintText: "Nhập email",
  border: OutlineInputBorder(
  borderRadius: BorderRadius.circular(100),
  ),
  prefixIcon: Icon(Icons.email),
  suffixIcon: IconButton(
  onPressed: () {
  _emailcontroller.clear();
  },
  icon: Icon(Icons.clear),
  ),
  filled: true,
  fillColor: Colors.white60,
  ),
  ),
  SizedBox(height: 25),
  TextFormField(
  controller: _phonecontroller,
  onSaved: (value) {
  _phone = value;
  },
  keyboardType: TextInputType.visiblePassword,
  decoration: InputDecoration(
  labelText: "Số điện thoại",
  hintText: "Nhập số điện thoại",
  border: OutlineInputBorder(
  borderRadius: BorderRadius.circular(100),
  ),
  prefixIcon: Icon(Icons.phone),
  suffixIcon: IconButton(
  onPressed: () {
  _phonecontroller.clear();
  },
  icon: Icon(Icons.clear),
  ),
  filled: true,
  fillColor: Colors.white60,
  ),
  validator: (value){
  if(value!.isEmpty){
  return "Vui lòng nhập số điện thoại";
  }else if(!RegExp(r'^[0-9]{10}$').hasMatch(value)){
  return "Số điện thoại không hợp lệ";
  }else {
  return null;
  }
  }
  ),
  SizedBox(height: 30),
  Row(
  mainAxisAlignment: MainAxisAlignment.center,
  children: [
  ElevatedButton(
  onPressed: _update,
  style: ButtonStyle(
  backgroundColor: MaterialStateProperty.all<Color>(Colors.blueAccent),
  fixedSize: MaterialStateProperty.all<Size>(Size(130, 40)),
  ),
  child: Text(
  "Cập nhật",
  style: TextStyle(
  fontSize: 18,
  fontWeight: FontWeight.bold,
  color: Colors.white,
  ),
  ),
  )
  ],
  )
  ],
  ),
  ),
  ),
  ),
  );
  }
  }
