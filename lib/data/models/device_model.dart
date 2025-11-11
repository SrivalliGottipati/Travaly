class DeviceRegisterRequest {
  final String deviceModel;
  final String deviceFingerprint;
  final String deviceBrand;
  final String deviceId;
  final String deviceName;
  final String deviceManufacturer;
  final String deviceProduct;
  final String deviceSerialNumber;

  DeviceRegisterRequest({
    required this.deviceModel,
    required this.deviceFingerprint,
    required this.deviceBrand,
    required this.deviceId,
    required this.deviceName,
    required this.deviceManufacturer,
    required this.deviceProduct,
    required this.deviceSerialNumber,
  });

  Map<String, dynamic> toJson() => {
    "action": "deviceRegister",
    "deviceRegister": {
      "deviceModel": deviceModel,
      "deviceFingerprint": deviceFingerprint,
      "deviceBrand": deviceBrand,
      "deviceId": deviceId,
      "deviceName": deviceName,
      "deviceManufacturer": deviceManufacturer,
      "deviceProduct": deviceProduct,
      "deviceSerialNumber": deviceSerialNumber,
    },
  };
}

class DeviceRegisterResponse {
  final bool status;
  final String message;
  final String visitorToken;

  DeviceRegisterResponse({
    required this.status,
    required this.message,
    required this.visitorToken,
  });

  factory DeviceRegisterResponse.fromJson(Map<String, dynamic> json) {
    return DeviceRegisterResponse(
      status: json['status'] ?? false,
      message: json['message'] ?? '',
      visitorToken: json['data']?['visitorToken'] ?? '',
    );
  }
}
