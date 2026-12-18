// Fichier : lib/ecrans/accueil/ecran_accueil.dart
// Onglet « Accueil » : la vitrine animée, les galas à venir (carrousel), puis le leader de chaque catégorie.
//
// Concept déjà vu : découper un écran en petits widgets privés (_Vitrine, _TitreSection, _CarteRubrique),
// l'équivalent d'extraire des méthodes privées en Java pour garder build() lisible.
//
// Nouveaux concepts :
//  - Timer.periodic   : une action répétée à intervalle régulier (≈ ScheduledExecutorService en Java) ;
//  - AnimatedSwitcher : anime le passage d'un widget à un autre (ici, d'une phrase à la suivante) ;
//  - un même Future partagé par deux widgets : UNE seule requête pour la vitrine et la carte du gala.

import 'dart:async';

import 'package:flutter/material.dart';

import 'package:mbappat221_app/ecrans/galas/carte_gala.dart';
import 'package:mbappat221_app/ecrans/galas/ecran_fiche_gala.dart';
import 'package:mbappat221_app/ecrans/lutteurs/ecran_fiche_lutteur.dart';
import 'package:mbappat221_app/modeles/classement.dart';
import 'package:mbappat221_app/modeles/gala.dart';
import 'package:mbappat221_app/modeles/page_resultats.dart';
import 'package:mbappat221_app/services/classement_api.dart';
import 'package:mbappat221_app/services/gala_api.dart';
import 'package:mbappat221_app/services/lutteur_api.dart';
import 'package:mbappat221_app/theme/couleurs.dart';
import 'package:mbappat221_app/widgets/avatar_photo.dart';
import 'package:mbappat221_app/widgets/carrousel.dart';

class EcranAccueil extends StatefulWidget {
  const EcranAccueil({
    super.key,
    required this.galaApi,
    required this.classementApi,
    required this.lutteurApi,
    this.surRecherche,
  });

  final GalaApi galaApi;
  final ClassementApi classementApi;
  final LutteurApi lutteurApi;   // pour ouvrir la fiche d'un leader

  /// Appelée par la loupe : ouvre la recherche générale (null = pas de loupe).
  /// L'accueil ne connaît pas l'écran de recherche : c'est EcranPrincipal qui décide quoi ouvrir
  /// (≈ passer un Runnable en Java, plutôt qu'une dépendance de plus).
  final VoidCallback? surRecherche;

  @override
  State<EcranAccueil> createState() => _EcranAccueilState();
}

class _EcranAccueilState extends State<EcranAccueil> {
  /// Les prochains galas, demandés UNE fois et partagés par la vitrine (compte à rebours sur le
  /// premier) et le carrousel « Galas à venir ».
  late final Future<PageResultats<Gala>> _prochainGala;

  /// Combien de galas à venir dans le carrousel de l'accueil (la suite est dans l'onglet Galas).
  static const nombreGalasAccueil = 5;

  @override
  void initState() {
    super.initState();
    // taille: 5 : seulement les 5 prochains (réponse légère sur mobile), pas toute la saison.
    _prochainGala = widget.galaApi.galasAVenir(taille: nombreGalasAccueil);
  }

  @override
  Widget build(BuildContext context) {
    final surRecherche = widget.surRecherche;
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 64,
        // Le logo à GAUCHE, à la place du titre texte. Image.asset lit une image EMBARQUÉE dans
        // l'application (déclarée dans pubspec.yaml, section assets), comme une ressource de src/main/resources.
        title: Image.asset(
          'assets/images/logo_mbappat221.png',
          height: 46,
          semanticLabel: 'Mbappat 221',   // lu à voix haute par les lecteurs d'écran (accessibilité)
        ),
        // « actions » : la zone tout à DROITE de la barre (une liste de widgets, souvent des icônes).
        // La loupe y est posée. Pas de fonction de recherche fournie (null) : pas de loupe.
        actions: [
          if (surRecherche != null)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: IconButton(
                tooltip: 'Rechercher',
                icon: const Icon(Icons.search, size: 28),
                onPressed: surRecherche,
              ),
            ),
        ],
      ),
      // ListView avec padding : tout le contenu défile si l'écran est trop petit.
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _Vitrine(prochainGala: _prochainGala),
          const SizedBox(height: 24),
          // Le titre « Galas à venir » est dans le carrousel (avec le compteur et les flèches).
          _ProchainGala(chargement: _prochainGala, galaApi: widget.galaApi, lutteurApi: widget.lutteurApi),
          const SizedBox(height: 24),
          const _TitreSection('Leaders de la saison'),
          const SizedBox(height: 8),
          _LeadersSaison(classementApi: widget.classementApi, lutteurApi: widget.lutteurApi),
        ],
      ),
    );
  }
}

/// La vitrine en haut de l'accueil : la photo des lutteurs, le titre, une phrase qui change toutes les
/// 3,5 secondes, et un compte à rebours jusqu'au prochain gala.
class _Vitrine extends StatefulWidget {
  const _Vitrine({required this.prochainGala});

  final Future<PageResultats<Gala>> prochainGala;

  /// Ce que l'on trouve dans l'application, présenté une phrase après l'autre.
  static const phrases = [
    'Le calendrier de tous les galas',
    'Les résultats de chaque finale',
    'Le classement de chaque catégorie',
    'Les fiches et palmarès des lutteurs',
    'Cantatrices, griots et Tv Tv',
  ];

  @override
  State<_Vitrine> createState() => _VitrineState();
}

class _VitrineState extends State<_Vitrine> {
  int _phrase = 0;
  Timer? _minuterie;

  @override
  void initState() {
    super.initState();
    // Toutes les 3,5 s : phrase suivante ; « % » revient à 0 après la dernière (comme en Java).
    _minuterie = Timer.periodic(const Duration(milliseconds: 3500), (_) {
      setState(() => _phrase = (_phrase + 1) % _Vitrine.phrases.length);
    });
  }

  @override
  void dispose() {
    _minuterie?.cancel();   // indispensable : sinon le Timer continuerait après la fermeture de l'écran
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // ClipRRect : découpe ses enfants (photo comprise) en coins arrondis.
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: SizedBox(
        height: 230,
        child: Stack(
          fit: StackFit.expand,
          children: [
            // La photo des lutteurs, déjà embarquée pour la présentation.
            Image.asset('assets/images/presentation/accueil.jpg',
                fit: BoxFit.cover, alignment: const Alignment(0, -0.35)),
            // Dégradé : la photo reste visible en haut, le bas devient noir pour le texte.
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0x26000000), Color(0x99000000), Color(0xF2000000)],
                  stops: [0, 0.45, 1],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _CompteARebours(prochainGala: widget.prochainGala),
                  const Spacer(),   // pousse le texte en bas
                  const Text('La lutte simple sénégalaise',
                      style: TextStyle(
                          color: Couleurs.blanc, fontSize: 24, fontWeight: FontWeight.w900, height: 1.15)),
                  const SizedBox(height: 8),
                  // AnimatedSwitcher : quand son enfant change (clé différente), l'ancien s'efface
                  // pendant que le nouveau apparaît (fondu + léger glissement vers le haut).
                  SizedBox(
                    height: 22,
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 450),
                      transitionBuilder: (enfant, animation) => FadeTransition(
                        opacity: animation,
                        child: SlideTransition(
                          position: Tween(begin: const Offset(0, 0.4), end: Offset.zero).animate(animation),
                          child: enfant,
                        ),
                      ),
                      // ValueKey : dit à Flutter que c'est un NOUVEAU widget (sinon pas d'animation).
                      child: Row(
                        key: ValueKey(_phrase),
                        children: [
                          Container(width: 4, height: 16, color: Couleurs.or),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(_Vitrine.phrases[_phrase],
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                    color: Couleurs.blanc, fontSize: 15, fontWeight: FontWeight.w600)),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Les petits traits : quelle phrase est affichée (comme sur la présentation).
                  Row(
                    children: [
                      for (var i = 0; i < _Vitrine.phrases.length; i++)
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          margin: const EdgeInsets.only(right: 4),
                          width: i == _phrase ? 18 : 6,
                          height: 4,
                          decoration: BoxDecoration(
                            color: i == _phrase ? Couleurs.or : const Color(0x66FFFFFF),
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// La pastille or en haut de la vitrine : « J-12 · Prochain gala », « Gala en cours »...
/// Rien tant que le gala n'est pas chargé, ni s'il est déjà terminé.
class _CompteARebours extends StatelessWidget {
  const _CompteARebours({required this.prochainGala});

  final Future<PageResultats<Gala>> prochainGala;

  /// Le texte selon la date du jour (null = pas de pastille).
  static String? texte(Gala gala, DateTime maintenant) {
    final aujourdhui = DateUtils.dateOnly(maintenant);
    final debut = DateUtils.dateOnly(gala.dateDebut);
    final fin = DateUtils.dateOnly(gala.dateFin);
    if (aujourdhui.isAfter(fin)) {
      return null;
    }
    if (!aujourdhui.isBefore(debut)) {
      return 'Gala en cours';
    }
    // difference : une Duration (≈ ChronoUnit.DAYS.between en Java).
    final jours = debut.difference(aujourdhui).inDays;
    return jours == 1 ? 'Demain · Prochain gala' : 'J-$jours · Prochain gala';
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<PageResultats<Gala>>(
      future: prochainGala,
      builder: (context, etat) {
        // Le compte à rebours vise le premier gala ANNONCÉ : pas un gala reporté ou annulé.
        final galas = (etat.data?.contenu ?? const <Gala>[]).where((g) => g.statut == StatutGala.annonce);
        final libelle = galas.isEmpty ? null : texte(galas.first, DateTime.now());
        if (libelle == null) {
          return const SizedBox(height: 30);   // garde la même hauteur : la vitrine ne « saute » pas
        }
        return Container(
          height: 30,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(color: Couleurs.or, borderRadius: BorderRadius.circular(15)),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.local_fire_department, size: 16, color: Couleurs.noir),
              const SizedBox(width: 6),
              Text(libelle,
                  style: const TextStyle(color: Couleurs.noir, fontSize: 13, fontWeight: FontWeight.w800)),
            ],
          ),
        );
      },
    );
  }
}

/// Un titre de section (« Prochain gala », « Classement de la saison »...).
class _TitreSection extends StatelessWidget {
  // Paramètre POSITIONNEL (sans accolades) : on écrit _TitreSection('Prochain gala'),
  // exactement comme un constructeur Java classique.
  const _TitreSection(this.texte);

  final String texte;

  @override
  Widget build(BuildContext context) {
    return Text(texte,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800));
  }
}

/// Une carte blanche avec une icône dorée, un titre et un texte.
class _CarteRubrique extends StatelessWidget {
  const _CarteRubrique({required this.icone, required this.titre, required this.texte});

  final IconData icone;
  final String titre;
  final String texte;

  @override
  Widget build(BuildContext context) {
    final textes = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Couleurs.blanc,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Couleurs.bordure),
      ),
      // Row : aligne ses enfants horizontalement (Column le fait verticalement).
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: Couleurs.or,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icone, color: Couleurs.noir),
          ),
          const SizedBox(width: 16),
          // Expanded : le texte prend toute la largeur restante et passe à la ligne
          // au lieu de déborder de l'écran.
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(titre, style: textes.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                Text(texte, style: textes.bodySmall?.copyWith(color: Couleurs.grisTexte)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Les prochains galas annoncés (GET /api/galas/a-venir), dans un carrousel : un à la fois,
/// flèches et glisser du doigt. Plus tard, la même place (et le même Carrousel) accueillera l'actualité.
/// Le chargement est fait par l'accueil et partagé avec la vitrine : ce widget n'appelle pas l'API.
class _ProchainGala extends StatelessWidget {
  const _ProchainGala({required this.chargement, required this.galaApi, required this.lutteurApi});

  final Future<PageResultats<Gala>> chargement;
  final GalaApi galaApi;          // adresse de l'affiche, fiche du gala
  final LutteurApi lutteurApi;   // transmis à la fiche du gala (fiches des finalistes)

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<PageResultats<Gala>>(
      future: chargement,
      builder: (context, etat) {
        if (etat.connectionState != ConnectionState.done) {
          return const _AvecTitre(Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: CircularProgressIndicator()),
          ));
        }
        if (etat.hasError) {
          return const _AvecTitre(_CarteRubrique(
            icone: Icons.wifi_off,
            titre: 'Calendrier indisponible',
            texte: 'Impossible de charger les prochains galas. Vérifie ta connexion.',
          ));
        }
        final galas = etat.requireData.contenu;
        if (galas.isEmpty) {
          return const _AvecTitre(_CarteRubrique(
            icone: Icons.event_busy,
            titre: 'Aucun gala annoncé pour le moment',
            texte: 'Les prochains galas apparaîtront ici dès leur annonce.',
          ));
        }
        // Carrousel<Gala> : le même carrousel servira à l'actualité (Carrousel<Actualite>).
        // Chaque gala réutilise la carte de l'onglet Galas : même rendu, même appui → fiche.
        return Carrousel<Gala>(
          titre: 'Galas à venir',
          nomElement: 'gala',
          elements: galas,
          construire: (context, gala) => CarteGala(
            gala: gala,
            urlAffiche: galaApi.urlFichier(gala.afficheUrl),
            surAppui: () => EcranFicheGala.ouvrir(context, gala: gala, galaApi: galaApi, lutteurApi: lutteurApi),
          ),
        );
      },
    );
  }
}

/// Le premier de chaque catégorie (podium de la saison). Un appui ouvre la fiche du lutteur.
class _LeadersSaison extends StatefulWidget {
  const _LeadersSaison({required this.classementApi, required this.lutteurApi});

  final ClassementApi classementApi;
  final LutteurApi lutteurApi;

  @override
  State<_LeadersSaison> createState() => _LeadersSaisonState();
}

class _LeadersSaisonState extends State<_LeadersSaison> {
  late Future<Podium> _chargement;

  @override
  void initState() {
    super.initState();
    _chargement = widget.classementApi.podium();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Podium>(
      future: _chargement,
      builder: (context, etat) {
        if (etat.connectionState != ConnectionState.done) {
          return const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: CircularProgressIndicator()),
          );
        }
        // Seulement les catégories qui ont déjà un leader (au moins une finale disputée).
        final avecLeader = etat.hasError
            ? const <Classement>[]
            : etat.requireData.categories.where((c) => c.leader != null).toList();
        if (avecLeader.isEmpty) {
          return const _CarteRubrique(
            icone: Icons.emoji_events,
            titre: 'Le podium par catégorie',
            texte: 'Les meilleurs lutteurs de la saison apparaîtront ici dès les premières finales.',
          );
        }
        // Material (et non Container) : les ListTile cliquables dessinent leur effet au toucher
        // sur le Material le plus proche. Avec un Container coloré, cet effet serait caché dessous.
        return Material(
          color: Couleurs.blanc,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: Couleurs.bordure),
          ),
          clipBehavior: Clip.antiAlias,   // l'effet reste à l'intérieur des coins arrondis
          child: Column(
            children: [
              for (var i = 0; i < avecLeader.length; i++) ...[
                if (i > 0) const Divider(height: 1, color: Couleurs.bordure),
                _LigneLeader(
                  categorie: avecLeader[i].categorieNom,
                  leader: avecLeader[i].leader!,
                  urlPhoto: widget.lutteurApi.urlFichier(avecLeader[i].leader!.photoUrl),
                  surAppui: () => EcranFicheLutteur.ouvrir(
                    context,
                    lutteurId: avecLeader[i].leader!.lutteurId,
                    titre: avecLeader[i].leader!.nomAffiche,
                    lutteurApi: widget.lutteurApi,
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _LigneLeader extends StatelessWidget {
  const _LigneLeader({required this.categorie, required this.leader, required this.urlPhoto, required this.surAppui});

  final String categorie;
  final LigneClassement leader;
  final String? urlPhoto;   // adresse complète, ou null : l'initiale
  final VoidCallback surAppui;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: surAppui,
      // La photo du leader, avec une petite coupe dorée en bas à droite.
      leading: SizedBox(
        width: 46,
        height: 46,
        child: Stack(
          children: [
            AvatarPhoto(nom: leader.nomAffiche, url: urlPhoto, rayon: 22),
            const Positioned(
              right: 0,
              bottom: 0,
              child: CircleAvatar(
                radius: 10,
                backgroundColor: Couleurs.or,
                child: Icon(Icons.emoji_events, size: 13, color: Couleurs.noir),
              ),
            ),
          ],
        ),
      ),
      title: Text(leader.nomAffiche, style: const TextStyle(fontWeight: FontWeight.w800)),
      subtitle: Text(categorie),
      trailing: Text('${leader.points} pts',
          style: const TextStyle(fontWeight: FontWeight.w900, color: Couleurs.orTexte)),
    );
  }
}

/// Le titre « Galas à venir » au-dessus d'un contenu (chargement, erreur, aucun gala).
/// Quand il y a des galas, c'est le Carrousel qui affiche le titre.
class _AvecTitre extends StatelessWidget {
  const _AvecTitre(this.contenu);

  final Widget contenu;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [const _TitreSection('Galas à venir'), const SizedBox(height: 8), contenu],
    );
  }
}
