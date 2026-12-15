// Fichier : lib/services/contact_api.dart
// Les coordonnées publiques : GET /api/contact.
// Elles sont sur le serveur (application.yaml) : un numéro qui change ne demande pas de nouvelle
// version de l'application.

import 'package:mbappat221_app/modeles/contact.dart';
import 'package:mbappat221_app/services/client_api.dart';

class ContactApi {
  const ContactApi(this._client);

  final ClientApi _client;

  Future<Contact> contact() async {
    final json = await _client.lireJson('/api/contact');
    return Contact.fromJson(json);
  }
}
