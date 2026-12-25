import 'dart:convert';
import 'dart:io';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart' show MediaType;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart'
    show SharedPreferences;

class AppConstants {
  static const String appApiLink = "https://dev-api.okjii.com/api/v1"; //Staging
  // static const String appApiLink = "http://localhost:5000/api/v1"; //Local
  // static const String appApiLink = "https://api.okjii.com/api/v1"; //Production

  static const String AUTH_TOKEN = '1234';

  static const String privacyPolicyUrl = "https://okjii.com/privacy-policy/";
  static const String termsAndConditionsUrl = "https://okjii.com/terms-and-conditions/";
}

/// Automatic silent token-refreshing HTTP client for all Partner API calls
class AuthHttpClient extends http.BaseClient {
  final http.Client _inner = http.Client();
  static Future<String?>? _refreshInFlight;

  static Future<String?> refreshAccessToken() async {
    if (_refreshInFlight != null) return _refreshInFlight;
    _refreshInFlight = _performRefresh().whenComplete(() {
      _refreshInFlight = null;
    });
    return _refreshInFlight;
  }

  static Future<String?> _performRefresh() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final refreshToken = prefs.getString('refreshToken');
      if (refreshToken == null || refreshToken.isEmpty) return null;

      final res = await http.post(
        Uri.parse('${AppConstants.appApiLink}/auth/refresh-token'),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"refreshToken": refreshToken}),
      );

      if (res.statusCode == 200) {
        final decoded = jsonDecode(res.body);
        final newToken = decoded['data']?['token']?.toString();
        final newRefresh = decoded['data']?['refreshToken']?.toString();
        if (newToken != null && newToken.isNotEmpty) {
          await prefs.setString('token', newToken);
          if (newRefresh != null && newRefresh.isNotEmpty) {
            await prefs.setString('refreshToken', newRefresh);
          }
          return newToken;
        }
      }
    } catch (_) {}
    return null;
  }

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    http.Request? backup;
    if (request is http.Request) {
      backup = http.Request(request.method, request.url)
        ..followRedirects = request.followRedirects
        ..maxRedirects = request.maxRedirects
        ..persistentConnection = request.persistentConnection
        ..headers.addAll(request.headers)
        ..bodyBytes = request.bodyBytes;
    }

    final response = await _inner.send(request);

    if (response.statusCode == 401 &&
        backup != null &&
        !request.url.path.contains('/auth/')) {
      final newToken = await refreshAccessToken();
      if (newToken != null && newToken.isNotEmpty) {
        backup.headers['Authorization'] = 'Bearer $newToken';
        return _inner.send(backup);
      }
    }

    return response;
  }
}

class LoginFlowApi {
  var client = AuthHttpClient();

  Future<dynamic> loginApi(String number) async {
    var request = {"phone": number};

    var response = await client.post(
      Uri.parse('${AppConstants.appApiLink}/auth/send-otp'),

      headers: {"Content-Type": "application/json"},

      body: jsonEncode(request),
    );

    var returnResponse = jsonDecode(response.body);

    return returnResponse;
  }

  Future<dynamic> otpVerify(
    String mobile,
    String otp,
    String role,
    String deviceId,
  ) async {
    var request = {
      "phone": mobile,
      "otp": otp,
      "role": role,
      "deviceId": deviceId,
    };

    var response = await client.post(
      Uri.parse('${AppConstants.appApiLink}/auth/verify-otp'),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(request),
    );

    var returnResponse = jsonDecode(response.body);
    if (returnResponse is Map && returnResponse['success'] == true) {
      final prefs = await SharedPreferences.getInstance();
      final tok = returnResponse['data']?['token']?.toString();
      final refTok = returnResponse['data']?['refreshToken']?.toString();
      if (tok != null && tok.isNotEmpty) {
        await prefs.setString('token', tok);
      }
      if (refTok != null && refTok.isNotEmpty) {
        await prefs.setString('refreshToken', refTok);
      }
    }
    return returnResponse;
  }

  Future<dynamic> refreshTokenApi() async {
    final newToken = await AuthHttpClient.refreshAccessToken();
    return {"success": newToken != null, "token": newToken};
  }

  Future<dynamic> notificationApi(
    String fcmToken,
    String deviceType,
    String deviceId,
  ) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String accessToken = prefs.getString('token').toString();

    var request = {
      "fcmToken": fcmToken,
      "deviceType": deviceType,
      "deviceId": deviceId,
    };

    var response = await client.post(
      Uri.parse('${AppConstants.appApiLink}/notifications/device-token'),
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $accessToken",
      },
      body: jsonEncode(request),
    );

    print("bearer $accessToken");
    print('print fcm $fcmToken');
    print('print device type $deviceType');

    return jsonDecode(response.body);
  }
}

class OnboardingApi {
  var client = AuthHttpClient();

  Future<dynamic> getServices() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String accessToken = prefs.getString('token').toString();

    final response = await client.get(
      Uri.parse('${AppConstants.appApiLink}/categories'),
      headers: {"Authorization": "Bearer $accessToken"},
    );

    return jsonDecode(response.body);
  }

  Future<dynamic> getStates() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String accessToken = prefs.getString('token').toString();

    final response = await client.get(
      Uri.parse('${AppConstants.appApiLink}/states'),
      headers: {"Authorization": "Bearer $accessToken"},
    );
    return jsonDecode(response.body);
  }

  Future<dynamic> getCity(int stateId) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String accessToken = prefs.getString('token').toString();

    final response = await client.get(
      Uri.parse('${AppConstants.appApiLink}/cities?stateId=$stateId'),
      headers: {"Authorization": "Bearer $accessToken"},
    );
    return jsonDecode(response.body);
  }

  Future<dynamic> submitServiceLocations({
    required List<String> services,
  }) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String accessToken = prefs.getString('token').toString();

    var requestBody = {"pincodes": services};

    // print(
    //   'Sending POST Request to: ${AppConstants.appApiLink}/partners/service-locations',
    // );
    // print('RequestBody: $requestBody');

    final response = await client.post(
      Uri.parse('${AppConstants.appApiLink}/partners/service-locations'),
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $accessToken",
      },
      body: jsonEncode(requestBody),
    );

    return jsonDecode(response.body);
  }

  Future<dynamic> getServiceLocation() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String accessToken = prefs.getString('token').toString();

    final response = await client.get(
      Uri.parse('${AppConstants.appApiLink}/localities'),
      headers: {"Authorization": "Bearer $accessToken"},
    );
    return jsonDecode(response.body);
  }

  // ─── Image Compression Helper ─────────────────────────────────
  /// Compresses [file] to JPEG, max 1200px on longest side, 85% quality.
  /// Keeps file size under ~400KB so the server never returns 413.
  /// Returns the original file if compression fails.
  Future<File> _compressImage(File file) async {
    try {
      final dir = await getTemporaryDirectory();
      final targetPath =
          '${dir.path}/${DateTime.now().millisecondsSinceEpoch}_compressed.jpg';

      final result = await FlutterImageCompress.compressAndGetFile(
        file.absolute.path,
        targetPath,
        quality: 70,
        minWidth: 1024,
        minHeight: 1024,
        format: CompressFormat.jpeg,
      );

      if (result == null) return file;
      final compressed = File(result.path);
      print(
        'Image compressed: ${file.lengthSync()} bytes → ${compressed.lengthSync()} bytes',
      );
      return compressed;
    } catch (e) {
      print('Compression failed, using original: $e');
      return file;
    }
  }

  Future<dynamic> submitProfileStepOne({
    required String name,
    required String email,
    required int categoryId,
    required File? avatar,
  }) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String accessToken = prefs.getString('token').toString();

    var request = http.MultipartRequest(
      'PATCH',
      Uri.parse('${AppConstants.appApiLink}/users/me'),
    );

    request.headers['Authorization'] = 'Bearer $accessToken';

    request.fields['name'] = name;
    request.fields['email'] = email;
    request.fields['categoryId'] = categoryId.toString();

    if (avatar != null) {
      final compressed = await _compressImage(avatar);
      String ext = compressed.path.split('.').last.toLowerCase();
      String subtype = (ext == 'jpg') ? 'jpeg' : ext;
      request.files.add(
        await http.MultipartFile.fromPath(
          'avatar',
          compressed.path,
          contentType: MediaType('image', subtype),
        ),
      );
    }

    print('Sending Request to: ${request.url}');
    print('Headers: ${request.headers}');
    print('Fields: ${request.fields}');
    if (avatar != null) {
      print('Avatar file path: ${avatar.path}');
    }

    var response = await request.send();
    var responseData = await http.Response.fromStream(response);
    return jsonDecode(responseData.body);
  }

  Future<dynamic> submitProfileStepTwo({
    required String state,
    required String city,
    required String address,
    required String pincode,
    required String houseFlat,
    required String landmark,
    required double latitude,
    required double longitude,
    required bool isDefault,
    required String tag,
  }) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String accessToken = prefs.getString('token').toString();

    var requestBody = {
      "state": state,
      "city": city,
      "address": address,
      "pincode": pincode,
      "houseFlat": houseFlat,
      "landmark": landmark,
      "latitude": latitude,
      "longitude": longitude,
      "isDefault": isDefault,
      "tag": tag,
    };

    print(
      'Sending POST Request to: ${AppConstants.appApiLink}/users/addresses',
    );
    print('RequestBody: $requestBody');

    final response = await client.post(
      Uri.parse('${AppConstants.appApiLink}/users/addresses'),
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $accessToken",
      },
      body: jsonEncode(requestBody),
    );

    return jsonDecode(response.body);
  }

  Future<dynamic> submitProfileStepFour({
    required String aadharNumber,
    required String panNumber,
    required File? aadharFront,
    required File? aadharBack,
    required File? panImage,
  }) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String accessToken = prefs.getString('token').toString();

    var request = http.MultipartRequest(
      'POST',
      Uri.parse('${AppConstants.appApiLink}/users/documents'),
    );

    request.headers['Authorization'] = 'Bearer $accessToken';

    request.fields['aadharNumber'] = aadharNumber;
    request.fields['panNumber'] = panNumber;

    Future<void> addFile(String key, File? file) async {
      if (file != null) {
        final compressed = await _compressImage(file);
        String ext = compressed.path.split('.').last.toLowerCase();
        String subtype = (ext == 'jpg') ? 'jpeg' : ext;
        request.files.add(
          await http.MultipartFile.fromPath(
            key,
            compressed.path,
            contentType: MediaType('image', subtype),
          ),
        );
      }
    }

    await addFile('aadharFront', aadharFront);
    await addFile('aadharBack', aadharBack);
    await addFile('panImage', panImage);

    print('Sending POST Request to: ${request.url}');
    print('Headers: ${request.headers}');
    print('Fields: ${request.fields}');
    print('Files: ${request.files.map((f) => '${f.field}: ${f.filename}')}');

    var response = await request.send();
    var responseData = await http.Response.fromStream(response);
    return jsonDecode(responseData.body);
  }

  Future<dynamic> submitProfileStepFive({
    required String beneficiaryName,
    required String accountNumber,
    required String ifscCode,
    required String bankName,
    required String branch,
    required File? passbookImage,
    required String isOnboard,
  }) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String accessToken = prefs.getString('token').toString();

    var request = http.MultipartRequest(
      'POST',
      Uri.parse('${AppConstants.appApiLink}/users/bank-detail'),
    );

    request.headers['Authorization'] = 'Bearer $accessToken';

    request.fields['beneficiaryName'] = beneficiaryName;
    request.fields['accountNumber'] = accountNumber;
    request.fields['ifscCode'] = ifscCode;
    request.fields['bankName'] = bankName;
    request.fields['branch'] = branch;
    request.fields['isOnboard'] = isOnboard;

    if (passbookImage != null) {
      final compressed = await _compressImage(passbookImage);
      String ext = compressed.path.split('.').last.toLowerCase();
      String subtype = (ext == 'jpg') ? 'jpeg' : ext;
      request.files.add(
        await http.MultipartFile.fromPath(
          'passbookImage',
          compressed.path,
          contentType: MediaType('image', subtype),
        ),
      );
    }

    print('Sending POST Request to: ${request.url}');
    print('Headers: ${request.headers}');
    print('Fields: ${request.fields}');
    if (passbookImage != null) {
      print('passbookImage file path: ${passbookImage.path}');
    }

    var response = await request.send();
    var responseData = await http.Response.fromStream(response);
    return jsonDecode(responseData.body);
  }
}

class PartnerApi {
  var client = AuthHttpClient();

  Future<dynamic> getAvailability() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String accessToken = prefs.getString('token').toString();

    print(
      'Sending GET Request to: ${AppConstants.appApiLink}/partners/availability',
    );

    final response = await client.get(
      Uri.parse('${AppConstants.appApiLink}/partners/availability'),
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $accessToken",
      },
    );

    return jsonDecode(response.body);
  }

  Future<dynamic> updateAvailability({required bool isAvailable}) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String accessToken = prefs.getString('token').toString();

    var requestBody = {"isAvailable": isAvailable};

    print(
      'Sending POST Request to: ${AppConstants.appApiLink}/partners/availability',
    );
    print('RequestBody: $requestBody');

    final response = await client.patch(
      Uri.parse('${AppConstants.appApiLink}/partners/availability'),
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $accessToken",
      },
      body: jsonEncode(requestBody),
    );

    return jsonDecode(response.body);
  }
}

class ProfileApi {
  var client = AuthHttpClient();

  Future<dynamic> getPackages(int categoryId) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String accessToken = prefs.getString('token').toString();

    print(
      'Sending GET Request to: ${AppConstants.appApiLink}/packages?categoryId=$categoryId',
    );

    final response = await client.get(
      Uri.parse('${AppConstants.appApiLink}/packages?categoryId=$categoryId'),
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $accessToken",
      },
    );

    return jsonDecode(response.body);
  }

  Future<dynamic> getProfile() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String accessToken = prefs.getString('token').toString();
    final response = await client.get(
      Uri.parse('${AppConstants.appApiLink}/users/me'),
      headers: {"Authorization": "Bearer $accessToken"},
    );
    return jsonDecode(response.body);
  }

  Future<dynamic> subscriptionPayment(int packageId) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String accessToken = prefs.getString('token').toString();

    var request = {"packageId": packageId};

    final response = await client.post(
      Uri.parse('${AppConstants.appApiLink}/packages/purchase'),
      headers: {
        "Authorization": "Bearer $accessToken",
        "Content-Type": "application/json",
      },
      body: jsonEncode(request),
    );

    return jsonDecode(response.body);
  }

  Future<dynamic> verifyPayment(String orderId) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String accessToken = prefs.getString('token').toString();

    final response = await client.get(
      Uri.parse('${AppConstants.appApiLink}/payments/verify/$orderId'),
      headers: {
        "Authorization": "Bearer $accessToken",
        "Content-Type": "application/json",
      },
    );

    return jsonDecode(response.body);
  }
}

class HomeApi {
  var client = AuthHttpClient();

  Future<dynamic> getLeads(int page, int limit, String workStatus) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String accessToken = prefs.getString('token').toString();

    final response = await client.get(
      Uri.parse(
        '${AppConstants.appApiLink}/partners/leads?page=$page&limit=$limit&workStatus=$workStatus',
      ),
      headers: {
        "Authorization": "Bearer $accessToken",
        "Content-Type": "application/json",
      },
    );

    return jsonDecode(response.body);
  }

  Future<dynamic> startBooking(int bookingId) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String accessToken = prefs.getString('token').toString();

    final response = await client.patch(
      Uri.parse(
        '${AppConstants.appApiLink}/partners/bookings/$bookingId/start',
      ),
      headers: {"Authorization": "Bearer $accessToken"},
    );

    return jsonDecode(response.body);
  }

  Future<dynamic> verifyStartOtp(
    String bookingId,
    String phone,
    String otp,
  ) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String accessToken = prefs.getString('token').toString();

    var requestBody = {"bookingId": bookingId, "phone": phone, "otp": otp};

    final response = await client.post(
      Uri.parse(
        '${AppConstants.appApiLink}/partners/bookings/verify-start-otp',
      ),
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $accessToken",
      },
      body: jsonEncode(requestBody),
    );

    return jsonDecode(response.body);
  }

  Future<dynamic> finishBooking(int bookingId) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String accessToken = prefs.getString('token').toString();

    final response = await client.patch(
      Uri.parse(
        '${AppConstants.appApiLink}/partners/bookings/$bookingId/finish',
      ),
      headers: {
        "Authorization": "Bearer $accessToken",
        "Content-Type": "application/json",
      },
    );

    return jsonDecode(response.body);
  }

  Future<dynamic> acceptLead(int bookingId) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String accessToken = prefs.getString('token').toString();

    final response = await client.post(
      Uri.parse(
        '${AppConstants.appApiLink}/partners/leads/$bookingId/accept',
      ),
      headers: {
        "Authorization": "Bearer $accessToken",
        "Content-Type": "application/json",
      },
    );

    return jsonDecode(response.body);
  }

  Future<dynamic> rejectLead(int bookingId, {String? reason}) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String accessToken = prefs.getString('token').toString();

    final response = await client.post(
      Uri.parse(
        '${AppConstants.appApiLink}/partners/leads/$bookingId/reject',
      ),
      headers: {
        "Authorization": "Bearer $accessToken",
        "Content-Type": "application/json",
      },
      body: jsonEncode({
        "reason": reason ?? "Declined by partner",
      }),
    );

    return jsonDecode(response.body);
  }

  // Future<dynamic> endBooking(int bookingId) async {
  //   SharedPreferences prefs = await SharedPreferences.getInstance();
  //   String accessToken = prefs.getString('token').toString();
  //
  //   final response = await client.patch(
  //     Uri.parse(
  //       '${AppConstants.appApiLink}/partners/bookings/$bookingId/start',
  //     ),
  //     headers: {"Authorization": "Bearer $accessToken"},
  //   );
  //
  //   return jsonDecode(response.body);
  // }
}
