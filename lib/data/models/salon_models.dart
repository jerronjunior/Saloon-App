import 'package:flutter/material.dart';

const List<String> kSalonCategories = [
  'All',
  'Haircut',
  'Hair Styling',
  'Hair Colouring',
  'Hair Treatment',
  'Facial',
  'Makeup',
  'Beard Grooming',
  'Other Services',
];

class CustomerProfile {
  final String id;
  final String fullName;
  final String email;
  final String phone;
  final String avatarUrl;
  final String membershipTier;

  const CustomerProfile({
    required this.id,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.avatarUrl,
    this.membershipTier = 'Champagne Gold Member',
  });

  CustomerProfile copyWith({
    String? fullName,
    String? email,
    String? phone,
    String? avatarUrl,
    String? membershipTier,
  }) {
    return CustomerProfile(
      id: id,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      membershipTier: membershipTier ?? this.membershipTier,
    );
  }
}

class ReviewItem {
  final String id;
  final String customerName;
  final double rating;
  final String comment;
  final String dateLabel;
  final String serviceName;

  const ReviewItem({
    required this.id,
    required this.customerName,
    required this.rating,
    required this.comment,
    required this.dateLabel,
    required this.serviceName,
  });
}

class SalonService {
  final String id;
  final String name;
  final String category;
  final String description;
  final double price;
  final int durationMinutes;
  final String imageUrl;
  final List<String> beauticianIds;
  final bool isFeatured;
  final bool isPopular;
  final double rating;
  final int reviewCount;

  const SalonService({
    required this.id,
    required this.name,
    required this.category,
    required this.description,
    required this.price,
    required this.durationMinutes,
    required this.imageUrl,
    required this.beauticianIds,
    this.isFeatured = false,
    this.isPopular = false,
    this.rating = 4.9,
    this.reviewCount = 42,
  });
}

class BeauticianProfile {
  final String id;
  final String name;
  final String roleTitle;
  final String specialization;
  final List<String> tags;
  final String bio;
  final int experienceYears;
  final double rating;
  final int reviewCount;
  final String photoUrl;
  final String availabilityStatus; // Available | Busy | Off Today
  final List<String> serviceIds;
  final Map<String, String> workingHours;
  final bool isDemoData;

  const BeauticianProfile({
    required this.id,
    required this.name,
    required this.roleTitle,
    required this.specialization,
    required this.tags,
    required this.bio,
    required this.experienceYears,
    required this.rating,
    required this.reviewCount,
    required this.photoUrl,
    required this.availabilityStatus,
    required this.serviceIds,
    required this.workingHours,
    this.isDemoData = true,
  });
}

class TimeSlotItem {
  final String time; // e.g. 10:00 AM
  final int startMinutes; // minutes from midnight for overlap calculation
  final bool isAvailable;
  final String? reason;

  const TimeSlotItem({
    required this.time,
    required this.startMinutes,
    required this.isAvailable,
    this.reason,
  });
}

enum AiVerificationStatus { approved, rejected, reviewRequired }

enum AiVerificationDemoScenario {
  autoApproved,
  simulateRejected,
  simulateReviewRequired,
}

class AiVerificationResult {
  final AiVerificationStatus status;
  final double confidence;
  final String headline;
  final String message;
  final bool isMockDemo;

  const AiVerificationResult({
    required this.status,
    required this.confidence,
    required this.headline,
    required this.message,
    this.isMockDemo = true,
  });
}

enum AppointmentStatus { upcoming, completed, cancelled }

class AppointmentRecord {
  final String id;
  final String bookingCode;
  final String serviceId;
  final String serviceName;
  final String serviceImageUrl;
  final String beauticianId;
  final String beauticianName;
  final String beauticianPhotoUrl;
  final DateTime date;
  final String timeLabel;
  final int startMinutes;
  final int durationMinutes;
  final double price;
  final String paymentMethod;
  final String paymentStatus;
  final AppointmentStatus status;
  final String? localImagePath;
  final AiVerificationStatus verificationStatus;
  final String notes;

  const AppointmentRecord({
    required this.id,
    required this.bookingCode,
    required this.serviceId,
    required this.serviceName,
    required this.serviceImageUrl,
    required this.beauticianId,
    required this.beauticianName,
    required this.beauticianPhotoUrl,
    required this.date,
    required this.timeLabel,
    required this.startMinutes,
    required this.durationMinutes,
    required this.price,
    required this.paymentMethod,
    required this.paymentStatus,
    required this.status,
    this.localImagePath,
    this.verificationStatus = AiVerificationStatus.approved,
    this.notes = '',
  });

  AppointmentRecord copyWith({
    DateTime? date,
    String? timeLabel,
    int? startMinutes,
    AppointmentStatus? status,
    String? paymentStatus,
    String? notes,
  }) {
    return AppointmentRecord(
      id: id,
      bookingCode: bookingCode,
      serviceId: serviceId,
      serviceName: serviceName,
      serviceImageUrl: serviceImageUrl,
      beauticianId: beauticianId,
      beauticianName: beauticianName,
      beauticianPhotoUrl: beauticianPhotoUrl,
      date: date ?? this.date,
      timeLabel: timeLabel ?? this.timeLabel,
      startMinutes: startMinutes ?? this.startMinutes,
      durationMinutes: durationMinutes,
      price: price,
      paymentMethod: paymentMethod,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      status: status ?? this.status,
      localImagePath: localImagePath,
      verificationStatus: verificationStatus,
      notes: notes ?? this.notes,
    );
  }
}

class PromotionBanner {
  final String id;
  final String badge;
  final String title;
  final String subtitle;
  final String code;
  final String imageUrl;
  final String relatedServiceId;

  const PromotionBanner({
    required this.id,
    required this.badge,
    required this.title,
    required this.subtitle,
    required this.code,
    required this.imageUrl,
    required this.relatedServiceId,
  });
}

class AiSavedLook {
  final String id;
  final String toolType; // Hairstyle | Hair Colour | Makeup
  final String title;
  final String styleLabel;
  final String beforeImageUrl;
  final String afterImageUrl;
  final String? localSelfiePath;
  final Color? tintOverlay;
  final String suggestedServiceId;
  final bool isFavourite;
  final DateTime createdAt;

  const AiSavedLook({
    required this.id,
    required this.toolType,
    required this.title,
    required this.styleLabel,
    required this.beforeImageUrl,
    required this.afterImageUrl,
    this.localSelfiePath,
    this.tintOverlay,
    required this.suggestedServiceId,
    this.isFavourite = true,
    required this.createdAt,
  });

  AiSavedLook copyWith({bool? isFavourite}) => AiSavedLook(
        id: id,
        toolType: toolType,
        title: title,
        styleLabel: styleLabel,
        beforeImageUrl: beforeImageUrl,
        afterImageUrl: afterImageUrl,
        localSelfiePath: localSelfiePath,
        tintOverlay: tintOverlay,
        suggestedServiceId: suggestedServiceId,
        isFavourite: isFavourite ?? this.isFavourite,
        createdAt: createdAt,
      );
}

class HairAnalysisReport {
  final String hairLength;
  final String hairTexture;
  final String hairColour;
  final String moistureLevel;
  final String styleSummary;
  final List<String> recommendations;
  final String suggestedServiceId;
  final String demoDisclaimer;

  const HairAnalysisReport({
    required this.hairLength,
    required this.hairTexture,
    required this.hairColour,
    required this.moistureLevel,
    required this.styleSummary,
    required this.recommendations,
    required this.suggestedServiceId,
    required this.demoDisclaimer,
  });
}

class ChatMessage {
  final String id;
  final bool isUser;
  final String text;
  final DateTime timestamp;
  final List<String> quickReplies;
  final String? suggestedServiceId;

  const ChatMessage({
    required this.id,
    required this.isUser,
    required this.text,
    required this.timestamp,
    this.quickReplies = const [],
    this.suggestedServiceId,
  });
}

class GalleryPhoto {
  final String id;
  final String title;
  final String category; // Hairstyles | Hair Colours | Makeup | Transformations | Bridal Looks
  final String imageUrl;
  final double aspectRatio;
  final String stylistName;
  final String relatedServiceId;

  const GalleryPhoto({
    required this.id,
    required this.title,
    required this.category,
    required this.imageUrl,
    required this.aspectRatio,
    required this.stylistName,
    required this.relatedServiceId,
  });
}

enum NotificationType {
  bookingConfirmed,
  bookingReminder,
  bookingCancelled,
  appointmentRescheduled,
  promotionalOffer,
  loyaltyEarned,
}

class SalonNotification {
  final String id;
  final String title;
  final String body;
  final NotificationType type;
  final DateTime timestamp;
  final bool isRead;

  const SalonNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.type,
    required this.timestamp,
    this.isRead = false,
  });

  SalonNotification copyWith({bool? isRead}) => SalonNotification(
        id: id,
        title: title,
        body: body,
        type: type,
        timestamp: timestamp,
        isRead: isRead ?? this.isRead,
      );
}

class LoyaltyReward {
  final String id;
  final String title;
  final String description;
  final int pointsCost;
  final String badge;

  const LoyaltyReward({
    required this.id,
    required this.title,
    required this.description,
    required this.pointsCost,
    required this.badge,
  });
}

class LoyaltyPointEvent {
  final String id;
  final String title;
  final int deltaPoints;
  final DateTime date;

  const LoyaltyPointEvent({
    required this.id,
    required this.title,
    required this.deltaPoints,
    required this.date,
  });
}
