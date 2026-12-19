// Fichier : test/widget_test.dart
// Tests de l'application entière : navigation, accueil, galas (liste et fiche), lutteurs.
//
// Repères Java : testWidgets ≈ @Test, expect(x, matcher) ≈ assertThat(x, matcher),
// group(...) ≈ une classe de test @Nested. Les « factices » (test/factices.dart) ≈ des @Mock.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mbappat221_app/app.dart';
import 'package:mbappat221_app/ecrans/accueil/ecran_accueil.dart';
import 'package:mbappat221_app/ecrans/classement/ecran_classement.dart';
import 'package:mbappat221_app/ecrans/galas/ecran_fiche_gala.dart';
import 'package:mbappat221_app/ecrans/galas/ecran_galas.dart';
import 'package:mbappat221_app/ecrans/lutteurs/ecran_fiche_lutteur.dart';
import 'package:mbappat221_app/ecrans/lutteurs/ecran_lutteurs.dart';
import 'package:mbappat221_app/ecrans/plus/ecran_a_propos.dart';
import 'package:mbappat221_app/ecrans/presentation/ecran_presentation.dart';
import 'package:mbappat221_app/ecrans/recherche/ecran_recherche.dart';
import 'package:mbappat221_app/ecrans/plus/ecran_animateurs.dart';
import 'package:mbappat221_app/ecrans/plus/ecran_contact.dart';
import 'package:mbappat221_app/ecrans/plus/ecran_profil_animateur.dart';
import 'package:mbappat221_app/modeles/animateur.dart';
import 'package:mbappat221_app/modeles/categorie.dart';
import 'package:mbappat221_app/modeles/classement.dart';
import 'package:mbappat221_app/modeles/contact.dart';
import 'package:mbappat221_app/modeles/fiche_lutteur.dart';
import 'package:mbappat221_app/modeles/gala.dart';
import 'package:mbappat221_app/modeles/lutteur.dart';
import 'package:mbappat221_app/modeles/resultats_gala.dart';
import 'package:mbappat221_app/services/client_api.dart';

import 'factices.dart';

final _galaDeThies = Gala(
  id: 1,
  nom: 'Grand gala de Thiès',
  dateDebut: DateTime(2026, 11, 21),
  dateFin: DateTime(2026, 11, 21),
  lieu: 'Stade Lat Dior',
  region: 'Thiès',
  statut: StatutGala.annonce,
  mise: '1 500 000 FCFA',
  organisateur: 'Écurie Fass',
  animateurs: const [
    AnimateurResume(id: 3, nom: 'Ndèye Fatou', surnom: 'La Diva', role: RoleAnimateur.cantatrice),
  ],
  drapeaux: const [
    DrapeauCalendrier(categorieNom: 'Poids lourds', categorieOrdre: 1, montantAnnonce: 1000000),
  ],
);

final _galaAnnule = Gala(
  id: 2,
  nom: 'Gala de Fatick',
  dateDebut: DateTime(2026, 11, 28),
  dateFin: DateTime(2026, 11, 28),
  lieu: 'Arène de Fatick',
  region: 'Fatick',
  statut: StatutGala.annule,
  mise: '10 bœufs',
);

/// Un gala terminé : la finale des Poids Lourds est saisie, pas celle des Poids Légers.
final _galaTermine = Gala(
  id: 5,
  nom: 'Gala de Mbour',
  dateDebut: DateTime(2026, 11, 14),
  dateFin: DateTime(2026, 11, 15),
  lieu: 'Arène de Mbour',
  region: 'Thiès',
  statut: StatutGala.termine,
  mise: '2 000 000 FCFA',
  drapeaux: const [
    DrapeauCalendrier(categorieNom: 'Poids Légers', categorieOrdre: 3),
    DrapeauCalendrier(categorieNom: 'Poids Lourds', categorieOrdre: 4),
  ],
);

const _resultatsMbour = ResultatsGala(
  pointsVainqueur: 30,
  pointsPerdant: 12,
  categories: [
    CategorieGala(drapeau: DrapeauCalendrier(categorieNom: 'Poids Légers', categorieOrdre: 3)),
    CategorieGala(
      drapeau: DrapeauCalendrier(categorieNom: 'Poids Lourds', categorieOrdre: 4),
      finale: ResultatFinale(
        vainqueur: Finaliste(id: 2, nom: 'Moussa Ndiaye', surnom: 'Lion de Fimela'),
        gainVainqueur: '700 000 FCFA + 1 cheval',
        perdant: Finaliste(id: 1, nom: 'Modou Sarr'),
        gainPerdant: '—',
      ),
    ),
  ],
);

const _lutteurs = [
  LutteurListe(id: 1, nom: 'Modou Sarr', categorieId: 1, categorieNom: 'Poids Lourds',
      ecurieNom: 'Écurie Fass'),
  LutteurListe(id: 2, nom: 'Moussa Ndiaye', surnom: 'Lion de Fimela', categorieId: 2,
      categorieNom: 'Poids Légers'),
];

final _ficheLion = FicheLutteur(
  lutteur: const LutteurDetail(id: 2, nom: 'Moussa Ndiaye', surnom: 'Lion de Fimela',
      categorieNom: 'Poids Légers', retraite: false, region: 'Fatick'),
  photos: const [],
  saisonLibelle: '2026-2027',
  bilan: const BilanSaison(finalesDisputees: 2, victoires: 1, defaites: 1, points: 8,
      totalGagne: 150000, lotsRecus: ['1 bœuf']),
  historique: [
    FinaleHistorique(finaleId: 9, galaNom: 'LAMB CENTRE VILLE', categorieNom: 'Poids Légers',
        victoire: true, adversaire: 'Olympique', points: 5, date: DateTime(2027, 1, 10),
        gainRecu: '150 000 FCFA'),
  ],
);

const _categories = [
  Categorie(id: 1, nom: 'Poids Lourds', ordre: 1),
  Categorie(id: 2, nom: 'Poids Légers', ordre: 2),
];

LigneClassement _ligne(int rang, int id, String nom, int points) => LigneClassement(
    rang: rang, lutteurId: id, nom: nom, points: points, victoires: 2, defaites: 1,
    finales: 3, totalGagne: 300000);

final _classementLourds = Classement(
  categorieId: 1,
  categorieNom: 'Poids Lourds',
  saisonLibelle: '2026-2027',
  lignes: [
    _ligne(1, 11, 'Bombardier Junior', 15),
    _ligne(2, 12, 'Tonnerre de Joal', 10),
    _ligne(3, 13, 'Petit Lion', 8),
    _ligne(4, 14, 'Roc de Sine', 5),
  ],
);

final _ficheRoc = FicheLutteur(
  lutteur: const LutteurDetail(id: 14, nom: 'Roc de Sine', categorieNom: 'Poids Lourds', retraite: false),
  photos: const [],
  saisonLibelle: '2026-2027',
  bilan: const BilanSaison(finalesDisputees: 3, victoires: 2, defaites: 1, points: 5, totalGagne: 300000),
  historique: const [],
);

const _diva = AnimateurDetail(id: 3, nom: 'Ndèye Fatou', surnom: 'La Diva', role: RoleAnimateur.cantatrice,
    region: 'Fatick', telephone: '+221 77 123 45 67', biographie: 'Voix des arènes du Sine.');
const _griot = AnimateurDetail(id: 4, nom: 'Mor Ngom', role: RoleAnimateur.griot);   // pas de téléphone
const _tvTv = AnimateurDetail(id: 5, nom: 'Lamb Simple TV', role: RoleAnimateur.tv, region: 'Dakar',
    youtubeUrl: 'https://www.youtube.com/@LambSimpleTV');

final _profils = {
  3: ProfilAnimateur(animateur: _diva, galas: [
    GalaAnime(id: 1, nom: 'LAMB CENTRE VILLE', dateDebut: DateTime(2027, 1, 8), dateFin: DateTime(2027, 1, 11),
        lieu: 'Fimela', region: 'Fatick', statut: StatutGala.annonce),
  ]),
  4: const ProfilAnimateur(animateur: _griot, galas: []),
  5: const ProfilAnimateur(animateur: _tvTv, galas: []),
};

/// Trouve un libellé DANS la barre d'onglets uniquement.
Finder ongletNomme(String libelle) =>
    find.descendant(of: find.byType(NavigationBar), matching: find.text(libelle));

/// Trouve un texte à l'intérieur d'un écran précis (le même gala apparaît sur l'accueil ET dans la liste).
Finder texteDans(Type ecran, String texte) =>
    find.descendant(of: find.byType(ecran), matching: find.text(texte));

/// Lit l'onglet actuellement sélectionné dans la barre.
int ongletActif(WidgetTester tester) =>
    tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex;

/// Un écran de test très haut : toute la fiche est visible sans défiler.
void ecranHaut(WidgetTester tester) {
  tester.view.physicalSize = const Size(800, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);   // remet la taille normale après le test (≈ @AfterEach)
}

void main() {
  group('Navigation principale', () {
    testWidgets('affiche les 5 onglets et démarre sur Accueil', (tester) async {
      await tester.pumpWidget(Mbappat221App(services: servicesFactices()));

      for (final libelle in ['Accueil', 'Galas', 'Lutteurs', 'Classement', 'Plus']) {
        expect(ongletNomme(libelle), findsOneWidget);
      }
      expect(ongletActif(tester), 0);
      expect(find.text('La lutte simple sénégalaise'), findsOneWidget);
    });

    testWidgets('un appui sur un onglet change l\'écran affiché', (tester) async {
      await tester.pumpWidget(Mbappat221App(services: servicesFactices()));

      await tester.tap(ongletNomme('Galas'));
      await tester.pumpAndSettle();   // attend la fin des animations
      expect(ongletActif(tester), 1);

      await tester.tap(ongletNomme('Classement'));
      await tester.pumpAndSettle();
      expect(ongletActif(tester), 3);
    });

    testWidgets('les 5 onglets ont la même barre : logo à gauche, loupe à droite', (tester) async {
      await tester.pumpWidget(Mbappat221App(services: servicesFactices()));
      await tester.pumpAndSettle();

      for (final libelle in ['Accueil', 'Galas', 'Lutteurs', 'Classement', 'Plus']) {
        await tester.tap(ongletNomme(libelle));
        await tester.pumpAndSettle();
        // Seul l'onglet visible compte : les finders ignorent les écrans cachés de l'IndexedStack.
        expect(find.image(const AssetImage('assets/images/logo_mbappat221.png')), findsOneWidget,
            reason: 'logo sur $libelle');
        expect(find.byTooltip('Rechercher'), findsOneWidget, reason: 'loupe sur $libelle');
        expect(tester.widget<AppBar>(find.byType(AppBar)).centerTitle, isFalse, reason: 'logo à gauche sur $libelle');
      }
    });

    testWidgets('la loupe d\'un autre onglet que l\'accueil ouvre aussi la recherche', (tester) async {
      await tester.pumpWidget(Mbappat221App(services: servicesFactices()));
      await tester.tap(ongletNomme('Classement'));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Rechercher'));
      await tester.pumpAndSettle();

      expect(find.byType(EcranRecherche), findsOneWidget);
    });

    testWidgets('Plus → Nous contacter : raisons, numéros et e-mail ; réseaux vides masqués', (tester) async {
      ecranHaut(tester);
      await tester.pumpWidget(Mbappat221App(
        services: servicesFactices(
          contact: const Contact(
            telephones: ['77 762 45 32', '78 472 27 64'],
            whatsapp: '77 762 45 32',
            email: 'contact@exemple.sn',
          ),
        ),
      ));

      await tester.tap(ongletNomme('Plus'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Nous contacter'));
      await tester.pumpAndSettle();

      expect(find.byType(EcranContact), findsOneWidget);
      expect(texteDans(EcranContact, 'Écrire sur WhatsApp'), findsOneWidget);
      expect(texteDans(EcranContact, 'Annoncer un gala'), findsOneWidget);
      expect(texteDans(EcranContact, 'Signaler une erreur'), findsOneWidget);
      expect(texteDans(EcranContact, '77 762 45 32'), findsOneWidget);
      expect(texteDans(EcranContact, '78 472 27 64'), findsOneWidget);
      expect(texteDans(EcranContact, 'contact@exemple.sn'), findsOneWidget);
      expect(texteDans(EcranContact, 'Suivez-nous'), findsNothing);   // aucun réseau renseigné
    });
  });

  group('Accueil', () {
    testWidgets('galas à venir : un à la fois, la flèche passe au suivant', (tester) async {
      await tester.pumpWidget(
          Mbappat221App(services: servicesFactices(galas: [_galaDeThies, _galaAnnule])));
      await tester.pumpAndSettle();

      expect(texteDans(EcranAccueil, 'Galas à venir'), findsOneWidget);
      expect(texteDans(EcranAccueil, '1 / 2'), findsOneWidget);
      expect(texteDans(EcranAccueil, 'Grand gala de Thiès'), findsOneWidget);
      expect(texteDans(EcranAccueil, 'Gala de Fatick'), findsNothing);   // un seul gala à la fois

      await tester.tap(find.byTooltip('Gala suivant'));
      await tester.pumpAndSettle();

      expect(texteDans(EcranAccueil, '2 / 2'), findsOneWidget);
      expect(texteDans(EcranAccueil, 'Gala de Fatick'), findsOneWidget);
      expect(texteDans(EcranAccueil, 'Grand gala de Thiès'), findsNothing);
    });

    testWidgets('sans gala annoncé : message', (tester) async {
      await tester.pumpWidget(Mbappat221App(services: servicesFactices()));
      await tester.pumpAndSettle();

      expect(texteDans(EcranAccueil, 'Aucun gala annoncé pour le moment'), findsOneWidget);
    });

    testWidgets('vitrine : compte à rebours jusqu\'au prochain gala, et la phrase change', (tester) async {
      // Un gala dans 10 jours, quelle que soit la date du jour du test.
      final debut = DateUtils.dateOnly(DateTime.now()).add(const Duration(days: 10));
      final galaProche = Gala(
        id: 9,
        nom: 'Gala de Joal',
        dateDebut: debut,
        dateFin: debut.add(const Duration(days: 1)),
        lieu: 'Arène de Joal',
        region: 'Thiès',
        statut: StatutGala.annonce,
        mise: '500 000 FCFA',
      );
      await tester.pumpWidget(Mbappat221App(services: servicesFactices(galas: [galaProche])));
      await tester.pumpAndSettle();

      expect(texteDans(EcranAccueil, 'J-10 · Prochain gala'), findsOneWidget);
      expect(texteDans(EcranAccueil, 'Le calendrier de tous les galas'), findsOneWidget);

      // 3,5 s plus tard (temps simulé) : la phrase suivante.
      await tester.pump(const Duration(milliseconds: 3500));
      await tester.pumpAndSettle();
      expect(texteDans(EcranAccueil, 'Les résultats de chaque finale'), findsOneWidget);
      expect(texteDans(EcranAccueil, 'Le calendrier de tous les galas'), findsNothing);
    });
  });

  group('Onglet Galas', () {
    testWidgets('affiche les galas reçus, avec l\'étiquette des galas annulés', (tester) async {
      await tester.pumpWidget(
          Mbappat221App(services: servicesFactices(galas: [_galaDeThies, _galaAnnule])));

      await tester.tap(ongletNomme('Galas'));
      await tester.pumpAndSettle();

      expect(texteDans(EcranGalas, 'Grand gala de Thiès'), findsOneWidget);
      expect(texteDans(EcranGalas, 'Samedi 21 novembre 2026'), findsOneWidget);
      expect(texteDans(EcranGalas, 'Stade Lat Dior · Thiès'), findsOneWidget);
      expect(texteDans(EcranGalas, 'Poids lourds'), findsOneWidget);
      expect(texteDans(EcranGalas, 'Gala de Fatick'), findsOneWidget);
      expect(texteDans(EcranGalas, 'ANNULÉ'), findsOneWidget);
    });

    testWidgets('liste vide : message « Aucun gala »', (tester) async {
      await tester.pumpWidget(Mbappat221App(services: servicesFactices()));

      await tester.tap(ongletNomme('Galas'));
      await tester.pumpAndSettle();

      expect(texteDans(EcranGalas, 'Aucun gala annoncé pour le moment'), findsOneWidget);
    });

    testWidgets('serveur injoignable : message et bouton Réessayer', (tester) async {
      await tester.pumpWidget(Mbappat221App(
          services: servicesFactices(erreurGalas: const ApiException('Impossible de joindre le serveur.'))));

      await tester.tap(ongletNomme('Galas'));
      await tester.pumpAndSettle();

      expect(texteDans(EcranGalas, 'Impossible de joindre le serveur.'), findsOneWidget);
      expect(texteDans(EcranGalas, 'Réessayer'), findsOneWidget);
    });
  });

  group('Fiche d\'un gala', () {
    testWidgets('un appui sur la carte ouvre la fiche ; la flèche retour la ferme', (tester) async {
      ecranHaut(tester);
      await tester.pumpWidget(Mbappat221App(services: servicesFactices(galas: [_galaDeThies])));
      await tester.tap(ongletNomme('Galas'));
      await tester.pumpAndSettle();

      await tester.tap(texteDans(EcranGalas, 'Grand gala de Thiès'));
      await tester.pumpAndSettle();   // attend la fin de l'animation d'ouverture

      expect(find.byType(EcranFicheGala), findsOneWidget);
      expect(texteDans(EcranFicheGala, 'Organisé par Écurie Fass'), findsOneWidget);
      expect(texteDans(EcranFicheGala, 'Mise : 1 500 000 FCFA'), findsOneWidget);
      expect(texteDans(EcranFicheGala, 'Catégories (1)'), findsOneWidget);
      expect(texteDans(EcranFicheGala, 'Poids lourds'), findsOneWidget);
      expect(texteDans(EcranFicheGala, 'Date à préciser'), findsOneWidget);
      expect(texteDans(EcranFicheGala, '1 000 000 FCFA'), findsOneWidget);
      expect(texteDans(EcranFicheGala, 'Ndèye Fatou « La Diva »'), findsOneWidget);
      expect(texteDans(EcranFicheGala, 'Cantatrice'), findsOneWidget);

      await tester.pageBack();        // appuie sur la flèche retour (≈ Navigator.pop)
      await tester.pumpAndSettle();
      expect(find.byType(EcranFicheGala), findsNothing);
    });

    testWidgets('le prochain gala de l\'accueil ouvre aussi la fiche', (tester) async {
      ecranHaut(tester);
      await tester.pumpWidget(Mbappat221App(services: servicesFactices(galas: [_galaDeThies])));
      await tester.pumpAndSettle();

      await tester.tap(texteDans(EcranAccueil, 'Grand gala de Thiès'));
      await tester.pumpAndSettle();
      expect(find.byType(EcranFicheGala), findsOneWidget);

      // La flèche retour (en haut à gauche) ramène à l'accueil.
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.byType(EcranFicheGala), findsNothing);
      expect(ongletActif(tester), 0);
    });
  });

  group('Onglet Lutteurs', () {
    Future<void> ouvrirLutteurs(WidgetTester tester) async {
      await tester.pumpWidget(
          Mbappat221App(services: servicesFactices(
              lutteurs: _lutteurs, fiches: {2: _ficheLion}, categories: _categories)));
      await tester.tap(ongletNomme('Lutteurs'));
      await tester.pumpAndSettle();
    }

    testWidgets('liste les lutteurs : surnom en gros, catégorie et écurie', (tester) async {
      await ouvrirLutteurs(tester);

      expect(texteDans(EcranLutteurs, '2 lutteurs'), findsOneWidget);
      expect(texteDans(EcranLutteurs, 'Modou Sarr'), findsOneWidget);
      expect(texteDans(EcranLutteurs, 'Poids Lourds · Écurie Fass'), findsOneWidget);
      expect(texteDans(EcranLutteurs, 'Lion de Fimela'), findsOneWidget);   // surnom
      expect(texteDans(EcranLutteurs, 'Moussa Ndiaye'), findsOneWidget);    // vrai nom en dessous
      expect(texteDans(EcranLutteurs, 'Poids Légers · Sans écurie'), findsOneWidget);
    });

    testWidgets('la recherche trouve aussi par écurie (après 400 ms sans frappe)', (tester) async {
      await ouvrirLutteurs(tester);

      await tester.enterText(
          find.descendant(of: find.byType(EcranLutteurs), matching: find.byType(TextField)), 'fass');
      await tester.pump(const Duration(milliseconds: 450));   // la minuterie de 400 ms se déclenche
      await tester.pumpAndSettle();

      expect(texteDans(EcranLutteurs, '1 lutteur'), findsOneWidget);
      expect(texteDans(EcranLutteurs, 'Modou Sarr'), findsOneWidget);
      expect(texteDans(EcranLutteurs, 'Lion de Fimela'), findsNothing);
    });

    testWidgets('le filtre par catégorie', (tester) async {
      await ouvrirLutteurs(tester);

      await tester.tap(texteDans(EcranLutteurs, 'Poids Légers'));   // la pastille du filtre
      await tester.pumpAndSettle();

      expect(texteDans(EcranLutteurs, '1 lutteur'), findsOneWidget);
      expect(texteDans(EcranLutteurs, 'Lion de Fimela'), findsOneWidget);
      expect(texteDans(EcranLutteurs, 'Modou Sarr'), findsNothing);
    });

    testWidgets('un appui sur un lutteur ouvre sa fiche : bilan et finales', (tester) async {
      ecranHaut(tester);
      await ouvrirLutteurs(tester);

      await tester.tap(texteDans(EcranLutteurs, 'Lion de Fimela'));
      await tester.pumpAndSettle();

      expect(find.byType(EcranFicheLutteur), findsOneWidget);
      expect(texteDans(EcranFicheLutteur, 'Saison 2026-2027'), findsOneWidget);
      expect(texteDans(EcranFicheLutteur, '8'), findsOneWidget);              // points
      expect(texteDans(EcranFicheLutteur, 'Finales disputées'), findsOneWidget);
      expect(texteDans(EcranFicheLutteur, '150 000 FCFA'), findsNothing);    // l'argent gagné n'est plus affiché
      expect(texteDans(EcranFicheLutteur, 'Finale remportée'), findsOneWidget); // 1 : au singulier
      expect(texteDans(EcranFicheLutteur, 'Finale perdue'), findsOneWidget);
      expect(texteDans(EcranFicheLutteur, '1 bœuf'), findsNothing);          // ni les lots reçus
      expect(texteDans(EcranFicheLutteur, 'Finale remportée contre Olympique'), findsOneWidget);
      expect(texteDans(EcranFicheLutteur, '+5 pts'), findsOneWidget);

      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.byType(EcranFicheLutteur), findsNothing);
    });
  });

  group('Onglet Classement', () {
    Future<void> ouvrirClassement(WidgetTester tester) async {
      ecranHaut(tester);
      await tester.pumpWidget(Mbappat221App(services: servicesFactices(
        categories: _categories,
        classements: {1: _classementLourds},
        fiches: {14: _ficheRoc},
      )));
      await tester.tap(ongletNomme('Classement'));
      await tester.pumpAndSettle();
    }

    testWidgets('la première catégorie : podium puis les suivants', (tester) async {
      await ouvrirClassement(tester);

      expect(texteDans(EcranClassement, 'Saison 2026-2027 · Poids Lourds'), findsOneWidget);
      expect(texteDans(EcranClassement, 'Bombardier Junior'), findsOneWidget);   // podium
      expect(texteDans(EcranClassement, '15 pts'), findsOneWidget);
      expect(texteDans(EcranClassement, 'Roc de Sine'), findsOneWidget);         // 4e place
      expect(texteDans(EcranClassement, '2 remportées · 1 perdue'), findsOneWidget);
    });

    testWidgets('une catégorie sans finale : message', (tester) async {
      await ouvrirClassement(tester);

      await tester.tap(texteDans(EcranClassement, 'Poids Légers'));
      await tester.pumpAndSettle();

      expect(texteDans(EcranClassement, 'Pas encore de classement'), findsOneWidget);
    });

    testWidgets('un appui sur un lutteur ouvre sa fiche', (tester) async {
      await ouvrirClassement(tester);

      await tester.tap(texteDans(EcranClassement, 'Roc de Sine'));
      await tester.pumpAndSettle();

      expect(find.byType(EcranFicheLutteur), findsOneWidget);
    });
  });

  testWidgets('Accueil : le leader de chaque catégorie', (tester) async {
    await tester.pumpWidget(Mbappat221App(services: servicesFactices(
      podium: Podium(saisonLibelle: '2026-2027', categories: [
        _classementLourds,
        const Classement(categorieId: 2, categorieNom: 'Poids Légers', saisonLibelle: '2026-2027',
            lignes: []),
      ]),
    )));
    await tester.pumpAndSettle();

    expect(texteDans(EcranAccueil, 'Leaders de la saison'), findsOneWidget);
    expect(texteDans(EcranAccueil, 'Bombardier Junior'), findsOneWidget);
    expect(texteDans(EcranAccueil, '15 pts'), findsOneWidget);
    expect(texteDans(EcranAccueil, 'Poids Légers'), findsNothing);   // pas encore de leader
  });

  group('Onglet Plus : animateurs et Tv Tv', () {
    Future<void> ouvrirAnimateurs(WidgetTester tester) async {
      ecranHaut(tester);
      await tester.pumpWidget(Mbappat221App(
          services: servicesFactices(animateurs: const [_diva, _griot, _tvTv], profils: _profils)));
      await tester.tap(ongletNomme('Plus'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Animateurs et Tv Tv'));
      await tester.pumpAndSettle();
    }

    testWidgets('la liste, puis le filtre Griots', (tester) async {
      await ouvrirAnimateurs(tester);

      expect(texteDans(EcranAnimateurs, 'La Diva'), findsOneWidget);
      expect(texteDans(EcranAnimateurs, 'Cantatrice · Fatick'), findsOneWidget);
      expect(texteDans(EcranAnimateurs, 'Mor Ngom'), findsOneWidget);

      await tester.tap(texteDans(EcranAnimateurs, 'Griots'));
      await tester.pumpAndSettle();

      expect(texteDans(EcranAnimateurs, 'La Diva'), findsNothing);
      expect(texteDans(EcranAnimateurs, 'Mor Ngom'), findsOneWidget);
    });

    testWidgets('profil avec accord : numéro, Appeler, WhatsApp et galas', (tester) async {
      await ouvrirAnimateurs(tester);

      await tester.tap(texteDans(EcranAnimateurs, 'La Diva'));
      await tester.pumpAndSettle();

      expect(find.byType(EcranProfilAnimateur), findsOneWidget);
      expect(texteDans(EcranProfilAnimateur, 'Réservation'), findsOneWidget);
      expect(texteDans(EcranProfilAnimateur, '77 123 45 67'), findsOneWidget);
      expect(texteDans(EcranProfilAnimateur, 'Appeler'), findsOneWidget);
      expect(texteDans(EcranProfilAnimateur, 'WhatsApp'), findsOneWidget);
      expect(texteDans(EcranProfilAnimateur, 'Voix des arènes du Sine.'), findsOneWidget);
      expect(texteDans(EcranProfilAnimateur, 'LAMB CENTRE VILLE'), findsOneWidget);
      expect(texteDans(EcranProfilAnimateur, 'À venir'), findsOneWidget);
    });

    testWidgets('profil sans accord : aucun numéro affiché', (tester) async {
      await ouvrirAnimateurs(tester);

      await tester.tap(texteDans(EcranAnimateurs, 'Mor Ngom'));
      await tester.pumpAndSettle();

      expect(texteDans(EcranProfilAnimateur, 'Réservation'), findsNothing);
      expect(texteDans(EcranProfilAnimateur, 'Appeler'), findsNothing);
      expect(texteDans(EcranProfilAnimateur, 'Aucun gala pour le moment.'), findsOneWidget);
    });

    testWidgets('Tv Tv : filtre, puis profil avec Voir la chaîne et S\'abonner', (tester) async {
      await ouvrirAnimateurs(tester);

      await tester.tap(texteDans(EcranAnimateurs, 'Tv Tv'));   // la pastille du filtre
      await tester.pumpAndSettle();
      expect(texteDans(EcranAnimateurs, 'La Diva'), findsNothing);
      expect(texteDans(EcranAnimateurs, 'Tv Tv · Dakar'), findsOneWidget);

      await tester.tap(texteDans(EcranAnimateurs, 'Lamb Simple TV'));
      await tester.pumpAndSettle();

      expect(texteDans(EcranProfilAnimateur, 'Chaîne YouTube'), findsOneWidget);
      expect(texteDans(EcranProfilAnimateur, 'Voir la chaîne'), findsOneWidget);
      expect(texteDans(EcranProfilAnimateur, 'S\'abonner'), findsOneWidget);
      expect(find.textContaining('Galas animés'), findsNothing);   // une Tv Tv n'anime pas les galas
    });
  });

  testWidgets('Plus : la page À propos', (tester) async {
    ecranHaut(tester);   // la page est longue : tout doit tenir à l'écran pour être trouvé
    await tester.pumpWidget(Mbappat221App(services: servicesFactices()));
    await tester.tap(ongletNomme('Plus'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('À propos de Mbappat 221'));
    await tester.pumpAndSettle();

    expect(find.byType(EcranAPropos), findsOneWidget);
    expect(texteDans(EcranAPropos, 'Les promoteurs'), findsOneWidget);
    expect(texteDans(EcranAPropos, 'La billetterie'), findsOneWidget);
    expect(texteDans(EcranAPropos, 'Version ${EcranAPropos.version}'), findsOneWidget);
  });

  group('Présentation (premier lancement)', () {
    testWidgets('3 pages avec Suivant, puis Commencer ouvre l\'accueil', (tester) async {
      var vue = false;
      await tester.pumpWidget(Mbappat221App(
        services: servicesFactices(),
        afficherPresentation: true,
        surPresentationVue: () => vue = true,
      ));

      expect(find.text('Bienvenue sur Mbappat 221'), findsOneWidget);
      await tester.tap(find.text('Suivant'));
      await tester.pumpAndSettle();
      expect(find.text('Galas et classement'), findsOneWidget);
      await tester.tap(find.text('Suivant'));
      await tester.pumpAndSettle();
      expect(find.text('Lutteurs, animateurs et Tv Tv'), findsOneWidget);
      expect(find.text('Passer'), findsNothing);   // plus de « Passer » sur la dernière page

      await tester.tap(find.text('Commencer'));
      await tester.pumpAndSettle();

      expect(vue, isTrue);
      expect(find.byType(EcranPresentation), findsNothing);
      expect(find.byType(NavigationBar), findsOneWidget);   // l'accueil et ses 5 onglets
    });

    testWidgets('« Passer » va directement à l\'accueil', (tester) async {
      var vue = false;
      await tester.pumpWidget(Mbappat221App(
        services: servicesFactices(),
        afficherPresentation: true,
        surPresentationVue: () => vue = true,
      ));

      await tester.tap(find.text('Passer'));
      await tester.pumpAndSettle();

      expect(vue, isTrue);
      expect(find.byType(NavigationBar), findsOneWidget);
    });
  });

  group('Recherche générale (loupe de l\'accueil)', () {
    /// Ouvre la recherche depuis l'accueil, tape [texte] et attend la fin de la minuterie de 350 ms.
    Future<void> rechercher(WidgetTester tester, String texte) async {
      await tester.pumpWidget(Mbappat221App(
        services: servicesFactices(galas: [_galaDeThies], lutteurs: _lutteurs, animateurs: [_diva, _griot],
            profils: _profils),
      ));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Rechercher'));
      await tester.pumpAndSettle();
      expect(find.byType(EcranRecherche), findsOneWidget);

      await tester.enterText(
          find.descendant(of: find.byType(EcranRecherche), matching: find.byType(TextField)), texte);
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();
    }

    testWidgets('« fass » trouve le lutteur de l\'écurie et le gala qu\'elle organise', (tester) async {
      await rechercher(tester, 'fass');

      expect(texteDans(EcranRecherche, 'LUTTEURS'), findsOneWidget);
      expect(texteDans(EcranRecherche, 'Modou Sarr'), findsOneWidget);
      expect(texteDans(EcranRecherche, 'Lion de Fimela'), findsNothing);
      expect(texteDans(EcranRecherche, 'GALAS'), findsOneWidget);
      expect(texteDans(EcranRecherche, 'ANIMATEURS ET TV TV'), findsNothing);   // rubrique vide : cachée

      await tester.tap(texteDans(EcranRecherche, 'Grand gala de Thiès'));
      await tester.pumpAndSettle();
      expect(find.byType(EcranFicheGala), findsOneWidget);
    });

    testWidgets('un animateur ouvre son profil', (tester) async {
      await rechercher(tester, 'diva');

      await tester.tap(texteDans(EcranRecherche, 'La Diva'));
      await tester.pumpAndSettle();
      expect(find.byType(EcranProfilAnimateur), findsOneWidget);
    });

    testWidgets('aucun résultat : message', (tester) async {
      await rechercher(tester, 'zzz');

      expect(texteDans(EcranRecherche, 'Aucun résultat pour « zzz »'), findsOneWidget);
    });
  });

  group('Résultats des galas', () {
    testWidgets('l\'onglet « Résultats » liste les galas terminés', (tester) async {
      await tester.pumpWidget(Mbappat221App(
          services: servicesFactices(galas: [_galaDeThies], galasTermines: [_galaTermine])));
      await tester.tap(ongletNomme('Galas'));
      await tester.pumpAndSettle();
      expect(texteDans(EcranGalas, 'Gala de Mbour'), findsNothing);   // pas dans « À venir »

      await tester.tap(find.widgetWithText(Tab, 'Résultats'));
      await tester.pumpAndSettle();   // attend la fin du glissement vers l'onglet

      expect(texteDans(EcranGalas, 'Gala de Mbour'), findsOneWidget);
    });

    testWidgets('la fiche d\'un gala terminé affiche vainqueur, perdant et points', (tester) async {
      ecranHaut(tester);
      await tester.pumpWidget(Mbappat221App(
        services: servicesFactices(
            galasTermines: [_galaTermine], resultats: {5: _resultatsMbour},
            lutteurs: _lutteurs, fiches: {2: _ficheLion}),
      ));
      await tester.tap(ongletNomme('Galas'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(Tab, 'Résultats'));
      await tester.pumpAndSettle();
      await tester.tap(texteDans(EcranGalas, 'Gala de Mbour'));
      await tester.pumpAndSettle();

      expect(texteDans(EcranFicheGala, 'Résultats'), findsOneWidget);
      expect(texteDans(EcranFicheGala, 'Lion de Fimela'), findsOneWidget);
      expect(texteDans(EcranFicheGala, 'Vainqueur'), findsOneWidget);
      expect(texteDans(EcranFicheGala, 'Vainqueur · 700 000 FCFA + 1 cheval'), findsNothing);   // pas de gain affiché
      expect(texteDans(EcranFicheGala, '+30 pts'), findsOneWidget);
      expect(texteDans(EcranFicheGala, 'Modou Sarr'), findsOneWidget);
      expect(texteDans(EcranFicheGala, 'Finaliste'), findsOneWidget);
      expect(texteDans(EcranFicheGala, '+12 pts'), findsOneWidget);
      expect(texteDans(EcranFicheGala, 'Résultat pas encore saisi'), findsOneWidget);   // Poids Légers

      // Un appui sur le vainqueur ouvre sa fiche.
      await tester.tap(texteDans(EcranFicheGala, 'Lion de Fimela'));
      await tester.pumpAndSettle();
      expect(find.byType(EcranFicheLutteur), findsOneWidget);
    });
  });
}
