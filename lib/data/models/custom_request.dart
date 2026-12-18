import 'app_user.dart';

enum StitchingStage {
  newRequest('New Request'),
  accepted('Accepted'),
  inProgress('In Progress'),
  completed('Completed'),
  cancelled('Cancelled');

  const StitchingStage(this.label);
  final String label;

  static StitchingStage fromLabel(String? raw) {
    return StitchingStage.values.firstWhere(
      (s) => s.label.toLowerCase() == raw?.toLowerCase().trim(),
      orElse: () => StitchingStage.newRequest,
    );
  }
}

class CustomRequest {
  const CustomRequest({
    required this.id,
    required this.requestCode,
    required this.customerId,
    required this.customerName,
    required this.customerPhone,
    required this.outfitType,
    required this.fabric,
    required this.neckline,
    required this.sleeveStyle,
    required this.embroidery,
    required this.colorName,
    required this.colorHex,
    required this.measurements,
    this.referenceImageUrl = '',
    this.instructions = '',
    this.stage = StitchingStage.newRequest,
    this.assignedTailorId,
    this.assignedTailorName,
    this.tailorNotes = '',
    required this.dueDate,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String requestCode;
  final String customerId;
  final String customerName;
  final String customerPhone;
  final String outfitType;
  final String fabric;
  final String neckline;
  final String sleeveStyle;
  final String embroidery;
  final String colorName;
  final int colorHex;
  final BodyMeasurements measurements;
  final String referenceImageUrl;
  final String instructions;
  final StitchingStage stage;
  final String? assignedTailorId;
  final String? assignedTailorName;
  final String tailorNotes;
  final DateTime dueDate;
  final DateTime createdAt;
  final DateTime updatedAt;

  CustomRequest copyWith({
    StitchingStage? stage,
    String? assignedTailorId,
    String? assignedTailorName,
    String? tailorNotes,
    DateTime? dueDate,
    DateTime? updatedAt,
  }) {
    return CustomRequest(
      id: id,
      requestCode: requestCode,
      customerId: customerId,
      customerName: customerName,
      customerPhone: customerPhone,
      outfitType: outfitType,
      fabric: fabric,
      neckline: neckline,
      sleeveStyle: sleeveStyle,
      embroidery: embroidery,
      colorName: colorName,
      colorHex: colorHex,
      measurements: measurements,
      referenceImageUrl: referenceImageUrl,
      instructions: instructions,
      stage: stage ?? this.stage,
      assignedTailorId: assignedTailorId ?? this.assignedTailorId,
      assignedTailorName: assignedTailorName ?? this.assignedTailorName,
      tailorNotes: tailorNotes ?? this.tailorNotes,
      dueDate: dueDate ?? this.dueDate,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

class TailorAssignment {
  const TailorAssignment({
    required this.id,
    required this.targetType,
    required this.targetId,
    required this.targetCode,
    required this.tailorId,
    required this.tailorName,
    required this.customerName,
    required this.summary,
    required this.stage,
    this.notes = '',
    required this.dueDate,
    required this.updatedAt,
  });

  final String id;
  final String targetType; // 'order' or 'customRequest'
  final String targetId;
  final String targetCode;
  final String tailorId;
  final String tailorName;
  final String customerName;
  final String summary;
  final String stage;
  final String notes;
  final DateTime dueDate;
  final DateTime updatedAt;
}

class NotificationItem {
  const NotificationItem({
    required this.id,
    required this.recipientUid,
    required this.title,
    required this.body,
    required this.type,
    this.targetId,
    this.isRead = false,
    required this.createdAt,
  });

  final String id;
  final String recipientUid;
  final String title;
  final String body;
  final String type;
  final String? targetId;
  final bool isRead;
  final DateTime createdAt;

  NotificationItem copyWith({bool? isRead}) {
    return NotificationItem(
      id: id,
      recipientUid: recipientUid,
      title: title,
      body: body,
      type: type,
      targetId: targetId,
      isRead: isRead ?? this.isRead,
      createdAt: createdAt,
    );
  }
}
