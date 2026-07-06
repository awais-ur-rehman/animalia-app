class ImageAttribution {
  final String? artist;
  final String? licenseShortName;
  final String? licenseUrl;
  final String? credit;

  const ImageAttribution({
    this.artist,
    this.licenseShortName,
    this.licenseUrl,
    this.credit,
  });

  factory ImageAttribution.fromJson(Map<String, dynamic> j) => ImageAttribution(
        artist: j['artist'] as String?,
        licenseShortName: j['licenseShortName'] as String?,
        licenseUrl: j['licenseUrl'] as String?,
        credit: j['credit'] as String?,
      );
}

class Animal {
  final String id;
  final int sequenceIndex;
  final String name;
  final String? scientificName;
  final String category;
  final String? conservationStatus;
  final String shortDescription;
  final String longDescription;
  final String? imageUrl;
  final ImageAttribution imageAttribution;

  const Animal({
    required this.id,
    required this.sequenceIndex,
    required this.name,
    this.scientificName,
    required this.category,
    this.conservationStatus,
    required this.shortDescription,
    required this.longDescription,
    this.imageUrl,
    required this.imageAttribution,
  });

  factory Animal.fromJson(Map<String, dynamic> j) => Animal(
        id: j['id'] as String,
        sequenceIndex: j['sequenceIndex'] as int,
        name: j['name'] as String,
        scientificName: j['scientificName'] as String?,
        category: j['category'] as String,
        conservationStatus: j['conservationStatus'] as String?,
        shortDescription: j['shortDescription'] as String? ?? '',
        longDescription: j['longDescription'] as String? ?? '',
        imageUrl: j['imageUrl'] as String?,
        imageAttribution: ImageAttribution.fromJson(
          j['imageAttribution'] as Map<String, dynamic>? ?? {},
        ),
      );
}
