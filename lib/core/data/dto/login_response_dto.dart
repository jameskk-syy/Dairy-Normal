import '../../../feature/auth/domain/models/login_response.dart';

class LoginResponseDto extends LoginResponse {
  const LoginResponseDto({super.id, super.username, super.mobile, super.roles, super.token, super.tenantId});

  factory LoginResponseDto.fromJson(Map<String, dynamic> json) {
    return LoginResponseDto(
      id: json['id'],
      username: json['username'],
      mobile: json['mobile'],
      roles: json['roles'] != null ? (json['roles'] as List).map((i) => RolesDto.fromJson(i)).toList() : null,
      token: json['token'],
      tenantId: json['tenantId']
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'mobile': mobile,
      'roles': roles?.map((e) => e.toJson()).toList(),
      'token': token,
      'tenantId': tenantId
    };
  }

}

class RolesDto extends Roles {

  const RolesDto({super.name, super.accessRights});

  factory RolesDto.fromJson(Map<String, dynamic> json) {
    return RolesDto(
      name: json['name'],
      accessRights: json['accessRights'] != null ? (json['accessRights'] as List).map((i) => AccessRightsDto.fromJson(i)).toList() : null,
    );
  }



}

class AccessRightsDto extends AccessRights {

  const AccessRightsDto({super.name, super.accessRights});
  factory AccessRightsDto.fromJson(Map<String, dynamic> json) {
    return AccessRightsDto(
      name: json['name'],
      accessRights: json['accessRights'],
    );
  }

  @override
  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'accessRights': accessRights,
    };
  }

}