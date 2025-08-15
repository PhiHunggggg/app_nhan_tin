class User{
  String? id;
  String? password;
  String name;
  int? sex;
  int? age;
  String? avatar;
  String dateOfBirth;
  String gmail;
  String phone;

  User({
    this.id,
    this.password,
    required this.name,
    required this.sex,
    this.age,
    this.avatar,
    required this.dateOfBirth,
    required this.gmail,
    required this.phone,
});

  Map<String, dynamic> toJson() => {
    'id': id,
    'password': password,
    'name': name,
    'sex': sex,
    'age': age,
    'avatar': avatar,
    'dateOfBirth': dateOfBirth,
    'gmail': gmail,
    'phone': phone,
  };

  factory User.fromJson(Map<String, dynamic> json) => User(
    id: json['id'],
    password: json['password'],
    name: json['name'],
    sex: json['sex'],
    age: json['age'],
    avatar: json['avatar'],
    dateOfBirth: json['dateOfBirth'],
    gmail: json['gmail'],
    phone: json['phone'],
  );

  User copyWith({
    String? id,
    String? password,
    String? name,
    int? sex,
    int? age,
    String? avatar,
    String? dateOfBirth,
    String? gmail,
    String? phone,
  }) {
    return User(
      id: id ?? this.id,
      password: password?? this.password,
      name: name ?? this.name,
      sex: sex ?? this.sex,
      age: age ?? this.age,
      avatar: avatar ?? this.avatar,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      gmail: gmail ?? this.gmail,
      phone: phone ?? this.phone,
    );
  }
  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      id: map['id'],
      name: map['name'],
      gmail: map['gmail'],
      phone: map['phone'],
      password: map['password'],
      sex: map['sex'] ,
      age: map['age'],
      dateOfBirth: map['dateOfBirth'],
      avatar: map['avatar'],
    );
  }
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'password': password,
      'name': name,
      'sex': sex,
      'age': age,
      'avatar': avatar,
      'dateOfBirth': dateOfBirth,
      'gmail': gmail,
      'phone': phone,
    };
  }
  @override
  String toString() {
    return 'User{id: $id,password:$password, name: $name, sex: $sex, age: $age, avatar: $avatar, dateOfBirth: $dateOfBirth, gmail: $gmail, phone: $phone}';
  }
}

