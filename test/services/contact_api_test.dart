// Fichier : test/services/contact_api_test.dart

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:mbappat221_app/services/client_api.dart';
import 'package:mbappat221_app/services/contact_api.dart';

void main() {
  test('contact : numéros, WhatsApp, e-mail ; réseaux absents = null', () async {
    final faux = MockClient((requete) async {
      expect(requete.url.toString(), 'http://test/api/contact');
      return http.Response.bytes(
          utf8.encode('{"telephones": ["77 762 45 32", "78 472 27 64"], "whatsapp": "77 762 45 32", '
              '"email": "contact@exemple.sn", "youtube": "https://www.youtube.com/@exemple", '
              '"facebook": null, "tiktok": null}'),
          200,
          headers: {'content-type': 'application/json'});
    });
    final api = ContactApi(ClientApi(client: faux, urlBase: 'http://test'));

    final contact = await api.contact();

    expect(contact.telephones, ['77 762 45 32', '78 472 27 64']);
    expect(contact.whatsapp, '77 762 45 32');
    expect(contact.email, 'contact@exemple.sn');
    expect(contact.facebook, isNull);
    expect(contact.aDesReseaux, isTrue);   // YouTube renseigné
  });
}
