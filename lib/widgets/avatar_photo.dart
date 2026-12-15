// Fichier : lib/widgets/avatar_photo.dart
// Une photo ronde (lutteur, animateur), cadrée sur le haut (le visage), ou à défaut l'initiale du nom.

import 'package:flutter/material.dart';

import 'package:mbappat221_app/theme/couleurs.dart';

class AvatarPhoto extends StatelessWidget {
  const AvatarPhoto({super.key, required this.nom, this.url, this.rayon = 24});

  final String nom;
  final String? url;     // adresse complète, ou null
  final double rayon;

  @override
  Widget build(BuildContext context) {
    final adresse = url;
    // Un Container rond plutôt qu'un CircleAvatar : DecorationImage permet de choisir QUELLE partie
    // de la photo garder. Alignment(0, -0.6) = centré en largeur, vers le HAUT en hauteur :
    // sur une photo en pied, le visage reste dans le rond au lieu du ventre.
    return Container(
      width: rayon * 2,
      height: rayon * 2,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Couleurs.noir,
        image: adresse == null
            ? null
            : DecorationImage(
                image: NetworkImage(adresse),
                fit: BoxFit.cover,
                alignment: const Alignment(0, -0.6),
                onError: (erreur, pile) {},   // image introuvable : le rond noir reste
              ),
      ),
      child: adresse == null
          ? Text(
              nom.isEmpty ? '?' : nom[0].toUpperCase(),
              style: TextStyle(fontSize: rayon * 0.8, fontWeight: FontWeight.w900, color: Couleurs.or),
            )
          : null,
    );
  }
}
