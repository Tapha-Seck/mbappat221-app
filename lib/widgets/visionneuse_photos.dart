// Fichier : lib/widgets/visionneuse_photos.dart
// La visionneuse plein écran des photos d'un lutteur ou d'un animateur : toutes les photos,
// glisser ou flèches pour passer de l'une à l'autre, pincer pour zoomer, « 2 / 4 » dans la barre.
// Contient aussi deux petits widgets partagés avec la galerie : PhotoEntiere et FlechePhoto.
//
// Nouveaux concepts :
//  - PageController(initialPage:) : la visionneuse s'ouvre sur la photo touchée, pas sur la première.
//  - InteractiveViewer : rend son enfant zoomable et déplaçable, sans aucun calcul de notre part.
//  - ImageFiltered     : applique un filtre (ici un flou) à ce qu'il contient.

import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

import 'package:mbappat221_app/theme/couleurs.dart';

class VisionneusePhotos extends StatefulWidget {
  const VisionneusePhotos({
    super.key,
    required this.photos,
    required this.titre,
    required this.prefixeHero,
    this.indexDepart = 0,
  });

  final List<String> photos;
  final String titre;
  final String prefixeHero;   // mêmes tags Hero que la galerie : la photo « vole » vers le plein écran
  final int indexDepart;

  @override
  State<VisionneusePhotos> createState() => _VisionneusePhotosState();
}

class _VisionneusePhotosState extends State<VisionneusePhotos> {
  late final PageController _pages = PageController(initialPage: widget.indexDepart);
  late int _photoActive = widget.indexDepart;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _allerA(int index) {
    _pages.animateToPage(index, duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
  }

  @override
  Widget build(BuildContext context) {
    final total = widget.photos.length;
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        shape: const Border(),   // pas de trait de séparation sur fond noir
        title: Text(widget.titre, maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: [
          if (total > 1)
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Center(child: Text('${_photoActive + 1} / $total')),
            ),
        ],
      ),
      body: Stack(
        children: [
          PageView.builder(
            controller: _pages,
            itemCount: total,
            onPageChanged: (index) => setState(() => _photoActive = index),
            itemBuilder: (context, index) => InteractiveViewer(
              minScale: 1,
              maxScale: 5,
              child: Center(
                child: Hero(
                  tag: '${widget.prefixeHero}-$index',
                  child: Image.network(widget.photos[index], fit: BoxFit.contain),
                ),
              ),
            ),
          ),
          if (_photoActive > 0)
            Positioned(
              left: 12, top: 0, bottom: 0,
              child: Center(
                child: FlechePhoto(
                    vers: Icons.chevron_left, infobulle: 'Photo précédente', grande: true,
                    onPressed: () => _allerA(_photoActive - 1)),
              ),
            ),
          if (_photoActive < total - 1)
            Positioned(
              right: 12, top: 0, bottom: 0,
              child: Center(
                child: FlechePhoto(
                    vers: Icons.chevron_right, infobulle: 'Photo suivante', grande: true,
                    onPressed: () => _allerA(_photoActive + 1)),
              ),
            ),
        ],
      ),
    );
  }
}

/// Une photo affichée EN ENTIER, sur un fond fait de la même photo floutée et assombrie.
/// Le navigateur ne la télécharge qu'une fois : les deux Image.network ont la même adresse (cache).
class PhotoEntiere extends StatelessWidget {
  const PhotoEntiere({super.key, required this.url, required this.tag});

  final String url;
  final String tag;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,   // chaque couche remplit tout le cadre
      children: [
        ImageFiltered(
          imageFilter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
          child: Image.network(url, fit: BoxFit.cover, errorBuilder: (context, erreur, pile) => const SizedBox()),
        ),
        const ColoredBox(color: Color(0x66000000)),   // noir à 40 % d'opacité
        Hero(
          tag: tag,
          child: Image.network(
            url,
            fit: BoxFit.contain,
            errorBuilder: (context, erreur, pile) => const Center(
              child: Icon(Icons.broken_image_outlined, color: Couleurs.blanc, size: 48),
            ),
          ),
        ),
      ],
    );
  }
}

/// Un bouton rond semi-transparent avec une flèche, posé sur la photo.
class FlechePhoto extends StatelessWidget {
  const FlechePhoto({
    super.key,
    required this.vers,
    required this.infobulle,
    required this.onPressed,
    this.grande = false,
  });

  final IconData vers;          // Icons.chevron_left ou Icons.chevron_right
  final String infobulle;       // lue par les lecteurs d'écran, affichée au survol sur le web
  final VoidCallback onPressed;
  final bool grande;            // plus grande dans la visionneuse plein écran

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0x99000000),   // noir à 60 %
      shape: const CircleBorder(),
      child: IconButton(
        tooltip: infobulle,
        onPressed: onPressed,
        icon: Icon(vers, color: Couleurs.blanc, size: grande ? 34 : 26),
      ),
    );
  }
}
