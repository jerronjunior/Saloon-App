import 'package:flutter/material.dart';
import '../models/salon_models.dart';

/// Realistic, clearly labelled local demo data for Lumière Atelier.
/// Zero hardcoded domain items inside UI widgets — all screens consume repositories.
class SalonMockData {
  static const CustomerProfile defaultCustomer = CustomerProfile(
    id: 'cust-01',
    fullName: 'Sithumi Perera',
    email: 'sithumi@lumiereguest.lk',
    phone: '+94 77 482 1920',
    avatarUrl:
        'https://images.unsplash.com/photo-1534528741775-53994a69daeb?auto=format&fit=crop&w=300&q=80',
    membershipTier: 'Obsidian Violet Member',
  );

  /// Exactly THREE initial beauticians working at this single salon (Demo Profiles).
  static const List<BeauticianProfile> beauticians = [
    BeauticianProfile(
      id: 'b-amaya',
      name: 'Amaya Perera',
      roleTitle: 'Creative Director · Demo Profile',
      specialization: 'Couture Haircuts & Balayage',
      tags: ['Precision Cuts', 'Dimensional Balayage', 'Keratin Rituals'],
      bio:
          'Trained in London and Colombo with 9 years of experience crafting architectural layered haircuts, bespoke honey-champagne balayage, and restorative silk hair therapies.',
      experienceYears: 9,
      rating: 4.9,
      reviewCount: 148,
      photoUrl:
          'https://images.unsplash.com/photo-1580489944761-15a19d654956?auto=format&fit=crop&w=600&q=80',
      availabilityStatus: 'Available',
      serviceIds: [
        'svc-01',
        'svc-02',
        'svc-04',
        'svc-06',
        'svc-07',
        'svc-08',
        'svc-09',
        'svc-16',
      ],
      workingHours: {
        'Tue – Fri': '9:00 AM – 7:00 PM',
        'Sat – Sun': '9:00 AM – 6:30 PM',
        'Monday': 'Day Off',
      },
    ),
    BeauticianProfile(
      id: 'b-dilini',
      name: 'Dilini Fernando',
      roleTitle: 'Lead Makeup & Skin Artist · Demo Profile',
      specialization: 'Bridal Glam & Luxury Facials',
      tags: ['Bridal Makeup', 'Hydra-Glow Facials', 'Editorial Styling'],
      bio:
          'Specializes in luminous skin-first bridal artistry, soft-glam evening makeup, and botanical 24K Hydra-Glow facials tailored to South Asian undertones.',
      experienceYears: 7,
      rating: 4.9,
      reviewCount: 124,
      photoUrl:
          'https://images.unsplash.com/photo-1544005313-94ddf0286df2?auto=format&fit=crop&w=600&q=80',
      availabilityStatus: 'Available',
      serviceIds: [
        'svc-04',
        'svc-05',
        'svc-10',
        'svc-11',
        'svc-12',
        'svc-13',
        'svc-15',
        'svc-16',
      ],
      workingHours: {
        'Wed – Sun': '9:30 AM – 7:00 PM',
        'Monday': '9:30 AM – 5:00 PM',
        'Tuesday': 'Day Off',
      },
    ),
    BeauticianProfile(
      id: 'b-kasun',
      name: 'Kasun Jayawardena',
      roleTitle: 'Master Barber & Texture Stylist · Demo Profile',
      specialization: 'Skin Fades, Beard & Texture',
      tags: ['Executive Fades', 'Hot-Towel Beard', 'Scalp Therapy'],
      bio:
          '8 years perfecting modern tapered fades, classic scissor cuts, hot-towel beard sculpting, and invigorating botanical scalp treatments.',
      experienceYears: 8,
      rating: 4.8,
      reviewCount: 112,
      photoUrl:
          'https://images.unsplash.com/photo-1506794778202-cad84cf45f1d?auto=format&fit=crop&w=600&q=80',
      availabilityStatus: 'Busy',
      serviceIds: ['svc-01', 'svc-03', 'svc-08', 'svc-09', 'svc-14', 'svc-15'],
      workingHours: {
        'Tue – Sun': '9:00 AM – 7:00 PM',
        'Monday': 'Day Off',
      },
    ),
  ];

  /// 16 curated luxury salon services covering all 8 required categories.
  static const List<SalonService> services = [
    SalonService(
      id: 'svc-01',
      name: 'Signature Precision Haircut',
      category: 'Haircut',
      description:
          'Personal style consultation, botanical aromatherapy wash, architectural precision cut tailored to your face geometry, and signature silk blowout.',
      price: 4500,
      durationMinutes: 45,
      imageUrl:
          'https://images.unsplash.com/photo-1562322140-8baeececf3df?auto=format&fit=crop&w=900&q=80',
      beauticianIds: ['b-amaya', 'b-kasun'],
      isFeatured: true,
      isPopular: true,
      rating: 4.9,
      reviewCount: 86,
    ),
    SalonService(
      id: 'svc-02',
      name: 'Parisian Textured Bob Cut',
      category: 'Haircut',
      description:
          'Softly feathered jaw or collarbone bob engineered for effortless volume, refined movement, and clean grown-out structure.',
      price: 5200,
      durationMinutes: 60,
      imageUrl:
          'https://images.unsplash.com/photo-1595476108010-b4d1f102b1b1?auto=format&fit=crop&w=900&q=80',
      beauticianIds: ['b-amaya'],
      isFeatured: true,
      isPopular: false,
      rating: 4.9,
      reviewCount: 54,
    ),
    SalonService(
      id: 'svc-03',
      name: 'Executive Taper & Skin Fade',
      category: 'Haircut',
      description:
          'Seamless modern fade or tailored scissor taper completed with cooling eucalyptus scalp tonic and matte texture styling.',
      price: 3200,
      durationMinutes: 45,
      imageUrl:
          'https://images.unsplash.com/photo-1599351431202-1e0f0137899a?auto=format&fit=crop&w=900&q=80',
      beauticianIds: ['b-kasun'],
      isFeatured: false,
      isPopular: true,
      rating: 4.8,
      reviewCount: 73,
    ),
    SalonService(
      id: 'svc-04',
      name: 'Silk Blowout & Editorial Waves',
      category: 'Hair Styling',
      description:
          'Volume-rich round-brush blowout or soft red-carpet Hollywood waves protected with camellia heat-shielding serum.',
      price: 3800,
      durationMinutes: 45,
      imageUrl:
          'https://images.unsplash.com/photo-1522337094846-8a818192de1f?auto=format&fit=crop&w=900&q=80',
      beauticianIds: ['b-amaya', 'b-dilini'],
      isFeatured: true,
      isPopular: true,
      rating: 4.9,
      reviewCount: 64,
    ),
    SalonService(
      id: 'svc-05',
      name: 'Bridal & Gala Couture Updo',
      category: 'Hair Styling',
      description:
          'Timeless sculptural chignon, romantic braided half-up, or veil-ready bridal styling crafted for all-day elegance.',
      price: 7500,
      durationMinutes: 75,
      imageUrl:
          'https://images.unsplash.com/photo-1519741497674-611481863552?auto=format&fit=crop&w=900&q=80',
      beauticianIds: ['b-dilini'],
      isFeatured: false,
      isPopular: false,
      rating: 5.0,
      reviewCount: 39,
    ),
    SalonService(
      id: 'svc-06',
      name: 'Champagne Dimensional Balayage',
      category: 'Hair Colouring',
      description:
          'Hand-painted seamless sun-lit ribbons with bond-building protection, custom gloss toner, and hydrating silk finish.',
      price: 16500,
      durationMinutes: 150,
      imageUrl:
          'https://images.unsplash.com/photo-1605497788044-5a32c7078486?auto=format&fit=crop&w=900&q=80',
      beauticianIds: ['b-amaya'],
      isFeatured: true,
      isPopular: true,
      rating: 5.0,
      reviewCount: 91,
    ),
    SalonService(
      id: 'svc-07',
      name: 'Luminous Global Gloss Colour',
      category: 'Hair Colouring',
      description:
          'Ammonia-free rich root-to-tip colour in espresso, chestnut, burgundy, or ash tones with mirror-shine gloss sealing.',
      price: 11500,
      durationMinutes: 105,
      imageUrl:
          'https://images.unsplash.com/photo-1522337360788-8b13dee7a37e?auto=format&fit=crop&w=900&q=80',
      beauticianIds: ['b-amaya'],
      isFeatured: false,
      isPopular: true,
      rating: 4.8,
      reviewCount: 47,
    ),
    SalonService(
      id: 'svc-08',
      name: 'Botanical Keratin Gloss Therapy',
      category: 'Hair Treatment',
      description:
          'Formaldehyde-free amino smoothing ritual that tames humidity frizz and restores liquid-silk luminosity for up to 12 weeks.',
      price: 14500,
      durationMinutes: 120,
      imageUrl:
          'https://images.unsplash.com/photo-1519699047748-de8e457a634e?auto=format&fit=crop&w=900&q=80',
      beauticianIds: ['b-amaya', 'b-kasun'],
      isFeatured: true,
      isPopular: false,
      rating: 4.9,
      reviewCount: 52,
    ),
    SalonService(
      id: 'svc-09',
      name: 'Deep Argan & Bond Repair Spa',
      category: 'Hair Treatment',
      description:
          'Steam-infused argan oil and peptide bond-building masque with 15-minute relaxing scalp massage.',
      price: 5500,
      durationMinutes: 60,
      imageUrl:
          'https://images.unsplash.com/photo-1560066984-138dadb4c035?auto=format&fit=crop&w=900&q=80',
      beauticianIds: ['b-amaya', 'b-kasun'],
      isFeatured: false,
      isPopular: true,
      rating: 4.9,
      reviewCount: 41,
    ),
    SalonService(
      id: 'svc-10',
      name: '24K Gold Hydra-Glow Facial',
      category: 'Facial',
      description:
          'Ultrasonic deep cleanse, gentle enzymatic radiance peel, sculpted lymphatic facial massage, and botanical peptide infusion.',
      price: 8800,
      durationMinutes: 60,
      imageUrl:
          'https://images.unsplash.com/photo-1570172619644-dfd03ed5d881?auto=format&fit=crop&w=900&q=80',
      beauticianIds: ['b-dilini'],
      isFeatured: true,
      isPopular: true,
      rating: 4.9,
      reviewCount: 78,
    ),
    SalonService(
      id: 'svc-11',
      name: 'Rose Quartz Calm & Hydrate Facial',
      category: 'Facial',
      description:
          'Cooling rose-quartz gua sha drainage paired with hyaluronic mist and chamomile barrier-soothing sheet therapy.',
      price: 6900,
      durationMinutes: 60,
      imageUrl:
          'https://images.unsplash.com/photo-1512290923902-8a9f81dc236c?auto=format&fit=crop&w=900&q=80',
      beauticianIds: ['b-dilini'],
      isFeatured: false,
      isPopular: false,
      rating: 4.8,
      reviewCount: 33,
    ),
    SalonService(
      id: 'svc-12',
      name: 'Couture Party & Evening Makeup',
      category: 'Makeup',
      description:
          'Skin-first radiant soft glam with luxury editorial formulas, customized lashes, and 16-hour breathable setting finish.',
      price: 9500,
      durationMinutes: 75,
      imageUrl:
          'https://images.unsplash.com/photo-1512496015851-a90fb38ba796?auto=format&fit=crop&w=900&q=80',
      beauticianIds: ['b-dilini'],
      isFeatured: true,
      isPopular: true,
      rating: 5.0,
      reviewCount: 68,
    ),
    SalonService(
      id: 'svc-13',
      name: 'Atelier Signature Bridal Makeup',
      category: 'Makeup',
      description:
          'Complete luminous bridal artistry including skin preparation, precision contouring, editorial lashes, and touch-up kit.',
      price: 28000,
      durationMinutes: 150,
      imageUrl:
          'https://images.unsplash.com/photo-1487412947147-5cebf100ffc2?auto=format&fit=crop&w=900&q=80',
      beauticianIds: ['b-dilini'],
      isFeatured: true,
      isPopular: false,
      rating: 5.0,
      reviewCount: 44,
    ),
    SalonService(
      id: 'svc-14',
      name: 'Royal Hot-Towel Beard Sculpting',
      category: 'Beard Grooming',
      description:
          'Precision razor line-up, eucalyptus steam towel compress, cold-pressed argan beard oil, and soothing sandalwood balm.',
      price: 2600,
      durationMinutes: 30,
      imageUrl:
          'https://images.unsplash.com/photo-1621605815971-fbc98d665033?auto=format&fit=crop&w=900&q=80',
      beauticianIds: ['b-kasun'],
      isFeatured: false,
      isPopular: false,
      rating: 4.9,
      reviewCount: 59,
    ),
    SalonService(
      id: 'svc-15',
      name: 'Aromatherapy Scalp & Detox Ritual',
      category: 'Other Services',
      description:
          'Invigorating rosemary & cedarwood scalp acupressure ritual to relieve tension and leave hair weightlessly refreshed.',
      price: 4200,
      durationMinutes: 45,
      imageUrl:
          'https://images.unsplash.com/photo-1516975080664-ed2fc6a32937?auto=format&fit=crop&w=900&q=80',
      beauticianIds: ['b-dilini', 'b-kasun'],
      isFeatured: false,
      isPopular: false,
      rating: 4.8,
      reviewCount: 29,
    ),
    SalonService(
      id: 'svc-16',
      name: 'Bespoke Brow Lamination & Tint',
      category: 'Other Services',
      description:
          'Architectural brow mapping, gentle keratin lift lamination, and soft natural botanical tint for feathery symmetry.',
      price: 3900,
      durationMinutes: 45,
      imageUrl:
          'https://images.unsplash.com/photo-1522337660859-02fbefca4702?auto=format&fit=crop&w=900&q=80',
      beauticianIds: ['b-amaya', 'b-dilini'],
      isFeatured: false,
      isPopular: true,
      rating: 4.9,
      reviewCount: 46,
    ),
  ];

  static const List<PromotionBanner> promotions = [
    PromotionBanner(
      id: 'promo-1',
      badge: 'ATELIER WELCOME',
      title: '15% Off Your Signature Ritual',
      subtitle: 'Use code LUMIERE15 on haircuts, balayage, or Hydra-Glow facials.',
      code: 'LUMIERE15',
      imageUrl:
          'https://images.unsplash.com/photo-1521590832167-7bcbfaa6381f?auto=format&fit=crop&w=1000&q=80',
      relatedServiceId: 'svc-01',
    ),
    PromotionBanner(
      id: 'promo-2',
      badge: 'SEASONAL GLOW',
      title: '24K Facial + Silk Blowout Duo',
      subtitle: 'Complimentary brow styling when booked together this month.',
      code: 'GLOWDUO',
      imageUrl:
          'https://images.unsplash.com/photo-1570172619644-dfd03ed5d881?auto=format&fit=crop&w=1000&q=80',
      relatedServiceId: 'svc-10',
    ),
    PromotionBanner(
      id: 'promo-3',
      badge: 'AI STUDIO PERK',
      title: 'Try a Colour in AI Studio, Save Rs. 1,500',
      subtitle: 'Present your saved AI Hair Colour preview at checkout.',
      code: 'AICOLOUR',
      imageUrl:
          'https://images.unsplash.com/photo-1605497788044-5a32c7078486?auto=format&fit=crop&w=1000&q=80',
      relatedServiceId: 'svc-06',
    ),
  ];

  static const List<ReviewItem> reviews = [
    ReviewItem(
      id: 'rev-1',
      customerName: 'Nethmi Rajapakse',
      rating: 5.0,
      comment:
          'Amaya understood my hair texture immediately. The layered cut falls effortlessly without heavy styling.',
      dateLabel: '3 days ago',
      serviceName: 'Signature Precision Haircut',
    ),
    ReviewItem(
      id: 'rev-2',
      customerName: 'Tharushi De Silva',
      rating: 5.0,
      comment:
          'Dilini created the most radiant soft-glam makeup for my engagement. Looked flawless in every photo.',
      dateLabel: '1 week ago',
      serviceName: 'Couture Party & Evening Makeup',
    ),
    ReviewItem(
      id: 'rev-3',
      customerName: 'Shehan Bandara',
      rating: 4.9,
      comment:
          'Kasun gives the cleanest taper fade in Colombo and the hot-towel beard ritual is pure relaxation.',
      dateLabel: '2 weeks ago',
      serviceName: 'Executive Taper & Skin Fade',
    ),
    ReviewItem(
      id: 'rev-4',
      customerName: 'Kavindi Jayasinghe',
      rating: 5.0,
      comment:
          'Loved trying champagne balayage in the AI Studio before my appointment—the real result matched closely!',
      dateLabel: '3 weeks ago',
      serviceName: 'Champagne Dimensional Balayage',
    ),
  ];

  /// 12 curated Masonry gallery items across all 5 gallery themes.
  static const List<GalleryPhoto> galleryPhotos = [
    GalleryPhoto(
      id: 'gal-01',
      title: 'Champagne Honey Balayage',
      category: 'Hair Colours',
      imageUrl:
          'https://images.unsplash.com/photo-1522337360788-8b13dee7a37e?auto=format&fit=crop&w=800&q=80',
      aspectRatio: 0.78,
      stylistName: 'Amaya Perera',
      relatedServiceId: 'svc-06',
    ),
    GalleryPhoto(
      id: 'gal-02',
      title: 'Parisian Sculpted Bob',
      category: 'Hairstyles',
      imageUrl:
          'https://images.unsplash.com/photo-1595476108010-b4d1f102b1b1?auto=format&fit=crop&w=800&q=80',
      aspectRatio: 1.05,
      stylistName: 'Amaya Perera',
      relatedServiceId: 'svc-02',
    ),
    GalleryPhoto(
      id: 'gal-03',
      title: 'Luminous Bridal Soft Glam',
      category: 'Bridal Looks',
      imageUrl:
          'https://images.unsplash.com/photo-1487412947147-5cebf100ffc2?auto=format&fit=crop&w=800&q=80',
      aspectRatio: 0.74,
      stylistName: 'Dilini Fernando',
      relatedServiceId: 'svc-13',
    ),
    GalleryPhoto(
      id: 'gal-04',
      title: 'Silk Hollywood Waves',
      category: 'Hairstyles',
      imageUrl:
          'https://images.unsplash.com/photo-1522337094846-8a818192de1f?auto=format&fit=crop&w=800&q=80',
      aspectRatio: 0.92,
      stylistName: 'Amaya Perera',
      relatedServiceId: 'svc-04',
    ),
    GalleryPhoto(
      id: 'gal-05',
      title: 'Golden Evening Editorial',
      category: 'Makeup',
      imageUrl:
          'https://images.unsplash.com/photo-1512496015851-a90fb38ba796?auto=format&fit=crop&w=800&q=80',
      aspectRatio: 0.8,
      stylistName: 'Dilini Fernando',
      relatedServiceId: 'svc-12',
    ),
    GalleryPhoto(
      id: 'gal-06',
      title: 'Keratin Mirror Shine',
      category: 'Transformations',
      imageUrl:
          'https://images.unsplash.com/photo-1519699047748-de8e457a634e?auto=format&fit=crop&w=800&q=80',
      aspectRatio: 1.0,
      stylistName: 'Amaya Perera',
      relatedServiceId: 'svc-08',
    ),
    GalleryPhoto(
      id: 'gal-07',
      title: 'Modern Executive Skin Fade',
      category: 'Hairstyles',
      imageUrl:
          'https://images.unsplash.com/photo-1599351431202-1e0f0137899a?auto=format&fit=crop&w=800&q=80',
      aspectRatio: 0.85,
      stylistName: 'Kasun Jayawardena',
      relatedServiceId: 'svc-03',
    ),
    GalleryPhoto(
      id: 'gal-08',
      title: 'Warm Chestnut Gloss Melt',
      category: 'Hair Colours',
      imageUrl:
          'https://images.unsplash.com/photo-1605497788044-5a32c7078486?auto=format&fit=crop&w=800&q=80',
      aspectRatio: 0.76,
      stylistName: 'Amaya Perera',
      relatedServiceId: 'svc-07',
    ),
    GalleryPhoto(
      id: 'gal-09',
      title: 'Bridal Chignon Elegance',
      category: 'Bridal Looks',
      imageUrl:
          'https://images.unsplash.com/photo-1519741497674-611481863552?auto=format&fit=crop&w=800&q=80',
      aspectRatio: 0.96,
      stylistName: 'Dilini Fernando',
      relatedServiceId: 'svc-05',
    ),
    GalleryPhoto(
      id: 'gal-10',
      title: 'Glass-Skin Dewy Finish',
      category: 'Makeup',
      imageUrl:
          'https://images.unsplash.com/photo-1522337660859-02fbefca4702?auto=format&fit=crop&w=800&q=80',
      aspectRatio: 0.82,
      stylistName: 'Dilini Fernando',
      relatedServiceId: 'svc-12',
    ),
    GalleryPhoto(
      id: 'gal-11',
      title: 'Ivory Salon Transformation',
      category: 'Transformations',
      imageUrl:
          'https://images.unsplash.com/photo-1562322140-8baeececf3df?auto=format&fit=crop&w=800&q=80',
      aspectRatio: 1.05,
      stylistName: 'Amaya Perera',
      relatedServiceId: 'svc-01',
    ),
    GalleryPhoto(
      id: 'gal-12',
      title: 'Velvet Burgundy Highlights',
      category: 'Hair Colours',
      imageUrl:
          'https://images.unsplash.com/photo-1521590832167-7bcbfaa6381f?auto=format&fit=crop&w=800&q=80',
      aspectRatio: 0.8,
      stylistName: 'Amaya Perera',
      relatedServiceId: 'svc-07',
    ),
  ];

  static List<AppointmentRecord> initialAppointments() {
    final now = DateTime.now();
    final inTwoDays = DateTime(now.year, now.month, now.day + 2);
    final lastWeek = DateTime(now.year, now.month, now.day - 7);
    final lastMonth = DateTime(now.year, now.month, now.day - 24);

    return [
      AppointmentRecord(
        id: 'appt-101',
        bookingCode: 'LUM-2026-8412',
        serviceId: 'svc-01',
        serviceName: 'Signature Precision Haircut',
        serviceImageUrl: services[0].imageUrl,
        beauticianId: 'b-amaya',
        beauticianName: 'Amaya Perera',
        beauticianPhotoUrl: beauticians[0].photoUrl,
        date: inTwoDays,
        timeLabel: '10:30 AM',
        startMinutes: 10 * 60 + 30,
        durationMinutes: 45,
        price: 4500,
        paymentMethod: 'Pay at Salon (Cash)',
        paymentStatus: 'Pending',
        status: AppointmentStatus.upcoming,
        verificationStatus: AiVerificationStatus.approved,
        notes: 'Soft face-framing layers with light blowout.',
      ),
      AppointmentRecord(
        id: 'appt-102',
        bookingCode: 'LUM-2026-7904',
        serviceId: 'svc-10',
        serviceName: '24K Gold Hydra-Glow Facial',
        serviceImageUrl: services[9].imageUrl,
        beauticianId: 'b-dilini',
        beauticianName: 'Dilini Fernando',
        beauticianPhotoUrl: beauticians[1].photoUrl,
        date: lastWeek,
        timeLabel: '02:30 PM',
        startMinutes: 14 * 60 + 30,
        durationMinutes: 60,
        price: 8800,
        paymentMethod: 'Card / Online',
        paymentStatus: 'Paid',
        status: AppointmentStatus.completed,
        verificationStatus: AiVerificationStatus.approved,
      ),
      AppointmentRecord(
        id: 'appt-103',
        bookingCode: 'LUM-2026-7218',
        serviceId: 'svc-04',
        serviceName: 'Silk Blowout & Editorial Waves',
        serviceImageUrl: services[3].imageUrl,
        beauticianId: 'b-amaya',
        beauticianName: 'Amaya Perera',
        beauticianPhotoUrl: beauticians[0].photoUrl,
        date: lastMonth,
        timeLabel: '04:00 PM',
        startMinutes: 16 * 60,
        durationMinutes: 45,
        price: 3800,
        paymentMethod: 'Pay at Salon (Cash)',
        paymentStatus: 'Refunded',
        status: AppointmentStatus.cancelled,
        verificationStatus: AiVerificationStatus.approved,
        notes: 'Rescheduled due to travel.',
      ),
    ];
  }

  static List<AiSavedLook> initialSavedLooks() => [
        AiSavedLook(
          id: 'look-1',
          toolType: 'Hairstyle',
          title: 'Parisian Textured Bob',
          styleLabel: 'Bob Haircut',
          beforeImageUrl:
              'https://images.unsplash.com/photo-1534528741775-53994a69daeb?auto=format&fit=crop&w=700&q=80',
          afterImageUrl:
              'https://images.unsplash.com/photo-1595476108010-b4d1f102b1b1?auto=format&fit=crop&w=700&q=80',
          suggestedServiceId: 'svc-02',
          isFavourite: true,
          createdAt: DateTime.now().subtract(const Duration(days: 2)),
        ),
        AiSavedLook(
          id: 'look-2',
          toolType: 'Hair Colour',
          title: 'Champagne Honey Blonde',
          styleLabel: 'Blonde',
          beforeImageUrl:
              'https://images.unsplash.com/photo-1534528741775-53994a69daeb?auto=format&fit=crop&w=700&q=80',
          afterImageUrl:
              'https://images.unsplash.com/photo-1522337360788-8b13dee7a37e?auto=format&fit=crop&w=700&q=80',
          tintOverlay: const Color(0xFFD8B884),
          suggestedServiceId: 'svc-06',
          isFavourite: true,
          createdAt: DateTime.now().subtract(const Duration(days: 5)),
        ),
      ];

  static List<SalonNotification> initialNotifications() {
    final now = DateTime.now();
    return [
      SalonNotification(
        id: 'not-1',
        title: 'Booking Confirmed · LUM-2026-8412',
        body: 'Your Signature Precision Haircut with Amaya Perera is confirmed at 10:30 AM.',
        type: NotificationType.bookingConfirmed,
        timestamp: now.subtract(const Duration(hours: 2)),
        isRead: false,
      ),
      SalonNotification(
        id: 'not-2',
        title: 'Appointment Reminder',
        body: 'Your Lumière Atelier visit is coming up in 2 days. Arrive 10 minutes early for herbal tea.',
        type: NotificationType.bookingReminder,
        timestamp: now.subtract(const Duration(hours: 6)),
        isRead: false,
      ),
      SalonNotification(
        id: 'not-3',
        title: 'Exclusive Offer: 15% Off Rituals',
        body: 'Apply code LUMIERE15 on your next visit for 15% savings.',
        type: NotificationType.promotionalOffer,
        timestamp: now.subtract(const Duration(days: 1)),
        isRead: false,
      ),
      SalonNotification(
        id: 'not-4',
        title: '+80 Loyalty Points Earned',
        body: 'Thank you for completing your 24K Gold Hydra-Glow Facial!',
        type: NotificationType.loyaltyEarned,
        timestamp: now.subtract(const Duration(days: 7)),
        isRead: true,
      ),
      SalonNotification(
        id: 'not-5',
        title: 'Appointment Rescheduled',
        body: 'Your booking with Dilini Fernando was smoothly updated to 2:30 PM.',
        type: NotificationType.appointmentRescheduled,
        timestamp: now.subtract(const Duration(days: 9)),
        isRead: true,
      ),
      SalonNotification(
        id: 'not-6',
        title: 'Booking Cancelled · LUM-2026-7218',
        body: 'Your Silk Blowout appointment was cancelled at your request.',
        type: NotificationType.bookingCancelled,
        timestamp: now.subtract(const Duration(days: 24)),
        isRead: true,
      ),
    ];
  }

  static const List<LoyaltyReward> loyaltyRewards = [
    LoyaltyReward(
      id: 'rew-1',
      title: 'Rs. 1,000 Salon Voucher',
      description: 'Redeem instantly toward any haircut, styling, or facial.',
      pointsCost: 100,
      badge: 'POPULAR',
    ),
    LoyaltyReward(
      id: 'rew-2',
      title: 'Complimentary Argan Gloss Upgrade',
      description: 'Add a botanical shine gloss ritual to your next hair appointment.',
      pointsCost: 180,
      badge: 'SIGNATURE',
    ),
    LoyaltyReward(
      id: 'rew-3',
      title: 'Free Silk Blowout Session',
      description: 'Enjoy a full signature blowout by Amaya or Dilini.',
      pointsCost: 350,
      badge: 'VIP',
    ),
  ];

  static List<LoyaltyPointEvent> initialLoyaltyHistory() => [
        LoyaltyPointEvent(
          id: 'lp-1',
          title: '24K Gold Hydra-Glow Facial Completed',
          deltaPoints: 80,
          date: DateTime.now().subtract(const Duration(days: 7)),
        ),
        LoyaltyPointEvent(
          id: 'lp-2',
          title: 'Champagne Dimensional Balayage',
          deltaPoints: 160,
          date: DateTime.now().subtract(const Duration(days: 34)),
        ),
        LoyaltyPointEvent(
          id: 'lp-3',
          title: 'Welcome Atelier Bonus',
          deltaPoints: 50,
          date: DateTime.now().subtract(const Duration(days: 60)),
        ),
      ];
}
