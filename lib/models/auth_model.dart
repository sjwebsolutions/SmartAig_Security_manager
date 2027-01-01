class OtpRequestModel {
  final String whatsappNumber;
  final String deviceUuid;
  final String deviceName;
  final String deviceOs;

  OtpRequestModel({
    required this.whatsappNumber,
    required this.deviceUuid,
    required this.deviceName,
    required this.deviceOs,
  });

  Map<String, dynamic> toJson() {
    return {
      'whatsapp_number': whatsappNumber,
      'phone_number': whatsappNumber,
      'mobile_number': whatsappNumber,
      'mobile': whatsappNumber,
      'phone': whatsappNumber,
      'device_uuid': deviceUuid,
      'device_name': deviceName,
      'device_os': deviceOs,
    };
  }
}

class OtpResponseModel {
  final bool success;
  final String message;

  OtpResponseModel({
    required this.success,
    required this.message,
  });

  factory OtpResponseModel.fromJson(Map<String, dynamic> json) {
    bool isSuccess = json['success'] == true ||
        json['status'] == true ||
        json['success']?.toString().toLowerCase() == 'true' ||
        json['status']?.toString().toLowerCase() == 'true';
    return OtpResponseModel(
      success: isSuccess,
      message: json['message']?.toString() ?? '',
    );
  }
}

class OtpVerifyRequestModel {
  final String whatsappNumber;
  final String otpCode;
  final String deviceUuid;
  final String deviceName;
  final String deviceOs;
  final String? fcmToken;

  OtpVerifyRequestModel({
    required this.whatsappNumber,
    required this.otpCode,
    required this.deviceUuid,
    required this.deviceName,
    required this.deviceOs,
    this.fcmToken,
  });

  Map<String, dynamic> toJson() {
    return {
      'whatsapp_number': whatsappNumber,
      'phone_number': whatsappNumber,
      'mobile_number': whatsappNumber,
      'mobile': whatsappNumber,
      'phone': whatsappNumber,
      'otp_code': otpCode,
      'otp': otpCode,
      'code': otpCode,
      'device_uuid': deviceUuid,
      'device_name': deviceName,
      'device_os': deviceOs,
      if (fcmToken != null && fcmToken!.isNotEmpty) 'fcm_token': fcmToken,
      if (fcmToken != null && fcmToken!.isNotEmpty) 'device_token': fcmToken,
      if (fcmToken != null && fcmToken!.isNotEmpty) 'push_token': fcmToken,
    };
  }
}

class GatekeeperInfo {
  final int id;
  final String name;
  final String staffType;
  final String? designation;
  final String whatsappNumber;
  final String phone;
  final String? email;
  final int schoolId;
  final String teacherUniqueId;
  final String gender;
  final String status;
  final String image;
  final String thumbnail;
  final String? address;

  GatekeeperInfo({
    required this.id,
    required this.name,
    required this.staffType,
    this.designation,
    required this.whatsappNumber,
    required this.phone,
    this.email,
    required this.schoolId,
    required this.teacherUniqueId,
    required this.gender,
    required this.status,
    required this.image,
    required this.thumbnail,
    this.address,
  });

  factory GatekeeperInfo.fromJson(Map<String, dynamic> json) {
    int parseInt(dynamic val) {
      if (val is int) return val;
      if (val is double) return val.toInt();
      return int.tryParse(val?.toString() ?? '0') ?? 0;
    }

    String img = json['image']?.toString() ?? json['avatar']?.toString() ?? json['thumbnail']?.toString() ?? '';
    String thumb = json['thumbnail']?.toString() ?? json['image']?.toString() ?? json['avatar']?.toString() ?? '';

    return GatekeeperInfo(
      id: parseInt(json['id']),
      name: json['name']?.toString() ?? json['full_name']?.toString() ?? '',
      staffType: json['staff_type']?.toString() ?? json['role']?.toString() ?? json['type']?.toString() ?? 'Security Manager',
      designation: json['designation']?.toString(),
      whatsappNumber: json['whatsapp_number']?.toString() ?? json['whatsapp']?.toString() ?? '',
      phone: json['phone']?.toString() ?? json['mobile']?.toString() ?? json['mobile_no']?.toString() ?? '',
      email: json['email']?.toString(),
      schoolId: parseInt(json['school_id']),
      teacherUniqueId: json['teacher_unique_id']?.toString() ?? json['unique_id']?.toString() ?? json['employee_id']?.toString() ?? '',
      gender: json['gender']?.toString() ?? '',
      status: json['status']?.toString() ?? 'active',
      image: img,
      thumbnail: thumb,
      address: json['address']?.toString(),
    );
  }
}

class AuthData {
  final String token;
  final String activeSession;
  final GatekeeperInfo? gatekeeper;

  AuthData({
    required this.token,
    required this.activeSession,
    this.gatekeeper,
  });

  factory AuthData.fromJson(Map<String, dynamic> json, [Map<String, dynamic>? rootJson]) {
    Map<String, dynamic>? gkMap;
    if (json['gatekeeper'] is Map) {
      gkMap = Map<String, dynamic>.from(json['gatekeeper'] as Map);
    } else if (json['user'] is Map) {
      gkMap = Map<String, dynamic>.from(json['user'] as Map);
    } else if (json['gate_keeper'] is Map) {
      gkMap = Map<String, dynamic>.from(json['gate_keeper'] as Map);
    } else if (rootJson != null && rootJson['gatekeeper'] is Map) {
      gkMap = Map<String, dynamic>.from(rootJson['gatekeeper'] as Map);
    } else if (rootJson != null && rootJson['user'] is Map) {
      gkMap = Map<String, dynamic>.from(rootJson['user'] as Map);
    }

    String tok = json['token']?.toString() ??
        json['access_token']?.toString() ??
        json['bearer_token']?.toString() ??
        rootJson?['token']?.toString() ??
        rootJson?['access_token']?.toString() ??
        rootJson?['bearer_token']?.toString() ??
        '';

    if (tok.trim().isEmpty && rootJson != null && rootJson['data'] is Map) {
      final d = Map<String, dynamic>.from(rootJson['data'] as Map);
      tok = d['token']?.toString() ??
          d['access_token']?.toString() ??
          d['bearer_token']?.toString() ??
          '';
    }

    String session = json['active_session']?.toString() ??
        json['session']?.toString() ??
        json['academic_session']?.toString() ??
        json['active_academic_session']?.toString() ??
        rootJson?['active_session']?.toString() ??
        '';

    return AuthData(
      token: tok.trim(),
      activeSession: session,
      gatekeeper: gkMap != null ? GatekeeperInfo.fromJson(gkMap) : null,
    );
  }
}

class OtpVerifyResponseModel {
  final bool success;
  final String message;
  final AuthData? data;

  OtpVerifyResponseModel({
    required this.success,
    required this.message,
    this.data,
  });

  static String extractTokenFromJson(Map<String, dynamic> json) {
    if (json['token'] != null && json['token'].toString().trim().isNotEmpty) {
      return json['token'].toString().trim();
    }
    if (json['access_token'] != null && json['access_token'].toString().trim().isNotEmpty) {
      return json['access_token'].toString().trim();
    }
    if (json['bearer_token'] != null && json['bearer_token'].toString().trim().isNotEmpty) {
      return json['bearer_token'].toString().trim();
    }

    if (json['data'] != null) {
      final data = json['data'];
      if (data is String && data.trim().isNotEmpty) {
        return data.trim();
      }
      if (data is Map) {
        final d = Map<String, dynamic>.from(data);
        if (d['token'] != null && d['token'].toString().trim().isNotEmpty) {
          return d['token'].toString().trim();
        }
        if (d['access_token'] != null && d['access_token'].toString().trim().isNotEmpty) {
          return d['access_token'].toString().trim();
        }
        if (d['bearer_token'] != null && d['bearer_token'].toString().trim().isNotEmpty) {
          return d['bearer_token'].toString().trim();
        }
      }
    }
    return '';
  }

  factory OtpVerifyResponseModel.fromJson(Map<String, dynamic> json) {
    bool isSuccess = json['success'] == true ||
        json['status'] == true ||
        json['success']?.toString().toLowerCase() == 'true' ||
        json['status']?.toString().toLowerCase() == 'true';

    AuthData? authData;
    if (json['data'] is Map) {
      final dataMap = Map<String, dynamic>.from(json['data'] as Map);
      authData = AuthData.fromJson(dataMap, json);
    } else {
      authData = AuthData.fromJson(json);
    }

    return OtpVerifyResponseModel(
      success: isSuccess,
      message: json['message']?.toString() ?? '',
      data: authData,
    );
  }
}
