class AnnouncementModel {
  final int id;
  final String title;
  final String description;
  final String imageUrl;
  final String type;
  final String fromDate;
  final String? fromTime;
  final String toDate;
  final String? toTime;
  final String createdBy;

  AnnouncementModel({
    required this.id,
    required this.title,
    required this.description,
    required this.imageUrl,
    required this.type,
    required this.fromDate,
    this.fromTime,
    required this.toDate,
    this.toTime,
    required this.createdBy,
  });

  factory AnnouncementModel.fromJson(Map<String, dynamic> json) {
    int parseInt(dynamic val) {
      if (val is int) return val;
      if (val is double) return val.toInt();
      return int.tryParse(val?.toString() ?? '0') ?? 0;
    }

    return AnnouncementModel(
      id: parseInt(json['id']),
      title: json['title']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      imageUrl: json['image_url']?.toString() ?? json['imageUrl']?.toString() ?? json['image']?.toString() ?? '',
      type: json['type']?.toString() ?? 'Notice',
      fromDate: json['from_date']?.toString() ?? json['fromDate']?.toString() ?? '',
      fromTime: json['from_time']?.toString() ?? json['fromTime']?.toString(),
      toDate: json['to_date']?.toString() ?? json['toDate']?.toString() ?? '',
      toTime: json['to_time']?.toString() ?? json['toTime']?.toString(),
      createdBy: json['created_by']?.toString() ?? json['createdBy']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'image_url': imageUrl,
      'type': type,
      'from_date': fromDate,
      'from_time': fromTime,
      'to_date': toDate,
      'to_time': toTime,
      'created_by': createdBy,
    };
  }
}

class AnnouncementResponseModel {
  final bool success;
  final String message;
  final List<AnnouncementModel> announcements;

  AnnouncementResponseModel({
    required this.success,
    this.message = '',
    required this.announcements,
  });

  factory AnnouncementResponseModel.fromJson(Map<String, dynamic> json) {
    List<AnnouncementModel> announcementList = [];

    dynamic dataObj = json['data'];

    if (dataObj is List) {
      announcementList = dataObj
          .map((item) => AnnouncementModel.fromJson(item as Map<String, dynamic>))
          .toList();
    } else if (dataObj is Map<String, dynamic> && dataObj['announcements'] is List) {
      announcementList = (dataObj['announcements'] as List)
          .map((item) => AnnouncementModel.fromJson(item as Map<String, dynamic>))
          .toList();
    } else if (json['announcements'] is List) {
      announcementList = (json['announcements'] as List)
          .map((item) => AnnouncementModel.fromJson(item as Map<String, dynamic>))
          .toList();
    }

    return AnnouncementResponseModel(
      success: json['success'] == true || json['success']?.toString().toLowerCase() == 'true',
      message: json['message']?.toString() ?? '',
      announcements: announcementList,
    );
  }
}
