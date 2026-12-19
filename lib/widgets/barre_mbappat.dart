// Fichier : lib/widgets/barre_mbappat.dart
// La barre du haut des 5 onglets principaux (Accueil, Galas, Lutteurs, Classement, Plus) :
// le logo TOUJOURS à gauche, la loupe TOUJOURS tout à droite, à la même place sur chaque écran.
//
// Un seul widget partagé plutôt que 5 AppBar recopiées : changer la barre ici la change partout
// (≈ un fragment Thymeleaf th:replace="~{fragments :: entete}" réutilisé par toutes les pages).
//
// Nouveaux concepts :
//  - PreferredSizeWidget : « Scaffold.appBar » n'accepte qu'un widget qui annonce sa hauteur
//    à l'avance (preferredSize). Une classe qui « implements PreferredSizeWidget » s'engage à la
//    fournir, comme une classe Java qui implémente une interface.
//  - centerTitle: false : sur iPhone (et parfois sur le web), Flutter CENTRE le titre par défaut,
//    pour imiter iOS. On force l'alignement à gauche pour que le logo ne bouge jamais.

import 'package:flutter/material.dart';

class BarreMbappat extends StatelessWidget implements PreferredSizeWidget {
  const BarreMbappat({super.key, this.surRecherche, this.actions = const [], this.bas});

  /// Ouvre la recherche générale. null = pas de loupe.
  final VoidCallback? surRecherche;

  /// Boutons propres à un écran (ex. « Actualiser » du classement), placés AVANT la loupe :
  /// la loupe reste ainsi toujours au même endroit, tout à droite.
  final List<Widget> actions;

  /// Un widget collé sous la barre (ex. les onglets « À venir / Résultats » des galas).
  final PreferredSizeWidget? bas;

  static const double _hauteur = 64;

  /// La hauteur totale : la barre + ce qui est collé dessous (0 s'il n'y a rien).
  /// « ?. » puis « ?? » : bas?.preferredSize.height vaut null si bas est null, et « ?? 0 » remplace
  /// alors null par 0 (≈ Optional.ofNullable(bas).map(...).orElse(0.0) en Java).
  @override
  Size get preferredSize => Size.fromHeight(_hauteur + (bas?.preferredSize.height ?? 0));

  @override
  Widget build(BuildContext context) {
    final recherche = surRecherche;
    return AppBar(
      toolbarHeight: _hauteur,
      centerTitle: false,   // logo à gauche sur Android, iPhone ET web
      titleSpacing: 16,     // même marge à gauche que le contenu des pages
      title: Image.asset(
        'assets/images/logo_mbappat221.png',
        height: 46,
        semanticLabel: 'Mbappat 221',   // lu à voix haute par les lecteurs d'écran
      ),
      actions: [
        ...actions,   // « ... » (spread) : insère tous les éléments d'une liste dans une autre
        if (recherche != null)
          IconButton(
            tooltip: 'Rechercher',
            icon: const Icon(Icons.search, size: 28),
            onPressed: recherche,
          ),
        const SizedBox(width: 8),
      ],
      bottom: bas,
    );
  }
}
