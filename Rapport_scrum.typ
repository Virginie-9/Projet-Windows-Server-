#import "@local/heh-template:1.0.0": *

#show: heh-document.with(
  campus-config-fn: campus.dst-config,
  document-config-fn: config.default-document-config.with(
    title: "Rapport Scrum",
    description: "Projet Windows Server ",
    formation: "Bachelier en Informatique",
    orientation: "Orientation Télécommunications et Réseaux",
    year: "2026 - 2027",
    authors: (
      ("Dubie Anne-Gaëlle", "anne-gaelle.dubie@std.heh.be"),
      ("Dubois Théo", "theo.dubois@std.heh.be"),
      ("Mairesse Virginie", "virginie.mairesse@std.heh.be"),
      ("Quenon Coralie", "coralie.quenon@std.heh.be"),
      ("Silva Da Costa Américo Filipe", "americofilipe.silvadacosta@std.heh.be")
    ),
  ),
)

// Tableaux larges : texte un peu plus petit pour tenir en A4 portrait
#let petit(body) = {
  set text(size: 9pt)
  body
}

// Lignes vides à remplir à la main (n lignes de c colonnes)
#let vides(c, n: 2) = range(c * n).map(_ => [~])

// Rapport Scrum - Projet Windows Server - Forêt 3 (Italie.lan)
// Contenu seul : à coller sous la mise en page de votre template.
// [crochets] = à compléter ou à vérifier.

// Rapport Scrum - Projet Windows Server - Forêt 3 (Italie.lan)
// Contenu seul : à coller sous la mise en page de votre template.
// [crochets] = à compléter ou à vérifier.

= Présentation de l'équipe
- Scrum Master : Mairesse Virginie
- Product Owner : M. Pietrzak
- Testeur : Dubie Anne-Gaëlle, Dubois Théo, Mairesse Virginie, Quenon Coralie, Silva Da Costa Filipe.
- Site 1 (site AD Rome) : Mairesse Virginie, Dubois Théo, Dubie Anne-Gaëlle.
- Agence 1 (site AD Milan) : Quenon Coralie, Silva Da Costa Filipe.

Contexte : forêt 3, domaine Italie.lan. Le Site 1 héberge le contrôleur de domaine racine ROM-DC01 (HPE ProLiant DL320 Gen11, Windows Server 2025, 172.16.80.10). L'Agence 1 héberge le second contrôleur de domaine MIL-DC01 (Dell PowerEdge R420, Windows Server 2019, 172.20.80.30). Le backlog est suivi dans le projet GitHub « Planning Windows-Server ».

Définition de fini (DoD) : configuré, testé avec un compte réel, preuve horodatée dans le cahier de bord, documenté.

= Sprint 1
Durée : 01/12/2026 - 03/12/2026 (sprint review le jeudi 03/12).

== Sprint planning
Objectif du sprint : poser le socle de la forêt Italie.lan : réseau serveurs prêt, contrôleur de domaine racine opérationnel, annuaire structuré et employés importés.

User stories sélectionnées :
- US01 : En tant qu'équipe, nous voulons une architecture validée avec l'Agence 1 et une fiche signalétique par serveur, afin de démarrer sur des bases communes. (3 points)
- US02 : En tant qu'administrateur, je veux un contrôleur de domaine racine opérationnel, afin de centraliser l'authentification et la résolution de noms de la société. (8 points)
- US03 : En tant qu'administrateur, je veux des OU et des groupes qui reflètent l'organigramme, afin d'appliquer les GPO, les permissions et les délégations par département. (5 points)
- US04 : En tant qu'administrateur, je veux créer tous les employés avec un script PowerShell, afin d'éviter la saisie manuelle et les erreurs. (8 points)
- Préparation infra (\#2) : VLAN 80 Serveurs sur les switches (\#3) et sur le FortiGate (\#4).
- Agence 1 : préparation matérielle et nettoyage du serveur Dell R420 (\#114), configuration réseau du serveur de Milan (\#121). [Compléter avec les user stories de l'Agence 1.]

Total du sprint (Site 1) : 24 points.

Questions posées au Product Owner :
- Les alertes de quota par e-mail demandent un serveur SMTP : faut-il en installer un ou peut-on le simuler ?
- Les téléphones IP sont-ils physiques ou simulés ? « Chaque client aura son propre numéro » se configure-t-il dans le projet ?
- Le contrôleur de domaine en lecture seule (RODC) doit-il être celui de Milan ou un troisième serveur ?

Répartition des tâches :
- Mairesse Virginie :
  - Ajout du VLAN 80 Serveurs sur le FortiGate : routes, objets, règles 800 à 803 (\#4).
  - Récupération du fichier Employés.xlsx et export en CSV UTF-8 (\#8, US01).
  - Journal de bord du serveur (\#7, US01).
  - [Autres tâches.]
- Dubois Théo :
  - VLAN Serveurs sur les switches : SVI et HSRP sur SWL3-1 et SWL3-2, VLAN sur les trunks (\#3).
  - Journal de bord du serveur (\#7, US01).
  - [Autres tâches.]
- Dubie Anne-Gaëlle :
  - Journal de bord du serveur (\#7, US01).
  - [Autres tâches.]
- Quenon Coralie :
  - Préparation matérielle et nettoyage du serveur Dell R420 (\#114).
  - Effacement complet des configurations par le Lifecycle Controller ou l'iDRAC (\#115).
- Silva Da Costa Filipe :
  - Switch SW2-01 et règles du FortiGate 60F pour le serveur de Milan (\#124).
- Non attribuées : US02 à US04 (Site 1), dont la préparation du serveur HP (\#11) et l'installation de Windows Server 2025 (\#12).

== Daily Scrum

=== 01/12/2026
*Mairesse Virginie :*
- Tâches réalisées :
  - Lecture du cahier des charges et découpage en user stories et sous-tâches.
  - Ajout du VLAN 80 Serveurs sur le FortiGate (script préparé : routes 80 et 81, règles 800 à 803).
  - Export de la liste d'employés n°5 en CSV UTF-8.
  - Structure du journal de bord du serveur et du rapport Scrum.
- Tâches à faire :
  - Compléter le journal de bord.
  - Préparer le serveur physique HP et installer Windows Server 2025.
- Problèmes rencontrés :
  - Le fichier Employés.xlsx contient 11 listes : il a fallu identifier celle de la forêt 3 (liste n°5).
  - Questions en suspens pour le Product Owner (serveur SMTP, téléphones IP, RODC).

*Dubois Théo :*
- Tâches réalisées :
  - Configuration du VLAN 80 Serveurs sur les switches (\#3).
- Tâches à faire :
  - [...]
- Problèmes rencontrés :
  - [...]

*Dubie Anne-Gaëlle :*
- Tâches réalisées :
  - [...]
- Tâches à faire :
  - Compléter le journal de bord.
- Problèmes rencontrés :
  - [...]

*Quenon Coralie :*
- Tâches réalisées :
  - [...]
- Tâches à faire :
  - Préparation matérielle et nettoyage du serveur Dell R420.
  - Effacement des configurations par le Lifecycle Controller ou l'iDRAC.
- Problèmes rencontrés :
  - [...]

*Silva Da Costa Filipe :*
- Tâches réalisées :
  - Switch SW2-01 et règles du FortiGate 60F pour le serveur de Milan (\#124).
- Tâches à faire :
  - [...]
- Problèmes rencontrés :
  - [...]

=== 02/12/2026
*Mairesse Virginie :*
- Tâches réalisées :
- Tâches à faire :
- Problèmes rencontrés :

*Dubois Théo :*
- Tâches réalisées :
- Tâches à faire :
- Problèmes rencontrés :

*Dubie Anne-Gaëlle :*
- Tâches réalisées :
- Tâches à faire :
- Problèmes rencontrés :

*Quenon Coralie :*
- Tâches réalisées :
- Tâches à faire :
- Problèmes rencontrés :

*Silva Da Costa Filipe :*
- Tâches réalisées :
- Tâches à faire :
- Problèmes rencontrés :

=== 03/12/2026
*Mairesse Virginie :*
- Tâches réalisées :
- Tâches à faire :
- Problèmes rencontrés :

*Dubois Théo :*
- Tâches réalisées :
- Tâches à faire :
- Problèmes rencontrés :

*Dubie Anne-Gaëlle :*
- Tâches réalisées :
- Tâches à faire :
- Problèmes rencontrés :

*Quenon Coralie :*
- Tâches réalisées :
- Tâches à faire :
- Problèmes rencontrés :

*Silva Da Costa Filipe :*
- Tâches réalisées :
- Tâches à faire :
- Problèmes rencontrés :

== Sprint review
Fonctionnalités terminées (DoD respectée) :
- [User Story xx : titre.]

User stories validées par le Product Owner :
- [User Story xx : titre.]

User stories non validées par le Product Owner :
- [User Story xx : titre (raison).]

GPO et mesures de sécurité présentées au client :
- [GPO ou mesure : justification.]

== Vélocité du sprint (User Stories terminées)
- [User Story xx : x points.]

Vélocité totale du sprint : [x] points sur 24 planifiés.

== Sprint retrospective
Points positifs :
- [...]

Points à améliorer :
- [...]


= Sprint 2
Durée : 04/12/2026 - 07/12/2026 (sprint review le lundi 07/12).

== Sprint planning
Objectif du sprint : livrer les services aux employés (adressage, partages, GPO, sauvegardes) et la sécurité demandée (PKI, scripts signés, HTTPS, DNSSEC). Les user stories non terminées au sprint 1 sont reprises en priorité.

User stories sélectionnées :
- [User stories reportées du sprint 1, le cas échéant.]
- US05 : En tant que délégué de département, je veux réinitialiser les mots de passe et gérer les groupes de mon département, afin de ne pas dépendre du service informatique. (3 points)
- US06 : En tant que membre de la Direction, je veux une politique de mot de passe plus stricte, afin de protéger les comptes les plus sensibles. (2 points)
- US07 : En tant qu'employé, je veux que mon PC et mon téléphone IP reçoivent leur configuration automatiquement, afin de travailler dès que je suis branché. (5 points)
- US08 : En tant qu'administrateur, je veux que chaque poste rejoigne le domaine et soit rangé automatiquement, afin que les GPO s'appliquent sans manipulation. (2 points)
- US09 : En tant qu'employé, je veux un dossier pour mon département et mon sous-département avec les bons droits, afin de partager mes documents en sécurité. (5 points)
- US10 : En tant que responsable de département, je veux être prévenu quand un dossier approche de sa limite, afin d'agir avant qu'il soit bloqué. (3 points)
- US11 : En tant qu'administrateur, je veux n'autoriser que les fichiers Office et les images, afin d'éviter les exécutables et les fichiers inutiles sur le serveur. (2 points)
- US12 : En tant que société, je veux des postes uniformes et maîtrisés, afin que chaque employé retrouve ses outils et ne puisse pas modifier le système. (8 points)
- US13 : En tant qu'employé, je veux qu'Office soit installé automatiquement sur mon poste, afin de ne pas devoir attendre une installation manuelle. (3 points)
- US14 : En tant que client, je veux que les services soient durcis au-delà du minimum demandé, afin de réduire la surface d'attaque. (3 points)
- US15 : En tant que société, je veux des sauvegardes planifiées, afin de pouvoir restaurer l'AD et les données après un incident. (3 points)
- US16 : En tant qu'administrateur, je veux une autorité de certification d'entreprise, afin de délivrer des certificats internes (signature de scripts, HTTPS). (5 points)
- US17 : En tant que responsable sécurité, je veux que seuls les scripts signés s'exécutent, afin d'empêcher l'exécution de scripts modifiés ou inconnus. (5 points)
- US18 : En tant que client, je veux que le site de la société soit accessible depuis Internet en HTTPS, afin que nos visiteurs le consultent de façon sécurisée. (8 points)
- US19 : En tant qu'administrateur, je veux signer la zone DNS, afin de protéger les clients contre les fausses réponses DNS. (5 points)
- Agence 1 : [user stories de l'Agence 1.]

Total du sprint (Site 1) : 62 points, hors reports.

Questions posées au Product Owner :
- [...]

Répartition des tâches :
- Mairesse Virginie :
  - [Tâche] (US[xx]).
- Dubois Théo :
  - [Tâche] (US[xx]).
- Dubie Anne-Gaëlle :
  - [Tâche] (US[xx]).
- Quenon Coralie :
  - [Tâche] (US[xx]).
- Silva Da Costa Filipe :
  - [Tâche] (US[xx]).

== Daily Scrum

=== 04/12/2026
*Mairesse Virginie :*
- Tâches réalisées :
- Tâches à faire :
- Problèmes rencontrés :

*Dubois Théo :*
- Tâches réalisées :
- Tâches à faire :
- Problèmes rencontrés :

*Dubie Anne-Gaëlle :*
- Tâches réalisées :
- Tâches à faire :
- Problèmes rencontrés :

*Quenon Coralie :*
- Tâches réalisées :
- Tâches à faire :
- Problèmes rencontrés :

*Silva Da Costa Filipe :*
- Tâches réalisées :
- Tâches à faire :
- Problèmes rencontrés :

=== 07/12/2026
*Mairesse Virginie :*
- Tâches réalisées :
- Tâches à faire :
- Problèmes rencontrés :

*Dubois Théo :*
- Tâches réalisées :
- Tâches à faire :
- Problèmes rencontrés :

*Dubie Anne-Gaëlle :*
- Tâches réalisées :
- Tâches à faire :
- Problèmes rencontrés :

*Quenon Coralie :*
- Tâches réalisées :
- Tâches à faire :
- Problèmes rencontrés :

*Silva Da Costa Filipe :*
- Tâches réalisées :
- Tâches à faire :
- Problèmes rencontrés :

== Sprint review
Fonctionnalités terminées (DoD respectée) :
- [User Story xx : titre.]

User stories validées par le Product Owner :
- [User Story xx : titre.]

User stories non validées par le Product Owner :
- [User Story xx : titre (raison).]

GPO et mesures de sécurité présentées au client :
- [GPO ou mesure : justification.]

== Vélocité du sprint (User Stories terminées)
- [User Story xx : x points.]

Vélocité totale du sprint : [x] points sur 62 planifiés.

== Sprint retrospective
Points positifs :
- [...]

Points à améliorer :
- [...]