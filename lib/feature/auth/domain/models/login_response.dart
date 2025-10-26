import 'package:equatable/equatable.dart';

class LoginResponse extends Equatable {
  final int? id;
  final String? username;
  final String? mobile;
  final List<Roles>? roles;
  final String? token;
  final String? tenantId;

  const LoginResponse({
    this.id,
    this.username,
    this.mobile,
    this.roles,
    this.token,
    this.tenantId
  });

  @override
  List<Object?> get props => [id, username, mobile, roles, token, tenantId];
}

class Roles extends Equatable {
  final String? name;
  final List<AccessRights>? accessRights;

  const Roles({this.name, this.accessRights});

  @override
  List<Object?> get props => [name, accessRights];

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'accessRights': accessRights?.map((e) => e.toJson()).toList(),
    };
  }
}

class AccessRights extends Equatable {
  final String? name;
  final String? accessRights;

  const AccessRights({this.name, this.accessRights});

  @override
  List<Object?> get props => [name, accessRights];

  Map<String, dynamic> toJson() {
    return {'name': name, 'accessRights': accessRights};
  }
}
