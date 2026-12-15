// Fichier : lib/widgets/pastille_icone.dart
// Une icône dans un rond : or avec icône noire par défaut, comme les boutons et le logo.
// Utilisée devant chaque ligne de liste (onglet Plus, Nous contacter) pour un rendu uniforme.

import 'package:flutter/material.dart';

import 'package:mbappat221_app/theme/couleurs.dart';

class PastilleIcone extends StatelessWidget {
  /// [fond] et [couleurIcone] : seulement pour les réseaux sociaux (rouge YouTube, bleu Facebook...).
  const PastilleIcone({
    super.key,
    required this.icone,
    this.fond = Couleurs.or,
    this.couleurIcone = Couleurs.noir,
    this.taille = 40,
  });

  final IconData icone;
  final Color fond;
  final Color couleurIcone;
  final double taille;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: taille,
      height: taille,
      decoration: BoxDecoration(color: fond, shape: BoxShape.circle),
      child: Icon(icone, size: taille * 0.55, color: couleurIcone),
    );
  }
}
