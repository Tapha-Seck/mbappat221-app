// Fichier : lib/modeles/contact.dart
// Les coordonnées publiques de Mbappat 221 : miroir de ContactDto (backend), GET /api/contact.
// null (ou liste vide) = rubrique masquée.

class Contact {
  const Contact({
    this.telephones = const [],
    this.whatsapp,
    this.email,
    this.youtube,
    this.facebook,
    this.tiktok,
  });

  final List<String> telephones;
  final String? whatsapp;
  final String? email;
  final String? youtube;
  final String? facebook;
  final String? tiktok;

  factory Contact.fromJson(Map<String, dynamic> json) {
    return Contact(
      // « cast<String>() » : la liste JSON est une List<dynamic> ; on garantit qu'elle contient des String.
      telephones: (json['telephones'] as List<dynamic>? ?? const []).cast<String>(),
      whatsapp: json['whatsapp'] as String?,
      email: json['email'] as String?,
      youtube: json['youtube'] as String?,
      facebook: json['facebook'] as String?,
      tiktok: json['tiktok'] as String?,
    );
  }

  /// Au moins un réseau social : la rubrique « Suivez-nous » s'affiche.
  bool get aDesReseaux => youtube != null || facebook != null || tiktok != null;
}
