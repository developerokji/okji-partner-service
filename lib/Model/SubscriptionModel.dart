class SubscriptionOption {
  final String duration;
  final String? discountLabel;
  final String description;
  final String price;

  SubscriptionOption({
    required this.duration,
    this.discountLabel,
    required this.description,
    required this.price,
  });

  factory SubscriptionOption.fromJson(Map<String, dynamic> json) {
    return SubscriptionOption(
      // We check multiple common keys to prevent null errors with generic APIs
      duration:
          json['duration'] ?? json['packageDuration'] ?? json['name'] ?? "N/A",
      discountLabel: json['discountLabel'] ?? json['discount'],
      description:
          json['description'] ??
          json['packageDescription'] ??
          "These leads will remain active for the next one month, starting from today.",
      price: json['price'] != null
          ? json['price'].toString()
          : json['packagePrice'] != null
          ? json['packagePrice'].toString()
          : "N/A",
    );
  }
}
