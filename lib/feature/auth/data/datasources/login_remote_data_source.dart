import 'package:dio/dio.dart';
import 'package:logger/logger.dart';
import '../../../../core/data/dto/login_response_dto.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/utils/constants.dart';

abstract class LoginRemoteDataSource {
  Future<LoginResponseDto> login(String username, String password);
}

class LoginRemoteDataSourceImpl implements LoginRemoteDataSource {
  final Dio dio;
  LoginRemoteDataSourceImpl(this.dio);

  @override
  Future<LoginResponseDto> login(String username, String password) async {
    final log = Logger();
    try {
      log.e(("Sending login request -------->>"));
      final response = await dio.post(
          '${Constants.kBaserUrl}authentication/login',
          data: {'username': username, 'password': password});
      if (response.statusCode == 200) {
        var resp = LoginResponseDto.fromJson(response.data['entity']);
        return resp;
      } else if (response.statusCode != 500) {
        // error response body
        final errorBody = response.data;
        log.e("The error thrown is ${errorBody['message']}");
        throw ServerException(
            message: errorBody['message'] ?? "Try Again Later");
      } else {
        //server error
        throw const ServerException(message: "A Server Error Occurred");
      }
    } on ServerException catch (e) {
      log.e(e.toString());
      throw ServerException(message: e.message);
    } on Exception catch (e) {
      log.e(e.toString());
      throw const ServerException(message: "A server error occurred");
    }
  }
}
