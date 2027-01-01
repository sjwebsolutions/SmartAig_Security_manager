class BannerModel {
  final int id;
  final String name;
  final String category;
  final String type;
  final String imageUrl;
  final String wishing;
  final int displayDays;
  final String publishedAt;

  BannerModel({
    required this.id,
    required this.name,
    required this.category,
    required this.type,
    required this.imageUrl,
    required this.wishing,
    required this.displayDays,
    required this.publishedAt,
  });

  factory BannerModel.fromJson(Map<String, dynamic> json) {
    int parseInt(dynamic val) {
      if (val is int) return val;
      if (val is double) return val.toInt();
      return int.tryParse(val?.toString() ?? '0') ?? 0;
    }

    return BannerModel(
      id: parseInt(json['id']),
      name: json['name']?.toString() ?? '',
      category: json['category']?.toString() ?? '',
      type: json['type']?.toString() ?? '',
      imageUrl: json['image_url']?.toString() ?? json['imageUrl']?.toString() ?? json['image']?.toString() ?? '',
      wishing: json['wishing']?.toString() ?? '',
      displayDays: parseInt(json['display_days'] ?? json['displayDays']),
      publishedAt: json['published_at']?.toString() ?? json['publishedAt']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'category': category,
      'type': type,
      'image_url': imageUrl,
      'wishing': wishing,
      'display_days': displayDays,
      'published_at': publishedAt,
    };
  }
}

class BannerResponseModel {
  final bool success;
  final String message;
  final List<BannerModel> banners;

  BannerResponseModel({
    required this.success,
    this.message = '',
    required this.banners,
  });

  factory BannerResponseModel.fromJson(Map<String, dynamic> json) {
    List<BannerModel> bannerList = [];

    dynamic dataObj = json['data'];

    if (dataObj is Map<String, dynamic> && dataObj['banners'] is List) {
      bannerList = (dataObj['banners'] as List)
          .map((item) => BannerModel.fromJson(item as Map<String, dynamic>))
          .toList();
    } else if (dataObj is List) {
      bannerList = dataObj
          .map((item) => BannerModel.fromJson(item as Map<String, dynamic>))
          .toList();
    } else if (json['banners'] is List) {
      bannerList = (json['banners'] as List)
          .map((item) => BannerModel.fromJson(item as Map<String, dynamic>))
          .toList();
    }

    return BannerResponseModel(
      success: json['success'] == true || json['success']?.toString().toLowerCase() == 'true',
      message: json['message']?.toString() ?? '',
      banners: bannerList,
    );
  }
}
