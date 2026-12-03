enum ActivityCategory { exercises, yoga, sports }

class ActivityDefinition {
  const ActivityDefinition({
    required this.id,
    required this.name,
    required this.category,
    required this.description,
    required this.recommendedMinutes,
    required this.icon,
  });

  final String id;
  final String name;
  final ActivityCategory category;
  final String description;
  final int recommendedMinutes;
  final String icon;
}

class ActivitySessionRecord {
  const ActivitySessionRecord({
    required this.id,
    required this.activityId,
    required this.activityName,
    required this.category,
    required this.durationSeconds,
    required this.completedAt,
    this.perceivedEffort,
    this.notes = '',
  });

  final String id;
  final String activityId;
  final String activityName;
  final ActivityCategory category;
  final int durationSeconds;
  final DateTime completedAt;
  final String? perceivedEffort;
  final String notes;

  Map<String, Object?> toJson() => {
    'id': id,
    'activityId': activityId,
    'activityName': activityName,
    'category': category.name,
    'durationSeconds': durationSeconds,
    'completedAt': completedAt.toIso8601String(),
    'perceivedEffort': perceivedEffort,
    'notes': notes,
  };

  factory ActivitySessionRecord.fromJson(Map<String, dynamic> json) {
    return ActivitySessionRecord(
      id: json['id'] as String,
      activityId: json['activityId'] as String,
      activityName: json['activityName'] as String,
      category: ActivityCategory.values.firstWhere(
        (value) => value.name == json['category'],
        orElse: () => ActivityCategory.exercises,
      ),
      durationSeconds: (json['durationSeconds'] as num).toInt(),
      completedAt: DateTime.parse(json['completedAt'] as String),
      perceivedEffort: json['perceivedEffort'] as String?,
      notes: json['notes'] as String? ?? '',
    );
  }
}

const caringMateActivities = <ActivityDefinition>[
  ActivityDefinition(id: 'ex-walking', name: 'Walking', category: ActivityCategory.exercises, description: 'Steady outdoor or indoor pace for heart and joint health', recommendedMinutes: 30, icon: 'directions_walk'),
  ActivityDefinition(id: 'ex-running', name: 'Running', category: ActivityCategory.exercises, description: 'Sustained aerobic cardio pace', recommendedMinutes: 25, icon: 'directions_run'),
  ActivityDefinition(id: 'ex-jogging', name: 'Jogging', category: ActivityCategory.exercises, description: 'Light conversational endurance jog', recommendedMinutes: 25, icon: 'sprint'),
  ActivityDefinition(id: 'ex-treadmill', name: 'Treadmill', category: ActivityCategory.exercises, description: 'Controlled indoor walking or running', recommendedMinutes: 20, icon: 'monitor_heart'),
  ActivityDefinition(id: 'ex-stretching', name: 'Stretching', category: ActivityCategory.exercises, description: 'Full-body mobility and gentle muscle release', recommendedMinutes: 15, icon: 'accessibility_new'),
  ActivityDefinition(id: 'ex-strength', name: 'Strength Training', category: ActivityCategory.exercises, description: 'Resistance bands, weights, or bodyweight sets', recommendedMinutes: 30, icon: 'fitness_center'),
  ActivityDefinition(id: 'ex-indoor-cycling', name: 'Stationary Cycling', category: ActivityCategory.exercises, description: 'Low-impact indoor bike workout', recommendedMinutes: 25, icon: 'pedal_bike'),
  ActivityDefinition(id: 'ex-jumprope', name: 'Jump Rope', category: ActivityCategory.exercises, description: 'Coordination and cardio intervals', recommendedMinutes: 15, icon: 'repeat'),
  ActivityDefinition(id: 'ex-balance-core', name: 'Balance & Core Stability', category: ActivityCategory.exercises, description: 'Posture, stability, and fall-prevention routine', recommendedMinutes: 20, icon: 'accessibility'),
  ActivityDefinition(id: 'yg-basic', name: 'Basic Yoga', category: ActivityCategory.yoga, description: 'Foundational standing and seated postures', recommendedMinutes: 25, icon: 'self_improvement'),
  ActivityDefinition(id: 'yg-surya', name: 'Surya Namaskar', category: ActivityCategory.yoga, description: 'A flowing Sun Salutation sequence', recommendedMinutes: 20, icon: 'wb_sunny'),
  ActivityDefinition(id: 'yg-meditation', name: 'Meditation', category: ActivityCategory.yoga, description: 'Quiet mindfulness and calm awareness', recommendedMinutes: 15, icon: 'spa'),
  ActivityDefinition(id: 'yg-breathing', name: 'Breathing Exercises', category: ActivityCategory.yoga, description: 'Paced breathing and relaxation', recommendedMinutes: 10, icon: 'air'),
  ActivityDefinition(id: 'yg-flexibility', name: 'Flexibility Session', category: ActivityCategory.yoga, description: 'Slow holds for spine, hips, and shoulders', recommendedMinutes: 20, icon: 'self_improvement'),
  ActivityDefinition(id: 'yg-guided', name: 'Guided Yoga Session', category: ActivityCategory.yoga, description: 'Structured restorative sequence with cool-down', recommendedMinutes: 30, icon: 'favorite_border'),
  ActivityDefinition(id: 'sp-badminton', name: 'Badminton', category: ActivityCategory.sports, description: 'Singles or doubles court play', recommendedMinutes: 40, icon: 'sports_tennis'),
  ActivityDefinition(id: 'sp-volleyball', name: 'Volleyball', category: ActivityCategory.sports, description: 'Team court session and reflex movement', recommendedMinutes: 45, icon: 'sports_volleyball'),
  ActivityDefinition(id: 'sp-swimming', name: 'Swimming', category: ActivityCategory.sports, description: 'Lap or recreational swim', recommendedMinutes: 30, icon: 'pool'),
  ActivityDefinition(id: 'sp-football', name: 'Football', category: ActivityCategory.sports, description: 'Field play and team movement', recommendedMinutes: 45, icon: 'sports_soccer'),
  ActivityDefinition(id: 'sp-basketball', name: 'Basketball', category: ActivityCategory.sports, description: 'Shootaround or full-court play', recommendedMinutes: 40, icon: 'sports_basketball'),
  ActivityDefinition(id: 'sp-cricket', name: 'Cricket', category: ActivityCategory.sports, description: 'Practice, bowling, batting, or fielding', recommendedMinutes: 60, icon: 'sports_cricket'),
  ActivityDefinition(id: 'sp-cycling', name: 'Cycling', category: ActivityCategory.sports, description: 'Outdoor road or park ride', recommendedMinutes: 40, icon: 'directions_bike'),
  ActivityDefinition(id: 'sp-tennis', name: 'Tennis', category: ActivityCategory.sports, description: 'Baseline rallies and court footwork', recommendedMinutes: 45, icon: 'sports_tennis'),
  ActivityDefinition(id: 'sp-table-tennis', name: 'Table Tennis', category: ActivityCategory.sports, description: 'Brisk reflex play and lateral footwork', recommendedMinutes: 30, icon: 'sports_tennis'),
];
