import 'package:app_nhan_tin/model/user.dart';
import 'package:flutter/material.dart';
import '../db/user_database.dart'; // nơi chứa danh sách người dùng
import '../services/auth_service.dart';

class UpdatePassword extends StatefulWidget {
  final User? currentUser;
  const UpdatePassword({super.key, this.currentUser});
  @override
  State<UpdatePassword> createState() => _UpdatePasswordState();
}

class _UpdatePasswordState extends State<UpdatePassword> {
  final AuthService _authService = AuthService();
  final _formKey = GlobalKey<FormState>();
  final _passwordcontroller = TextEditingController();
  final _passwordrepeatcontroller = TextEditingController();
  final _newpassword = TextEditingController();
  String? _password;
  bool _isObscure = true;
  @override
  void initState() {
    super.initState();
  }
  Future<void> _update() async {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();
      User updatedUser = User(
        id: widget.currentUser!.id,
        name: widget.currentUser!.name,
        gmail: widget.currentUser!.gmail,
        sex: widget.currentUser!.sex,
        phone: widget.currentUser!.phone,
        avatar: widget.currentUser!.avatar,
        dateOfBirth: widget.currentUser!.dateOfBirth,
        password: _newpassword.text,
      );

      await UserDatabase.instance.updateUser(updatedUser); // Cập nhật DB
      Navigator.pop(context, updatedUser); // Trở về trang trước);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Cập nhật mật khẩu',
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
              SizedBox(height: 20,),
              TextFormField(
                controller: _passwordcontroller,
                keyboardType: TextInputType.visiblePassword,
                decoration: InputDecoration(
                  labelText: "Mật khẩu cũ",
                  hintText: "Nhập mật khẩu cũ",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(100),
                  ),
                  prefixIcon: Icon(Icons.lock),
                ),
                validator: (value){
                  if(value!.isEmpty){
                    return "Vui lòng điền mật khẩu cũ";
                  }else if (value != widget.currentUser!.password){
                    return "Mật khẩu cũ không đúng";
                  }else{
                    return null;
                  }
                },
              ),
              SizedBox(height: 20,),
              TextFormField(
                controller: _newpassword,
                onSaved: (value){
                  _password=value;
                },
                decoration: InputDecoration(
                  labelText: "Mật khẩu mới",
                  hintText: "Nhập mật khẩu mới",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(100),
                  ),
                  prefixIcon: Icon(Icons.lock),
                  suffixIcon: IconButton(
                    onPressed: () {
                      setState(() {
                        _isObscure = !_isObscure;
                      });
                    },
                    icon: Icon(
                      _isObscure ? Icons.visibility : Icons.visibility_off,
                    )
                  ),
                ),
                obscureText: _isObscure,
                validator: (value) {
                  if (value!.isEmpty) {
                    return "Vui lòng nhập mật khẩu";
                  } else if (value.length < 6) {
                    return "Mật khẩu phải có ít nhất 6 ký tự";
                  } else if(!RegExp(r'^(?=.*?[A-Z])(?=.*?[a-z])(?=.*?[0-9]).{6,}$').hasMatch(value)){
                    return "Mật khẩu không đúng định dạng";
                  }else if(value == widget.currentUser!.password){
                    return "Mật khẩu mới không được trùng với mật khẩu cũ";
                  } else {
                    return null;
                  }
                }
              ),
              SizedBox(height: 20,),
              TextFormField(
                controller: _passwordrepeatcontroller,
                keyboardType: TextInputType.visiblePassword,
                decoration: InputDecoration(
                  labelText: "Nhập lại mật khẩu",
                  hintText: "Nhập lại mật khẩu",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(100),
                  ),
                  prefixIcon: Icon(Icons.lock),
                ),
                obscureText: _isObscure,
                validator: (value) {
                  if (value!.isEmpty) {
                    return "Vui lòng nhập mật khẩu";
                  } else if (value != _newpassword.text) {
                    return "Mật khẩu không khớp";
                  } else {
                    return null;
                  }
                },
              ),
              SizedBox(height: 30,),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ElevatedButton(
                    onPressed: _update,
                    style: ButtonStyle(
                      backgroundColor: MaterialStateProperty.all<Color>(Colors.blueAccent),
                      fixedSize: MaterialStateProperty.all<Size>(Size(140, 50)),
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
