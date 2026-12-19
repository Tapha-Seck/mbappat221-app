// Fichier : lib/ecrans/plus/ecran_plus.dart
// Onglet « Plus » : les rubriques secondaires (animateurs, à propos, contact).
// « Nous contacter » ouvre la page de contact (coordonnées lues sur le serveur).

import 'package:flutter/material.dart';

import 'package:mbappat221_app/ecrans/plus/ecran_a_propos.dart';
import 'package:mbappat221_app/ecrans/plus/ecran_animateurs.dart';
import 'package:mbappat221_app/ecrans/plus/ecran_contact.dart';
import 'package:mbappat221_app/services/animateur_api.dart';
import 'package:mbappat221_app/services/contact_api.dart';
import 'package:mbappat221_app/theme/couleurs.dart';
import 'package:mbappat221_app/widgets/barre_mbappat.dart';
import 'package:mbappat221_app/widgets/pastille_icone.dart';

class EcranPlus extends StatelessWidget {
  const EcranPlus({super.key, required this.animateurApi, required this.contactApi, this.surRecherche});

  final AnimateurApi animateurApi;
  final ContactApi contactApi;

  /// La loupe de la barre : ouvre la recherche générale (null = pas de loupe).
  final VoidCallback? surRecherche;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: BarreMbappat(surRecherche: surRecherche),   // logo à gauche, loupe à droite
      // ListView : une liste qui défile (comme un <ul> dans une page web).
      body: ListView(
        children: [
          // ListTile : une ligne toute prête avec icône à gauche, titre, sous-titre et flèche à droite.
          ListTile(
            leading: const PastilleIcone(icone: Icons.mic_none),
            title: const Text('Animateurs et Tv Tv'),
            subtitle: const Text('Cantatrices, griots et chaînes YouTube de la lutte simple'),
            trailing: const Icon(Icons.chevron_right),
            // () => ... : une lambda sans paramètre, comme () -> ... en Java.
            onTap: () => EcranAnimateurs.ouvrir(context, animateurApi),
          ),
          ListTile(
            leading: const PastilleIcone(icone: Icons.info_outline),
            title: const Text('À propos de Mbappat 221'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => EcranAPropos.ouvrir(context),
          ),
          ListTile(
            leading: const PastilleIcone(icone: Icons.mail_outline),
            title: const Text('Nous contacter'),
            subtitle: const Text('Annoncer un gala, signaler une erreur, nous suivre'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => EcranContact.ouvrir(context, contactApi),
          ),
          const Divider(),
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'Mbappat 221 · par Sérère Réfoum',
              textAlign: TextAlign.center,
              style: TextStyle(color: Couleurs.grisTexte, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}