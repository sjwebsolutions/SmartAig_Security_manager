class NotificationModel {
  final int id;
  final String module;
  final String title;
  final String body;
  final bool isRead;
  final String? readAt;
  final String createdAt;
  final String timeAgo;

  NotificationModel({
    required this.id,
    required this.module,
    required this.title,
    required this.body,
    required this.isRead,
    this.readAt,
    required this.createdAt,
    required this.timeAgo,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: json['id'] is int ? json['id'] : int.tryParse('${json['id']}') ?? 0,
      module: json['module']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      body: json['body']?.toString() ?? '',
      isRead: json['is_read'] == true || json['is_read'] == 1,
      readAt: json['read_at']?.toString(),
      createdAt: json['created_at']?.toString() ?? '',
      timeAgo: json['time_ago']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'module': module,
      'title': title,
      'body': body,
      'is_read': isRead,
      'read_at': readAt,
      'created_at': createdAt,
      'time_ago': timeAgo,
    };
  }
}

class NotificationPagination {
  final int currentPage;
  final int lastPage;
  final int perPage;
  final int total;
  final bool hasMore;

  NotificationPagination({
    required this.currentPage,
    required this.lastPage,
    required this.perPage,
    required this.total,
    required this.hasMore,
  });

  factory NotificationPagination.fromJson(Map<String, dynamic> json) {
    return NotificationPagination(
      currentPage: json['current_page'] is int ? json['current_page'] : int.tryParse('${json['current_page']}') ?? 1,
      lastPage: json['last_page'] is int ? json['last_page'] : int.tryParse('${json['last_page']}') ?? 1,
      perPage: json['per_page'] is int ? json['per_page'] : int.tryParse('${json['per_page']}') ?? 30,
      total: json['total'] is int ? json['total'] : int.tryParse('${json['total']}') ?? 0,
      hasMore: json['has_more'] == true,
    );
  }
}

class NotificationData {
  final List<NotificationModel> notifications;
  final int retentionDays;
  final NotificationPagination? pagination;

  NotificationData({
    required this.notifications,
    required this.retentionDays,
    this.pagination,
  });

  factory NotificationData.fromJson(Map<String, dynamic> json) {
    var rawList = json['notifications'] as List? ?? [];
    List<NotificationModel> list = rawList
        .map((e) => NotificationModel.fromJson(e as Map<String, dynamic>))
        .toList();

    return NotificationData(
      notifications: list,
      retentionDays: json['retention_days'] is int
          ? json['retention_days']
          : int.tryParse('${json['retention_days']}') ?? 7,
      pagination: json['pagination'] != null
          ? NotificationPagination.fromJson(json['pagination'] as Map<String, dynamic>)
          : null,
    );
  }
}

class NotificationResponseModel {
  final bool success;
  final String message;
  final NotificationData? data;

  NotificationResponseModel({
    required this.success,
    required this.message,
    this.data,
  });

  factory NotificationResponseModel.fromJson(Map<String, dynamic> json) {
    return NotificationResponseModel(
      success: json['success'] == true,
      message: json['message']?.toString() ?? '',
      data: json['data'] != null
          ? NotificationData.fromJson(json['data'] as Map<String, dynamic>)
          : null,
    );
  }
}
