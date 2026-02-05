import 'package:google_maps_flutter/google_maps_flutter.dart' as gmaps;

class ReportModel {
  final String id;
  final gmaps.LatLng? latLng;
  final String Address;
  final String Area;
  final String user;
  final String event;
  final String remark;

  ReportModel({
    required this.id,
    required this.latLng,
    required this.Address,
    required this.Area,
    required this.user,
    required this.event,
    required this.remark,
  });

  factory ReportModel.fromJson(Map<String, dynamic> json) {
    return ReportModel(
      id: json['id'],
      latLng: json['latLng'],
      Address: json['address'],
      Area: json['area'],
      user: json['user'],
      event: json['event'],
      remark: json['remark'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'latLng': latLng,
      'address': Address,
      'area': Area,
      'description': user,
      'event': event,
      'status': remark,
    };
  }
}
