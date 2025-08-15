import 'package:flutter/material.dart';
import '../db/user_database.dart'; // nơi chứa danh sách người dùng
import '../services/auth_service.dart';
import '../view/login_screen.dart';
import 'package:intl/intl.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final AuthService _authService = AuthService();
  final _formKey = GlobalKey<FormState>();
  final _dateofBirthController = TextEditingController();
  final _emailcontroller = TextEditingController();
  final _passwordcontroller = TextEditingController();
  final _passwordrepeatcontroller = TextEditingController();
  final _phonecontroller = TextEditingController();
  final _namecontroller = TextEditingController();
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
  }
  void _register() async {
    if (!_formKey.currentState!.validate()) {
      return; // Không hợp lệ, không đăng nhập
    }
    final userId = _useridcontroller.text.trim();
    final name = _namecontroller.text.trim();
    final password = _passwordcontroller.text.trim();
    final email = _emailcontroller.text.trim();
    final dateofBirth = _dateofBirth;
    final phone = _phonecontroller.text.trim();
    final sex = _gentle!;
    bool success = await UserDatabase.instance.registerUser(userId, password, name, sex, dateofBirth, email, phone);
    if (!success) {
      showDialog(
        context: context,
        builder: (context) =>
            AlertDialog(
              title: const Text('Đăng ký thất bại'),
              content: const Text('Vui lòng thử lại sau.'),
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
    Navigator.pop(context);
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
            'Đăng ký',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.white
          ),
        ),
        backgroundColor: Colors.orange,
      ),
      body:SafeArea( child :SingleChildScrollView(
        padding: EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              SizedBox(height: 5,),
              Text(
                "Thông tin đăng ký",
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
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
              SizedBox(height: 20),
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
              SizedBox(height: 20),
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
              SizedBox(height: 20),
              TextFormField(
                controller: _useridcontroller,
                onSaved: (value) {
                  _userid = value;
                },
                keyboardType: TextInputType.visiblePassword,
                validator: (value) {
                  if (value!.isEmpty) {
                    return "Vui lòng nhập họ tên";
                  } else {
                    return null;
                  }
                },
                decoration: InputDecoration(
                  labelText: "UserID",
                  hintText: "Nhập tên đăng nhập",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(100),
                  ),
                  prefixIcon: Icon(Icons.person),
                  suffixIcon: IconButton(
                    onPressed: () {
                      _useridcontroller.clear();
                    },
                    icon: Icon(Icons.clear),
                  ),
                  filled: true,
                  fillColor: Colors.white60,
                ),
              ),
              SizedBox(height: 20),
              TextFormField(
                controller: _passwordcontroller,
                onSaved: (value) {
                  _password = value;
                },
                obscureText: _isObscure,
                decoration: InputDecoration(
                  labelText: "Mật khẩu",
                  hintText: "Nhập mật khẩu",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(100),
                  ),
                  helperText:
                  "Nhập mật khẩu gồm cả chữ hoa, chữ thường và kí tự",
                  prefixIcon: Icon(Icons.lock),
                  suffixIcon: IconButton(
                    onPressed: () {
                      setState(() {
                        _isObscure = !_isObscure;
                      });
                    },
                    icon: Icon(
                      _isObscure ? Icons.visibility : Icons.visibility_off,
                    ),
                  ),
                  filled: true,
                  fillColor: Colors.white60,
                ),
                validator: (value) {
                  if (value!.isEmpty) {
                    return "Vui lòng nhập mật khẩu";
                  } else if (value.length < 6) {
                    return "Mật khẩu không ít hơn 6 kí tự";
                  } else if (!RegExp(
                      r'^(?=.*?[A-Z])(?=.*?[a-z])(?=.*?[0-9]).{6,}$')
                      .hasMatch(value)) {
                    return "Mật khẩu phải gồm chữ cái thường, in hoa và chữ số";
                  } else {
                    return null;
                  }
                },
              ),
              SizedBox(height: 20),
              TextFormField(
                controller: _passwordrepeatcontroller,
                obscureText: _isObscure,
                keyboardType: TextInputType.visiblePassword,
                validator: (value) {
                  if (value!.isEmpty) {
                    return "Vui lòng xác nhận lại mật khẩu";
                  } else if (value != _passwordcontroller.text) {
                    return "Mật khẩu không khớp";
                  } else {
                    return null;
                  }
                },
                decoration: InputDecoration(
                  labelText: "Xác nhận mật khẩu",
                  hintText: "Nhập lại mật khẩu",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(100),
                  ),
                  prefixIcon: Icon(Icons.lock),
                  suffixIcon: IconButton(
                    onPressed: () {
                      _passwordrepeatcontroller.clear();
                    },
                    icon: Icon(Icons.clear),
                  ),
                  filled: true,
                  fillColor: Colors.white60,
                ),
              ),
              SizedBox(height: 20),
              CheckboxListTile(
                title: Text("Đồng ý với điều khoản của Rainy."),
                value: _isagree,
                onChanged: (value) {
                  setState(() {
                    _isagree = value!;
                    print("Đồng ý $_isagree");
                  });
                },
                controlAffinity: ListTileControlAffinity.leading,
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ElevatedButton(
                      onPressed: _register,
                      style: ButtonStyle(
                        backgroundColor: MaterialStateProperty.all<Color>(Colors.blueAccent),
                        fixedSize: MaterialStateProperty.all<Size>(Size(130, 40)),
                      ),
                      child: Text(
                        "Đăng ký",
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
