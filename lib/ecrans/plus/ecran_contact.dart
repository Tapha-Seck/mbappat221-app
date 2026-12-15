// Fichier : lib/ecrans/plus/ecran_contact.dart
// Page « Nous contacter » : écrire sur WhatsApp (message déjà préparé selon la raison),
// appeler, envoyer un e-mail, suivre Mbappat 221 sur les réseaux.
//
// Les coordonnées viennent du serveur (GET /api/contact) : une rubrique sans valeur est masquée.
//
// Nouveau concept :
//  - un lien « mailto: » avec un sujet : ouvre l'application de messagerie, e-mail déjà adressé.
//  - un « record » ( (titre: ..., message: ...) ) pour décrire chaque raison de contact.

import 'package:flutter/material.dart';

import 'package:mbappat221_app/modeles/contact.dart';
import 'package:mbappat221_app/outils/liens.dart';
import 'package:mbappat221_app/outils/telephone.dart';
import 'package:mbappat221_app/services/contact_api.dart';
import 'package:mbappat221_app/theme/couleurs.dart';
import 'package:mbappat221_app/widgets/pastille_icone.dart';

/// Une raison de nous contacter : record nommé (≈ un petit record Java à champs nommés).
typedef _Raison = ({IconData icone, String titre, String texte, String message});

class EcranContact extends StatefulWidget {
  const EcranContact({super.key, required this.contactApi});

  final ContactApi contactApi;

  static Future<void> ouvrir(BuildContext context, ContactApi contactApi) {
    return Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (context) => EcranContact(contactApi: contactApi),
    ));
  }

  /// Les 3 raisons, avec le début du message déjà écrit dans WhatsApp (ou le sujet de l'e-mail).
  static const List<_Raison> _raisons = [
    (
    icone: Icons.campaign_outlined,
    titre: 'Annoncer un gala',
    texte: 'Vous êtes promoteur : faites connaître votre gala (affiche, catégories, mise).',
    message: 'Bonjour Mbappat 221, je suis promoteur et je voudrais annoncer un gala : ',
    ),
    (
    icone: Icons.report_gmailerrorred_outlined,
    titre: 'Signaler une erreur',
    texte: 'Un résultat, une fiche de lutteur ou une date à corriger.',
    message: 'Bonjour Mbappat 221, je voudrais signaler une erreur : ',
    ),
    (
    icone: Icons.chat_bubble_outline,
    titre: 'Autre question',
    texte: 'Une suggestion, un partenariat, une question sur l\'application.',
    message: 'Bonjour Mbappat 221, ',
    ),
  ];

  @override
  State<EcranContact> createState() => _EcranContactState();
}

class _EcranContactState extends State<EcranContact> {
  late Future<Contact> _chargement;

  @override
  void initState() {
    super.initState();
    _chargement = widget.contactApi.contact();
  }

  void _recharger() => setState(() => _chargement = widget.contactApi.contact());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nous contacter', style: TextStyle(fontWeight: FontWeight.w800))),
      body: FutureBuilder<Contact>(
        future: _chargement,
        builder: (context, etat) {
          if (etat.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (etat.hasError) {
            return _Erreur(message: '${etat.error}', surReessayer: _recharger);
          }
          return _Contenu(contact: etat.requireData);
        },
      ),
    );
  }
}

class _Contenu extends StatelessWidget {
  const _Contenu({required this.contact});

  final Contact contact;

  /// Ce qui se passe au toucher d'une raison : WhatsApp en priorité, sinon un e-mail.
  /// null : ni WhatsApp ni e-mail, la rubrique n'est pas affichée.
  VoidCallback? _actionRaison(BuildContext context, _Raison raison) {
    final whatsapp = contact.whatsapp;
    final email = contact.email;
    if (whatsapp != null) {
      return () => ouvrirLien(context, Telephone.lienWhatsApp(whatsapp, message: raison.message));
    }
    if (email != null) {
      return () => ouvrirLien(context, _lienEmail(email, sujet: raison.titre));
    }
    return null;
  }

  /// « mailto:adresse?subject=... » : ouvre la messagerie avec le destinataire et le sujet remplis.
  static Uri _lienEmail(String email, {String? sujet}) {
    return Uri.parse(sujet == null ? 'mailto:$email' : 'mailto:$email?subject=${Uri.encodeComponent(sujet)}');
  }

  @override
  Widget build(BuildContext context) {
    final email = contact.email;
    final youtube = contact.youtube;
    final facebook = contact.facebook;
    final tiktok = contact.tiktok;
    final peutEcrire = contact.whatsapp != null || email != null;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const _Introduction(),

        if (peutEcrire) ...[
          _Titre(contact.whatsapp != null ? 'Écrire sur WhatsApp' : 'Écrire'),
          _Bloc(children: [
            for (final raison in EcranContact._raisons)
              ListTile(
                leading: PastilleIcone(icone: raison.icone),
                title: Text(raison.titre, style: const TextStyle(fontWeight: FontWeight.w800)),
                subtitle: Text(raison.texte),
                trailing: const Icon(Icons.chevron_right),
                onTap: _actionRaison(context, raison),
              ),
          ]),
        ],

        if (contact.telephones.isNotEmpty) ...[
          const _Titre('Appeler'),
          _Bloc(children: [
            for (final numero in contact.telephones)
              ListTile(
                leading: const PastilleIcone(icone: Icons.call_outlined),
                title: Text(Telephone.affichage(numero), style: const TextStyle(fontWeight: FontWeight.w800)),
                // Petite pastille « Appeler » : or et noir, comme les autres boutons de l'application.
                trailing: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(color: Couleurs.or, borderRadius: BorderRadius.circular(20)),
                  child: const Text('Appeler',
                      style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: Couleurs.noir)),
                ),
                onTap: () => ouvrirLien(context, Telephone.lienAppel(numero)),
              ),
          ]),
        ],

        if (email != null) ...[
          const _Titre('E-mail'),
          _Bloc(children: [
            ListTile(
              leading: const PastilleIcone(icone: Icons.mail_outline),
              title: Text(email, style: const TextStyle(fontWeight: FontWeight.w700)),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => ouvrirLien(context, _lienEmail(email, sujet: 'Mbappat 221')),
            ),
          ]),
        ],

        if (contact.aDesReseaux) ...[
          const _Titre('Suivez-nous'),
          _Bloc(children: [
            // Chaque réseau garde la couleur de SA marque (rouge YouTube, bleu Facebook, noir TikTok) :
            // on les reconnaît au premier coup d'œil.
            if (youtube != null)
              _LigneReseau(
                  icone: Icons.play_arrow_rounded, couleur: Couleurs.rougeYoutube, nom: 'YouTube', lien: youtube),
            if (facebook != null)
              _LigneReseau(icone: Icons.facebook, couleur: Couleurs.bleuFacebook, nom: 'Facebook', lien: facebook),
            if (tiktok != null)
              _LigneReseau(icone: Icons.tiktok, couleur: Couleurs.noir, nom: 'TikTok', lien: tiktok),
          ]),
        ],

        const SizedBox(height: 24),
      ],
    );
  }
}

/// Le bandeau noir d'accueil de la page.
class _Introduction extends StatelessWidget {
  const _Introduction();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: Couleurs.noir, borderRadius: BorderRadius.circular(16)),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Une question, un gala à annoncer, une erreur à signaler ?',
              style: TextStyle(color: Couleurs.blanc, fontSize: 18, fontWeight: FontWeight.w800, height: 1.3)),
          SizedBox(height: 8),
          Text('Écrivez-nous : l\'équipe Mbappat 221 vous répond.',
              style: TextStyle(color: Couleurs.or, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

class _LigneReseau extends StatelessWidget {
  const _LigneReseau({required this.icone, required this.couleur, required this.nom, required this.lien});

  final IconData icone;
  final Color couleur;   // la couleur de la marque
  final String nom;
  final String lien;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: PastilleIcone(icone: icone, fond: couleur, couleurIcone: Couleurs.blanc),
      title: Text(nom, style: const TextStyle(fontWeight: FontWeight.w800)),
      subtitle: const Text('Mbappat 221'),
      trailing: const Icon(Icons.open_in_new, size: 20),
      onTap: () => ouvrirLien(context, Uri.parse(lien)),
    );
  }
}

class _Titre extends StatelessWidget {
  const _Titre(this.texte);

  final String texte;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 24, 4, 8),
      child: Text(texte, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
    );
  }
}

/// Un bloc blanc arrondi : Material (et non Container) pour que l'effet au toucher des ListTile se voie.
class _Bloc extends StatelessWidget {
  const _Bloc({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Couleurs.blanc,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Couleurs.bordure),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) const Divider(height: 1, color: Couleurs.bordure),
            children[i],
          ],
        ],
      ),
    );
  }
}

class _Erreur extends StatelessWidget {
  const _Erreur({required this.message, required this.surReessayer});

  final String message;
  final VoidCallback surReessayer;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.wifi_off, size: 56, color: Couleurs.rouge),
            const SizedBox(height: 16),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: surReessayer,
              icon: const Icon(Icons.refresh),
              label: const Text('Réessayer'),
            ),
          ],
        ),
      ),
    );
  }
}