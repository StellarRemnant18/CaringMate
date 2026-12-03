enum FirstAidSectionType {
  emergencyOverview,
  warningSigns,
  immediateActions,
  whatNotToDo,
  callEmergencyServices,
  hospitalTreatment,
}

extension FirstAidSectionTypeExtension on FirstAidSectionType {
  String get title {
    switch (this) {
      case FirstAidSectionType.emergencyOverview:
        return 'Emergency Overview';
      case FirstAidSectionType.warningSigns:
        return 'Recognising Warning Signs';
      case FirstAidSectionType.immediateActions:
        return 'Immediate First-Aid Actions';
      case FirstAidSectionType.whatNotToDo:
        return 'What NOT to Do';
      case FirstAidSectionType.callEmergencyServices:
        return 'When to Call Emergency Services';
      case FirstAidSectionType.hospitalTreatment:
        return 'When Hospital Treatment Is Necessary';
    }
  }
}

/// Represents one of the four First Aid categories.
class FirstAidCategory {
  const FirstAidCategory({
    required this.id,
    required this.title,
    required this.description,
    required this.iconName,
    required this.guideIds,
  });

  final String id;
  final String title;
  final String description;

  /// Flutter Material icon name, resolved by the UI layer.
  final String iconName;

  /// IDs of the guides belonging to this category.
  final List<String> guideIds;
}

/// Represents one detailed section inside an emergency guide.
class FirstAidSection {
  const FirstAidSection({
    required this.type,
    required this.paragraphs,
    this.bulletPoints = const [],
    this.importantNote,
  });

  final FirstAidSectionType type;

  /// Detailed explanatory paragraphs.
  final List<String> paragraphs;

  /// Supporting instructions or points, where appropriate.
  final List<String> bulletPoints;

  /// Optional additional safety note.
  final String? importantNote;

  String get title => type.title;
}

/// Represents one complete emergency first-aid guide.
class FirstAidGuide {
  const FirstAidGuide({
    required this.id,
    required this.categoryId,
    required this.title,
    required this.summary,
    required this.sections,
  });

  /// Unique identifier, for example: road_traffic_accidents.
  final String id;

  /// Must match the ID of a FirstAidCategory.
  final String categoryId;

  /// Emergency topic displayed to the user.
  final String title;

  /// Short description displayed in guide lists and search results.
  final String summary;

  /// All six detailed sections belonging to this guide.
  final List<FirstAidSection> sections;

  /// Checks whether all six required section types are present exactly once.
  bool get hasAllRequiredSections {
    if (sections.length != FirstAidSectionType.values.length) {
      return false;
    }

    final types = sections.map((section) => section.type).toSet();

    return types.length == FirstAidSectionType.values.length &&
        FirstAidSectionType.values.every(types.contains);
  }

  /// Retrieves a particular section by its type.
  FirstAidSection? sectionFor(FirstAidSectionType type) {
    for (final section in sections) {
      if (section.type == type) {
        return section;
      }
    }

    return null;
  }
}
