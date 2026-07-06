class ChildProfile {
  final String id;
  final String name;
  final String avatarKey;
  final String ageBand;

  const ChildProfile({
    required this.id,
    required this.name,
    required this.avatarKey,
    required this.ageBand,
  });

  factory ChildProfile.fromJson(Map<String, dynamic> j) => ChildProfile(
        id: j['id'] as String,
        name: j['name'] as String,
        avatarKey: j['avatarKey'] as String,
        ageBand: j['ageBand'] as String,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'avatarKey': avatarKey,
        'ageBand': ageBand,
      };

  ChildProfile copyWith({String? name, String? avatarKey, String? ageBand}) => ChildProfile(
        id: id,
        name: name ?? this.name,
        avatarKey: avatarKey ?? this.avatarKey,
        ageBand: ageBand ?? this.ageBand,
      );
}
