// Fichier : lib/widgets/carrousel.dart
// Un carrousel GÉNÉRIQUE : une carte à la fois, flèches précédente / suivante, compteur « 2 / 5 »,
// glisser du doigt. Sert aujourd'hui aux galas à venir de l'accueil, demain aux actualités.
//
// Nouveaux concepts :
//  - Classe générique Carrousel<T> : exactement comme une classe générique Java (List<T>).
//    T = Gala aujourd'hui, Actualite demain, sans réécrire le carrousel.
//  - Fonction en paramètre (Widget Function(BuildContext, T)) : l'équivalent d'une
//    java.util.function.BiFunction<BuildContext, T, Widget> passée au constructeur.
//  - AnimatedSwitcher + AnimatedSize : la carte change en fondu, et la hauteur s'adapte en douceur
//    (les cartes n'ont pas toutes la même hauteur, contrairement à un PageView qui en impose une).
//  - GestureDetector.onHorizontalDragEnd : détecte un glissement du doigt vers la gauche ou la droite.

import 'package:flutter/material.dart';

import 'package:mbappat221_app/theme/couleurs.dart';

class Carrousel<T> extends StatefulWidget {
  const Carrousel({
    super.key,
    required this.elements,
    required this.construire,
    required this.titre,
    this.nomElement = 'élément',
  });

  final List<T> elements;                                  // au moins un élément
  final Widget Function(BuildContext context, T element) construire;
  final String titre;                                      // « Galas à venir »
  final String nomElement;                                 // « gala » → infobulles « Gala suivant »

  @override
  State<Carrousel<T>> createState() => _CarrouselState<T>();
}

class _CarrouselState<T> extends State<Carrousel<T>> {
  int _index = 0;

  bool get _aPrecedent => _index > 0;
  bool get _aSuivant => _index < widget.elements.length - 1;

  void _aller(int delta) => setState(() => _index += delta);

  /// Un glissement assez rapide vers la gauche = suivant, vers la droite = précédent.
  void _glissement(DragEndDetails fin) {
    final vitesse = fin.primaryVelocity ?? 0;
    if (vitesse < -200 && _aSuivant) {
      _aller(1);
    } else if (vitesse > 200 && _aPrecedent) {
      _aller(-1);
    }
  }

  @override
  Widget build(BuildContext context) {
    final total = widget.elements.length;
    final nom = widget.nomElement[0].toUpperCase() + widget.nomElement.substring(1);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // L'en-tête : le titre à gauche, puis « 2 / 5 » et les flèches à droite (si plusieurs).
        Row(
          children: [
            Expanded(
              child: Text(widget.titre,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
            ),
            if (total > 1) ...[
              Text('${_index + 1} / $total',
                  style: const TextStyle(color: Couleurs.grisTexte, fontWeight: FontWeight.w600)),
              const SizedBox(width: 4),
              _BoutonFleche(
                icone: Icons.chevron_left,
                infobulle: '$nom précédent',
                onPressed: _aPrecedent ? () => _aller(-1) : null,   // null = bouton grisé
              ),
              const SizedBox(width: 6),
              _BoutonFleche(
                icone: Icons.chevron_right,
                infobulle: '$nom suivant',
                onPressed: _aSuivant ? () => _aller(1) : null,
              ),
            ],
          ],
        ),
        const SizedBox(height: 8),
        GestureDetector(
          onHorizontalDragEnd: total > 1 ? _glissement : null,
          child: AnimatedSize(
            duration: const Duration(milliseconds: 250),
            alignment: Alignment.topCenter,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              // La clé change avec l'index : AnimatedSwitcher sait que c'est une NOUVELLE carte.
              child: KeyedSubtree(
                key: ValueKey(_index),
                child: widget.construire(context, widget.elements[_index]),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Une petite flèche ronde, dorée quand elle est utilisable, grisée sinon.
class _BoutonFleche extends StatelessWidget {
  const _BoutonFleche({required this.icone, required this.infobulle, required this.onPressed});

  final IconData icone;
  final String infobulle;
  final VoidCallback? onPressed;   // null : on est au bout, la flèche est grisée

  @override
  Widget build(BuildContext context) {
    final actif = onPressed != null;
    return SizedBox(
      width: 36,
      height: 36,
      child: IconButton.filled(
        tooltip: infobulle,
        padding: EdgeInsets.zero,
        onPressed: onPressed,
        style: IconButton.styleFrom(
          backgroundColor: Couleurs.or,
          foregroundColor: Couleurs.noir,
          disabledBackgroundColor: Couleurs.bordure,
          disabledForegroundColor: Couleurs.grisTexte,
        ),
        icon: Icon(icone, size: actif ? 24 : 22),
      ),
    );
  }
}
