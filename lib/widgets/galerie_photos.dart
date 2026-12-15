// Fichier : lib/widgets/galerie_photos.dart
// Une galerie de photos (lutteurs, animateurs) : un APERÇU compact, avec flèches précédente / suivante.
// Un appui sur la photo ouvre la visionneuse plein écran (toutes les photos, zoom, flèches).
//
// Nouveaux concepts :
//  - PageView + PageController : des pages qu'on fait glisser du doigt ; le contrôleur permet aussi
//                                de changer de page par le code (les flèches).
//  - AnimatedContainer : un conteneur qui s'anime tout seul quand ses dimensions changent
//                        (les petits points sous la galerie).
//  - Stack / Positioned : des widgets empilés ; Positioned place un enfant contre un bord (les flèches).
//
// La photo n'est JAMAIS coupée : elle est affichée en entier (BoxFit.contain). Les bandes vides
// sont remplies par la même photo, agrandie, floutée et assombrie (voir PhotoEntiere).

import 'package:flutter/material.dart';

import 'package:mbappat221_app/theme/couleurs.dart';
import 'package:mbappat221_app/widgets/visionneuse_photos.dart';

/// Des photos qu'on fait glisser du doigt ou avec les flèches ; un appui ouvre le plein écran.
/// StatefulWidget : il retient la photo affichée et possède le PageController.
class GaleriePhotos extends StatefulWidget {
  const GaleriePhotos({
    super.key,
    required this.photos,
    required this.titre,
    required this.prefixeHero,
    this.hauteur = 260,
  });

  final List<String> photos;   // adresses COMPLÈTES
  final String titre;          // titre de la visionneuse plein écran
  final String prefixeHero;    // ex. « photo-lutteur-5 » : rend le tag Hero unique
  final double hauteur;        // aperçu compact : la photo en grand, c'est au clic

  @override
  State<GaleriePhotos> createState() => _GaleriePhotosState();
}

class _GaleriePhotosState extends State<GaleriePhotos> {
  // Comme une ressource Java à fermer : créé avec l'état, libéré dans dispose().
  final _pages = PageController();
  int _photoActive = 0;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _allerA(int index) {
    _pages.animateToPage(index, duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
  }

  void _ouvrirPleinEcran(int index) {
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (context) => VisionneusePhotos(
        photos: widget.photos,
        titre: widget.titre,
        prefixeHero: widget.prefixeHero,
        indexDepart: index,
      ),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final plusieurs = widget.photos.length > 1;
    return Column(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: SizedBox(
            height: widget.hauteur,
            child: Stack(
              children: [
                // PageView.builder : une page par photo, construite seulement quand elle apparaît.
                PageView.builder(
                  controller: _pages,
                  itemCount: widget.photos.length,
                  onPageChanged: (index) => setState(() => _photoActive = index),
                  itemBuilder: (context, index) => GestureDetector(
                    onTap: () => _ouvrirPleinEcran(index),
                    child: PhotoEntiere(url: widget.photos[index], tag: '${widget.prefixeHero}-$index'),
                  ),
                ),
                // Les flèches : pas de « précédente » sur la première, pas de « suivante » sur la dernière.
                if (plusieurs && _photoActive > 0)
                  Positioned(
                    left: 8, top: 0, bottom: 0,
                    child: Center(
                      child: FlechePhoto(
                          vers: Icons.chevron_left, infobulle: 'Photo précédente',
                          onPressed: () => _allerA(_photoActive - 1)),
                    ),
                  ),
                if (plusieurs && _photoActive < widget.photos.length - 1)
                  Positioned(
                    right: 8, top: 0, bottom: 0,
                    child: Center(
                      child: FlechePhoto(
                          vers: Icons.chevron_right, infobulle: 'Photo suivante',
                          onPressed: () => _allerA(_photoActive + 1)),
                    ),
                  ),
                // Petit rappel en bas à droite : on peut agrandir.
                const Positioned(
                  right: 10, bottom: 10,
                  child: IgnorePointer(   // ne bloque pas l'appui sur la photo
                    child: CircleAvatar(
                      radius: 14,
                      backgroundColor: Color(0x99000000),
                      child: Icon(Icons.zoom_out_map, size: 16, color: Couleurs.blanc),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (plusieurs) ...[
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < widget.photos.length; i++)
                // Le point actif s'allonge en douceur (200 ms) ; un appui sur un point y va directement.
                GestureDetector(
                  onTap: () => _allerA(i),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    width: i == _photoActive ? 22 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: i == _photoActive ? Couleurs.or : Couleurs.bordure,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }
}
