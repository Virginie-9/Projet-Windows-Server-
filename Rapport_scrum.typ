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
Durée : 01/12/2026 - 03/12/2026 (sprint review le jeudi 03/12, validation par le Product Owner le 04/12).

== Sprint planning
Objectif du sprint : poser le socle de la forêt Italie.lan : réseau serveurs prêt, contrôleur de domaine racine opérationnel, annuaire structuré et employés importés.

User stories sélectionnées :
- US01 : En tant qu'équipe, nous voulons une architecture validée avec l'Agence 1 et une fiche signalétique par serveur, afin de démarrer sur des bases communes. (3 points)
- US02 : En tant qu'administrateur, je veux un contrôleur de domaine racine opérationnel, afin de centraliser l'authentification et la résolution de noms de la société. (8 points)
- US03 : En tant qu'administrateur, je veux des OU et des groupes qui reflètent l'organigramme, afin d'appliquer les GPO, les permissions et les délégations par département. (5 points)
- US04 : En tant qu'administrateur, je veux créer tous les employés avec un script PowerShell, afin d'éviter la saisie manuelle et les erreurs. (8 points)
- Préparation infra (\#2) : VLAN 80 Serveurs sur les switches (\#3) et sur le FortiGate (\#4).
- Agence 1 :
  - préparation matérielle et nettoyage du serveur Dell R420 (\#114) ;
  - installation de Windows Server 2019 et documentation (\#117) ;
  - configuration réseau du serveur de Milan (\#121) et bureau à distance sécurisé (\#125) ;
  - contrôleur de domaine secondaire italie.lan à Milan (\#126) ;
  - DHCP et postes clients de Milan (\#130).

Total du sprint (Site 1) : 24 points.

Questions posées au Product Owner :
- Serveur SMTP pour les alertes de quota : à installer ou à simuler ?
- Téléphones IP : physiques ou simulés ? Le numéro par client se configure-t-il ?
- Le DC en lecture seule (RODC) : celui de Milan ou un troisième serveur ?

Répartition des tâches :
- Mairesse Virginie :
  - Découpage du cahier des charges en user stories et sous-tâches (\#1).
  - Ajout du VLAN 80 Serveurs sur le FortiGate : routes, objets, règles 800 à 803 (\#4).
  - Récupération du fichier Employés.xlsx et export en CSV UTF-8 (\#8, US01).
  - Structure de l'annuaire et import des employés par script (\#18, \#25, US03, US04).
  - Journal de bord du serveur (\#7, US01).
- Dubois Théo :
  - VLAN Serveurs sur les switches : SVI et HSRP sur SWL3-1 et SWL3-2, VLAN sur les trunks (\#3).
  - Préparation du serveur HP et installation de Windows Server 2025, avec Anne-Gaëlle (\#11, \#12, US02).
  - Installation d'AD DS, promotion, DNS et sites AD, avec Filipe (\#13, \#15, \#16, US02).
  - Justification des RAID (\#141) et journal de bord du serveur (\#7, US01).
- Dubie Anne-Gaëlle :
  - Préparation du serveur HP et installation de Windows Server 2025, avec Théo (\#11, \#12, US02).
  - Niveau fonctionnel 2016 (\#14) et tests du contrôleur de domaine (\#17, US02).
  - Journal de bord du serveur (\#7, US01).
- Quenon Coralie :
  - Préparation matérielle et nettoyage du serveur Dell R420 (\#114).
  - Effacement complet des configurations par le Lifecycle Controller ou l'iDRAC (\#115).
  - Installation de Windows Server 2019, disques GPT, renommage du serveur (\#117 à \#119, \#122).
- Silva Da Costa Filipe :
  - Switch SW2-01 et règles du FortiGate 60F pour le serveur de Milan (\#124).
  - Configuration réseau et bureau à distance sécurisé du serveur de Milan (\#121, \#123, \#125).
  - Contrôleur de domaine secondaire à Milan (\#126 à \#129), avec Théo pour l'AD de Rome.

== Daily Scrum

=== 01/12/2026
*Mairesse Virginie :*
- Tâches réalisées :
  - Lecture du cahier des charges et découpage en user stories et sous-tâches.
  - Ajout du VLAN 80 Serveurs sur le FortiGate (routes 80 et 81, règles 800 à 803), appliqué et vérifié.
  - Export de la liste d'employés n°5 en CSV UTF-8.
  - Script `Deploiement_AD_Italie.ps1` (structure de l'annuaire et import des employés), écrit.
  - Structure du journal de bord du serveur et du rapport Scrum.
- Tâches à faire :
  - Exécuter le script AD une fois le DC promu.
  - Compléter le journal de bord.
- Problèmes rencontrés :
  - Le fichier Employés.xlsx contient 11 listes : il a fallu identifier celle de la forêt 3 (liste n°5).
  - La route principale du VLAN 80 passe encore par SWL3-2.
  - Questions en suspens pour le Product Owner (serveur SMTP, téléphones IP, RODC).

*Dubois Théo :*
- Tâches réalisées :
  - Configuration du VLAN 80 Serveurs sur les switches (\#3).
  - Avec Anne-Gaëlle : préparation du serveur HP (UEFI, Secure Boot, TPM, RAID, partitions GPT), raccordement à l'infrastructure et installation de Windows Server 2025 (\#5, \#11, \#12).
- Tâches à faire :
  - Installer AD DS et promouvoir le serveur.
  - Terminer la justification des RAID (\#141).
- Problèmes rencontrés :
  - [À compléter]

*Dubie Anne-Gaëlle :*
- Tâches réalisées :
  - Avec Théo : préparation du serveur HP, raccordement et installation de Windows Server 2025 (\#5, \#11, \#12).
- Tâches à faire :
  - Niveau fonctionnel et tests du contrôleur de domaine.
  - Compléter le journal de bord.
- Problèmes rencontrés :
  - [À compléter]

*Quenon Coralie :*
- Tâches réalisées :
  - Installation de Windows Server 2019 en anglais et initialisation des disques en GPT (\#117 à \#119).
  - Renommage du serveur et configuration réseau, avec Filipe (\#121, \#122).
- Tâches à faire :
  - Terminer la préparation matérielle et le nettoyage du serveur Dell R420 (\#114).
  - Terminer l'effacement des configurations par le Lifecycle Controller ou l'iDRAC (\#115).
- Problèmes rencontrés :
  - [À compléter]

*Silva Da Costa Filipe :*
- Tâches réalisées :
  - Switch SW2-01 et règles du FortiGate 60F pour le serveur de Milan (\#124).
  - Configuration réseau du serveur avec Coralie (\#121) et bureau à distance sécurisé (\#125).
- Tâches à faire :
  - IP statique et DNS primaire vers Rome (\#123), puis contrôleur de domaine secondaire.
- Problèmes rencontrés :
  - [À compléter]

=== 02/12/2026
*Mairesse Virginie :*
- Tâches réalisées :
  - Exécution de `Deploiement_AD_Italie.ps1` : OU, groupes AGDLP, redircmp, `PSO_Employes`, import des 242 employés, responsables et délégués (\#18 à \#30, \#33).
  - PSO Direction (20 caractères) ajoutée au script, appliquée à `GG_Direction` et vérifiée (\#42 à \#45).
  - Préparation du DHCP : analyse de la configuration des 4 switches et premiers scripts (\#32).
- Tâches à faire :
  - Configurer le VLAN voix, le relais DHCP et le FortiGate, puis lancer le script DHCP.
- Problèmes rencontrés :
  - Aucun.

*Dubois Théo :*
- Tâches réalisées :
  - Avec Filipe : installation d'AD DS et promotion de ROM-DC01, DNS, sites AD (\#13, \#15, \#16).
  - Avec Anne-Gaëlle : niveau fonctionnel 2016 (\#14).
  - Justification des RAID terminée (\#141).
- Tâches à faire :
  - Scripts de retrait du port-security et sauvegardes du serveur.
- Problèmes rencontrés :
  - [À compléter]

*Dubie Anne-Gaëlle :*
- Tâches réalisées :
  - Avec Théo : niveau fonctionnel 2016 (\#14).
  - Tests du contrôleur de domaine : `dcdiag`, `nslookup` (\#17).
  - Tâche « time login logout » (\#142).
- Tâches à faire :
  - Délégation par département (\#31) et dossiers partagés (\#48).
- Problèmes rencontrés :
  - [À compléter]

*Quenon Coralie :*
- Tâches réalisées :
  - Fin de la préparation du serveur Dell R420 : nettoyage, effacement iDRAC, reconstruction du RAID (\#114 à \#116).
  - Script qui liste les utilisateurs de l'OU RH (\#92).
- Tâches à faire :
  - Autorité de certification d'entreprise sur ROM-DC01 (\#80).
- Problèmes rencontrés :
  - [À compléter]

*Silva Da Costa Filipe :*
- Tâches réalisées :
  - Avec Théo : AD DS, DNS et sites AD de Rome (\#13, \#15, \#16).
  - Milan : IP statique et DNS vers Rome, installation d'AD DS, promotion en contrôleur de domaine secondaire, vérification de la réplication (\#123, \#126 à \#129).
  - DHCP de Milan : étendues et options, relais sur le FortiGate 60F, poste joint au domaine (\#130 à \#133).
- Tâches à faire :
  - Sauvegardes du serveur de Milan et RODC.
- Problèmes rencontrés :
  - [À compléter]

=== 03/12/2026
*Mairesse Virginie :*
- Tâches réalisées :
  - DHCP de Rome : VLAN 60 voix et relais DHCP sur les 4 switches, FortiGate (accès AD entre sites, VLAN invités), script `Config_DHCP_Rome.ps1` (3 étendues), tests avec 2 PC et un téléphone Polycom (\#32, \#34, \#37, \#39 à \#41, \#140).
  - Retrait du port-security sur les switches d'accès, avec les scripts de Théo.
  - Quotas FSRM : installation, smtp4dev en local, adresses e-mail des responsables, script `Config_Quotas_FSRM.ps1` (26 quotas hard), test 80/90/100 % (\#55, \#57, \#61, \#63, \#67, \#69).
  - Mise à jour du cahier de bord, du journal de l'équipe et du rapport Scrum.
- Tâches à faire :
  - Démonstration au Product Owner le 04/12.
  - Filtrage des types de fichiers (\#70).
- Problèmes rencontrés :
  - Trois ports de SWL3-2 déconnectés : recâblage.
  - L'autorisation du serveur DHCP dans l'AD demande le groupe Enterprise Admins.
  - Le téléphone SIP n'a pas de serveur où s'enregistrer : il reçoit les appels mais ne peut pas appeler.
  - Les responsables n'avaient pas d'adresse e-mail dans l'AD : renseignée à partir de l'UPN.

*Dubois Théo :*
- Tâches réalisées :
  - Scripts de retrait du port-security pour les 4 switches.
  - Sauvegardes de ROM-DC01 avec Windows Server Backup : destination, état du système, données de `D:\Partage`, test de restauration (\#90, \#96, \#98, \#102, \#106).
- Tâches à faire :
  - Documenter la destination, la fréquence et le test de restauration dans le cahier de bord.
  - GPO de sécurité supplémentaires (\#79).
- Problèmes rencontrés :
  - [À compléter]

*Dubie Anne-Gaëlle :*
- Tâches réalisées :
  - Délégation par département et test avec un compte délégué (\#31, \#35, \#38).
  - Dossiers partagés : partage racine, arborescence, permissions NTFS, test des profils d'accès (\#48, \#50 à \#54, \#56).
  - Postes joints au domaine et ouverture de session avec un employé (\#46, \#47, \#49, \#52).
  - GPO menu Démarrer, fond d'écran, redirection de Documents, panneau de configuration et invite de commande (\#59, \#60, \#64, \#65).
- Tâches à faire :
  - GPO par OU (\#62), groupes restreints (\#66), tests `gpupdate` et `gpresult` (\#68).
- Problèmes rencontrés :
  - Les comptes importés doivent changer leur mot de passe à la première connexion : les postes sont joints au domaine avec un compte d'administration.

*Quenon Coralie :*
- Tâches réalisées :
  - AD CS sur ROM-DC01 : AC racine d'entreprise, modèles Code Signing et Web Server, sauvegarde de l'AC (\#80, \#84 à \#86).
  - Certificat de signature de code délivré à l'administrateur (\#91).
- Tâches à faire :
  - Signer les scripts (\#89, \#93) et GPO AllSigned (\#95).
- Problèmes rencontrés :
  - [À compléter]

*Silva Da Costa Filipe :*
- Tâches réalisées :
  - [À compléter]
- Tâches à faire :
  - Sauvegardes du serveur de Milan : état du système vers le NAS, copie et test de restauration (\#134 à \#136).
  - RODC pour le site de Milan (\#137).
- Problèmes rencontrés :
  - [À compléter]

== Sprint review
Fonctionnalités terminées (DoD respectée), présentées au Product Owner le 04/12 :
- US01 : architecture validée avec l'Agence 1 et fiche signalétique (\#6, \#8, cahier de bord).
- US02 : contrôleur de domaine racine opérationnel (\#10 à \#17).
- US03 : OU et groupes selon l'organigramme (\#18 à \#24).
- US04 : employés créés par script (\#25 à \#30).
- Préparation infra : VLAN 80 Serveurs sur les switches et le FortiGate (\#2 à \#5).

Travail du sprint 2 déjà terminé pendant le sprint 1, présenté en avance :
- US05 : délégation par département (\#31).
- US06 : PSO Direction (\#42).
- US07 : configuration IP automatique des postes et téléphones (\#32).
- US08 : intégration des postes au domaine (\#46).
- US09 : dossiers partagés par département (\#48).
- US10 : quotas et alertes (\#55).
- US16 : autorité de certification d'entreprise (\#80).

User stories validées par le Product Owner :
- [À compléter après la validation du 04/12.]

User stories non validées par le Product Owner :
- [À compléter après la validation du 04/12.]

GPO et mesures de sécurité présentées au client :
- PSO de 15 caractères pour les employés et de 20 caractères pour la Direction : la Default Domain Policy est limitée à 14 caractères.
- Délégation limitée à l'OU du département : le délégué ne peut rien modifier en dehors.
- Permissions NTFS par groupes (méthode AGDLP), héritage désactivé, seul le dossier parent est partagé.
- Quotas hard sur les dossiers partagés, avec alertes e-mail et journal d'événements.
- GPO menu Démarrer, fond d'écran, redirection de Documents, panneau de configuration et invite de commande interdits (sauf Informatique) : postes uniformes et maîtrisés.
- Réseau : VLAN invités isolé avec DNS publics, ACL d'administration des switches, SSH sur un port non standard, port-security conservé sur le port du DC.
- smtp4dev accessible uniquement en local (aucun port ouvert sur le réseau).

== Vélocité du sprint (User Stories terminées)
- US01 : 3 points.
- US02 : 8 points.
- US03 : 5 points.
- US04 : 8 points.
- [À confirmer après la validation du 04/12.]

Vélocité totale du sprint : [24] points sur 24 planifiés, plus [25] points du sprint 2 terminés en avance (US05 3, US06 2, US07 5, US08 2, US09 5, US10 3, US16 5) — à confirmer après la validation.

== Sprint retrospective
Points positifs :
- Scripts PowerShell rejouables (annuaire, DHCP, quotas) avec mode `-WhatIf` : moins d'erreurs et une documentation directe.
- Bonne collaboration entre le Site 1 et l'Agence 1 (AD de Rome et DC secondaire de Milan montés ensemble).
- Suivi précis dans GitHub : chaque tâche a son issue et son historique.
- Avance sur le sprint 2 (7 user stories terminées).

Points à améliorer :
- Noter les preuves (captures, sorties de commandes) pendant l'intervention, pas après.
- Vérifier le câblage et la configuration réelle avant de modifier le réseau (ports de SWL3-2, port-security).
- Garder les issues GitHub à jour (statuts, description du volume de données).
- [À compléter en équipe.]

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