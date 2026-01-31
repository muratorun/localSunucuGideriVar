class ReportModel {
  ReportModel({
    required this.id,
    required this.reporterId,
    required this.productId,
    required this.reason,
    required this.createdAt,
  });

  final int id;
  final int reporterId;
  final int productId;
  final String reason;
  final DateTime createdAt;

  factory ReportModel.fromJson(
    Map<
      String,
      dynamic
    >
    json,
  ) {
    return ReportModel(
      id:
          json['id']
              as int,
      reporterId:
          json['reporter_id']
              as int,
      productId:
          json['product_id']
              as int,
      reason:
          json['reason']
              as String,
      createdAt: DateTime.parse(
        json['created_at']
            as String,
      ),
    );
  }
}
