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
  - Oublié de changer le nom de la machine avant l'installation de l'AD. Solution trouvée (mis un nom secondaire et mis ce nom secondaire en nom principal)

*Dubie Anne-Gaëlle :*
- Tâches réalisées :
  - Avec Théo : préparation du serveur HP, raccordement et installation de Windows Server 2025 (\#5, \#11, \#12).
- Tâches à faire :
  - Niveau fonctionnel et tests du contrôleur de domaine.
  - Compléter le journal de bord.
- Problèmes rencontrés :
  - `/`

*Quenon Coralie :*
- Tâches réalisées :
  - Nom de domaine `italie.lan` corrigé sur le switch et le routeur de l'Agence 1.
  - État des lieux du Dell R420 (\#114) ; iDRAC remis à zéro, mot de passe par défaut remplacé, interface réseau de l'iDRAC désactivée (\#115).
  - RAID refait (\#116) : RAID 1 système (2 × 136 Go), RAID 1 données AD (2 × 278 Go), un disque de secours global.
  - Installation de Windows Server 2019 Standard et renommage en MIL-DC01 (\#117, \#118, \#122).
- Tâches à faire :
  - Script RH (\#92) et préparation d'AD CS (\#80).
- Problèmes rencontrés :
  - Ancienne configuration RAID résiduelle : disques virtuels supprimés et RAID reconstruit.
  - Mauvais nom de domaine sur le switch et le routeur : corrigé avant la promotion du DC.

*Silva Da Costa Filipe :*
- Tâches réalisées :
  - Planification, backlog de l'Agence 1 (\#114 à \#139) et réponses du prof (\#139).
  - SW2-01 (port du serveur en VLAN 80, port-security) et règles 18 à 21 du FortiGate 60F (\#124).
  - Disque de données en GPT (\#119), nom MIL-DC01 choisi avec Coralie (\#122), IP 172.20.80.30, RDP avec NLA (\#125).
  - Sites AD Rome et Milan créés sur le DC de Rome avec le Site 1.
- Tâches à faire :
  - Promouvoir MIL-DC01 en contrôleur de domaine supplémentaire.
- Problèmes rencontrés :
  - Ping et DNS vers le DC de Rome bloqués au dernier saut côté Site 1 : corrigé par le Site 1.
  - Horloge du Dell réglée en 2018 : promotion impossible (Kerberos), heure réglée puis synchronisée sur Rome.
#pagebreak()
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
  - Aucun

*Dubie Anne-Gaëlle :*
- Tâches réalisées :
  - Avec Théo : niveau fonctionnel 2016 (\#14).
  - Tests du contrôleur de domaine : `dcdiag`, `nslookup` (\#17).
  - Tâche « time login logout » (\#142).
- Tâches à faire :
  - Délégation par département (\#31) et dossiers partagés (\#48).
- Problèmes rencontrés :
  - Réinstallation de ROM-DC01 le matin (forêt reconstruite) : `dcdiag` et `nslookup` faits l'après-midi sur la nouvelle forêt
#pagebreak()
*Quenon Coralie :*
- Tâches réalisées :
  - Script `Get-RHUsers.ps1` qui liste les utilisateurs de l'OU Ressources Humaines (\#92).
  - Préparation de l'installation d'AD CS, des certificats de signature de code et de la GPO AllSigned (\#80, \#89).
- Tâches à faire :
  - Installer AD CS sur ROM-DC01 (\#80).
- Problèmes rencontrés :
  - AD CS bloqué par la réinstallation de ROM-DC01 (serveur rendu l'après-midi) : travail préparé hors ligne.

*Silva Da Costa Filipe :*
- Tâches réalisées :
  - Appui au Site 1 pour la réinstallation de ROM-DC01 (listes de vérification), avec Théo pour AD DS, DNS et sites AD (\#13, \#15, \#16).
  - Windows Update sur MIL-DC01 (\#138) ; promotion en DC supplémentaire avec DNS et catalogue global, réplication vérifiée dans les deux sens (\#126 à \#129).
  - DHCP de Milan : VLAN 15, 30 et 35, relais du FortiGate 60F ; poste MIL-PC01 joint au domaine (\#130 à \#133).
  - RDP réservé aux administrateurs (\#125).
- Tâches à faire :
  - Sauvegardes du serveur de Milan et RODC.
- Problèmes rencontrés :
  - Promotion refusée avec le nom NetBIOS : identifiants au format UPN.
  - Adresses DHCP jetées par IP Source Guard : option 82 désactivée sur le 60F, IP Source Guard en mode IP seul.
  - Poste client avec un DNS fixe d'un ancien labo, session avancée Hyper-V réservée aux admins, carte USB du PC admin en APIPA.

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
  - Début des sauvegardes de ROM-DC01 avec Windows Server Backup (\#90, \#96, \#98, \#102, \#106) : non terminées, \#90 repassé en Backlog le 04/12.
  - GPO de sécurité supplémentaires : NLA pour RDP, verrouillage de compte, audit des connexions, justification (\#79, \#81, \#83, \#87, \#88), validées le 04/12.
- Tâches à faire :
  - Terminer les sauvegardes (destination, état du système, données de `D:\Partage`, test de restauration) et les documenter dans le cahier de bord.
- Problèmes rencontrés :
  - Aucun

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
  - AD CS sur ROM-DC01 : AC racine d'entreprise, modèles Code Signing et Web Server, sauvegarde de l'AC dans `C:\Backup_CA` (\#80, \#84 à \#86).
  - Certificat de signature de code de Théo (\#91), puis un certificat par membre (3 sur ROM-DC01, 2 sur MIL-DC01).
  - Signature et vérification des scripts de l'équipe (\#93).
- Tâches à faire :
  - GPO AllSigned et Éditeurs approuvés (\#95).
- Problèmes rencontrés :
  - Un seul membre avait un certificat : droits d'inscription donnés sur le modèle Code Signing.
  - Les scripts ajoutés par l'équipe (dont `Config_Filtrage_FSRM.ps1`) doivent être signés avant AllSigned, et signés à nouveau après chaque modification.

*Silva Da Costa Filipe :*
- Tâches réalisées :
  - Démonstration de la réplication dans les deux sens ; DNS inverse des clients de Milan.
  - Basculement DHCP : relations Rome-Milan et Milan-Rome en hot standby, TCP 647, relais vers les deux serveurs ; test Rome → Milan validé.
  - Sauvegardes de MIL-DC01 vers le partage caché `Sauvegardes_Milan$` de ROM-DC01, test de restauration, script planifié chaque nuit à 01:00, plan de sauvegarde (\#134 à \#136, en review).
- Tâches à faire :
  - RODC pour le site de Milan (\#137).
- Problèmes rencontrés :
  - Tunnel WAN2 tombé à 09:56 (câble du Site 1 sur le mauvais port) : bascule automatique sur le WAN1, rétabli à 10:04.
  - `repadmin` refusé sans PowerShell administrateur ; une seule version gardée sur un partage réseau (script à dossiers datés).

== Sprint review
Fonctionnalités terminées (DoD respectée), présentées au Product Owner le 04/12 :
- US01 : architecture validée avec l'Agence 1 et fiche signalétique (\#6, \#8, cahier de bord).
- US02 : contrôleur de domaine racine opérationnel (\#10 à \#17).
- US03 : OU et groupes selon l'organigramme (\#18 à \#24).
- US04 : employés créés par script (\#25 à \#30).
- Préparation infra : VLAN 80 Serveurs sur les switches et le FortiGate (\#2 à \#5).
#pagebreak()
Travail du sprint 2 déjà terminé pendant le sprint 1, présenté en avance :
- US05 : délégation par département (\#31).
- US06 : PSO Direction (\#42).
- US07 : configuration IP automatique des postes et téléphones (\#32).
- US08 : intégration des postes au domaine (\#46).
- US09 : dossiers partagés par département (\#48).
- US10 : quotas et alertes (\#55).
- US16 : autorité de certification d'entreprise (\#80).

User stories validées par le Product Owner (04/12, issues passées en Done) :
- US02 : contrôleur de domaine racine opérationnel (\#10).
- US03 : OU et groupes selon l'organigramme (\#18).
- US04 : employés créés par script (\#25).
- Préparation infra (\#2).
- En avance sur le sprint 2 : US05 délégation (\#31), US06 PSO Direction (\#42), US08 intégration des postes (\#46), US09 dossiers partagés (\#48), US10 quotas et alertes (\#55), US16 autorité de certification (\#80).
- Agence 1 : préparation du serveur Dell R420 (\#114), installation de Windows Server 2019 (\#117), configuration réseau (\#121), bureau à distance sécurisé (\#125), contrôleur de domaine secondaire (\#126), DHCP et postes de Milan (\#130).

User stories non validées par le Product Owner :
- US07 : configuration IP automatique (\#32) — DHCP validé, mais le téléphone IP n'affichait pas la bonne date et heure. Corrigé le jour même par les options DHCP 042 et 002 (\#143), à représenter.
- US01 : architecture validée avec l'Agence 1 (\#6, \#8) ; la tenue de la documentation (\#7) continue pendant tout le projet, l'issue \#1 reste ouverte.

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

Vélocité totale du sprint : 24 points sur 24 planifiés (dont US01, 3 points, pour l'architecture et la fiche signalétique ; la documentation continue), plus 20 points du sprint 2 validés en avance (US05 3, US06 2, US08 2, US09 5, US10 3, US16 5). US07 (5 points) passe au sprint 2 pour le réglage de l'heure du téléphone.

== Sprint retrospective
Points positifs :
- Scripts PowerShell rejouables (annuaire, DHCP, quotas) avec mode `-WhatIf` : moins d'erreurs et une documentation directe.
- Bonne collaboration entre le Site 1 et l'Agence 1 (AD de Rome et DC secondaire de Milan montés ensemble).
- Suivi précis dans GitHub : chaque tâche a son issue et son historique.
- Avance sur le sprint 2 (7 user stories terminées).
- Entraide entre sites : listes de vérification de l'Agence 1 pour la réinstallation de ROM-DC01, document RDP du Site 1 appliqué à Milan, sauvegardes croisées.

Points à améliorer :
- Noter les preuves (captures, sorties de commandes) pendant l'intervention, pas après.
- Vérifier le câblage et la configuration réelle avant de modifier le réseau (ports de SWL3-2, port-security).
- Garder les issues GitHub à jour (statuts, description du volume de données).
- Préparer complètement le serveur avant la promotion (nom, fuseau horaire, source NTP) : le renommage oublié a obligé à reconstruire la forêt le 02/12.
- Vérifier ce qu'un script produit avant de s'en servir ailleurs (attribut mail des responsables vide, découvert au moment des alertes de quota).

= Sprint 2
Durée : 04/12/2026 - 07/12/2026 (sprint review le lundi 07/12).

== Sprint planning
Objectif du sprint : livrer les services aux employés (adressage, partages, GPO, sauvegardes) et la sécurité demandée (PKI, scripts signés, HTTPS, DNSSEC). Les user stories non terminées au sprint 1 sont reprises en priorité.

User stories sélectionnées :
- Reportée du sprint 1 : US07, date et heure du téléphone IP (\#143).
- US05, US06, US08, US09, US10 et US16 : déjà terminées et validées pendant le sprint 1 (voir ci-dessus).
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
- Agence 1 : planification des sauvegardes de SVP-03 (\#134), RODC pour le site de Milan (\#137), cahier de bord de SVP-03 (\#120), DNSSEC avec le Site 1 (\#108).

Total du sprint (Site 1) : 62 points, hors reports.

Questions posées au Product Owner :
- Package msi d'Office LTSC 2024 : à créer ou à télécharger depuis le site de Microsoft ?

Répartition des tâches :
- Mairesse Virginie :
  - Date et heure du téléphone IP (\#143, US07).
  - Filtrage des types de fichiers (\#70, US11).
  - Déploiement automatique d'Office (\#71, US13).
  - Documentation : cahier de bord, journal de l'équipe, rapport Scrum (\#7).
- Dubois Théo :
  - GPO de sécurité supplémentaires (\#79, US14).
  - Sauvegarde des serveurs (\#90, US15).
- Dubie Anne-Gaëlle :
  - Environnement de travail des employés : GPO par OU, groupes restreints, tests (\#58, \#62, \#66, \#68, US12).
  - Console MMC restreinte à l'OU pour le délégué (\#36, US05).
- Quenon Coralie :
  - Scripts PowerShell signés et GPO AllSigned (\#89, US17).
  - DNSSEC sur italie.lan (\#108, US19), en attente de coordination.
- Silva Da Costa Filipe :
  - Site web de la société en HTTPS (\#97, US18).
  - Agence 1 : sauvegardes de SVP-03 (\#134) et RODC (\#137).

== Daily Scrum

=== 04/12/2026
*Mairesse Virginie :*
- Tâches réalisées :
  - Démonstration au Product Owner : DHCP, PSO, quotas et alertes validés.
  - Filtrage des fichiers : script `Config_Filtrage_FSRM.ps1` signé, liste blanche Office et images, filtre actif sur `D:\Partage`, tests (\#70, \#73, \#76, \#78).
  - Date et heure du téléphone IP : options DHCP 042 (NTP) et 002 sur le VLAN 60 (\#143).
  - Déploiement d'Office : partage `Deploiement$`, `GPO_Ordinateurs_Office`, Office LTSC 2024 par l'Office Deployment Tool et un script de démarrage, test réussi sur un client (\#71 à \#77).
  - Dépannage de l'erreur RSAT d'un client (HTTP ajouté à la règle FortiGate 7).
- Tâches à faire :
  - Présenter \#70, \#143 et \#71 au Product Owner.
  - Remettre à 60 min le délai entre deux alertes FSRM.
- Problèmes rencontrés :
  - Office n'existe plus en MSI : déploiement par l'Office Deployment Tool.
  - Le serveur ne recevait rien en téléchargeant Office : téléchargement fait depuis un PC du VLAN 70, puis copie par le partage.
  - Premier client avec un disque trop petit (code 17004) : nouveau client avec un disque de 30 Go.

*Dubois Théo :*
- Tâches réalisées :
  - GPO de sécurité supplémentaires et justification des RAID validées par le Product Owner (\#79, \#141).
  - Reprise de la sauvegarde des serveurs (\#90).
- Tâches à faire :
  - Sauvegardes : destination, état du système, données, test de restauration (\#96, \#98, \#102, \#106).
- Problèmes rencontrés :
  - Aucun 

*Dubie Anne-Gaëlle :*
- Tâches réalisées :
  - Tests `gpupdate` et `gpresult` sur un client (\#68).
  - Environnement des employés, dossiers partagés, délégation et horaires de connexion validés par le Product Owner (\#58, \#48, \#38, \#142).
- Tâches à faire :
  - GPO par OU (\#62), groupes restreints (\#66), console MMC restreinte (\#36).
- Problèmes rencontrés :
  - `gpresult /scope computer` refusé hors invite de commandes administrateur 
  - RSAT impossible à installer sur le client (erreur 0x80072f8f, réglé côté FortiGate) 
  - Copie des consoles dans NETLOGON refusée depuis le client (à faire sur le DC) 

*Quenon Coralie :*
- Tâches réalisées :
  - GPO AllSigned sur le domaine, avec les certificats publics des membres dans les Éditeurs approuvés ; tests : script signé exécuté, copie non signée refusée (\#95).
  - Autorité de certification, scripts signés et GPO AllSigned validés par le Product Owner (\#80, \#89).
  - DNSSEC : étude du fonctionnement (ZSK, KSK, DNSKEY, RRSIG, DS, NSEC3, ancres de confiance, retrait) ; zone pas encore signée (\#108).
- Tâches à faire :
  - Signer la zone italie.lan, vérifier les ancres de confiance et la réplication vers Milan, tests côté client, procédure de retrait (\#110 à \#113).
- Problèmes rencontrés :
  - Export du certificat impossible sur MIL-DC01 : chaque membre a demandé son certificat depuis sa propre session.
  - DNSSEC à coordonner avec toute l'équipe avant de signer la zone.

*Silva Da Costa Filipe :*
- Tâches réalisées :
  - Sauvegarde planifiée de 01:00 réussie ; sécurisation RDP selon le document du Site 1 (GPO « SEC - RDP NLA », RDP limité au VLAN 70, audit).
  - Verrouillage de compte (5 essais, 15 min) dans la Default Domain Policy avec le Site 1 ; basculement DHCP Milan → Rome validé.
  - Site web SVP-01 (Apache) en DMZ : certificat de l'AC d'entreprise, HTTPS et redirection 301, `www` en CNAME, règle 24 du FortiGate avec IPS ; validé par le Product Owner (\#97, \#99 à \#107).
  - Chiffrement SMB obligatoire et SMB1 supprimé ; corbeille AD vérifiée à Milan ; guide de démonstration.
  - Serveur de Milan validé par le Product Owner (\#121, \#125, \#126, \#130).
- Tâches à faire :
  - Faire valider les sauvegardes de SVP-03 (\#134) ; installer le RODC `TUR-RODC01` sur le portable de l'école, site « Turin » (\#137, préparé).
- Problèmes rencontrés :
  - Verrouillage resté à 0 : `gpupdate` sur l'émulateur PDC (ROM-DC01), puis réplication.
  - `www` introuvable juste après sa création : cache négatif, réplication et vidage du cache DNS.
  - Avertissement de certificat dû à l'inspection HTTPS du FortiGate (mode « Protecting SSL Server » non appliqué).
  - Le Site 1 n'atteignait pas le site : règle 24 ajoutée (Site 1 → DMZ uniquement).

=== 07/12/2026
*Mairesse Virginie :*
- Tâches réalisées :
  - Avec Anne-Gaëlle, fin de la console MMC restreinte (\#36) : 8 consoles copiées dans `D:\Deploiement\Consoles`, groupe `GDL_Consoles_Delegues_R` (AGDLP), délégation vérifiée sur les 8 OU, `GPO_Consoles_Delegues` (console déposée sur le Bureau de chaque délégué), `GPO_Ordinateurs_RSAT` (outils RSAT installés au démarrage), tests avec le délégué de Finances.
  - Correction de `GPO_MenuDemarrer` (\#64) : script de démarrage qui retire Xbox et Solitaire pour tous les utilisateurs, Game Bar désactivée.
  - Démonstrations au Product Owner : filtrage des fichiers, déploiement d'Office, heure du téléphone IP, validés.
  - Mise à jour de la documentation.
- Tâches à faire :
  - Remettre à 60 min le délai entre deux alertes FSRM.
- Problèmes rencontrés :
  - Copie des consoles dans NETLOGON refusée : dossier dédié dans le partage de déploiement.
  - Délégués absents du fichier des mots de passe initiaux : mot de passe du délégué de test réinitialisé.
  - Console déposée vide par la GPO (erreur 0x80070005 en contexte utilisateur) : copie faite par le compte de l'ordinateur.
  - Tâche planifiée Xbox sans déclencheur et commande sans joker : remplacée par un script de démarrage.
  - Modèle Game DVR absent de Windows Server 2025 : valeur de registre posée directement dans la GPO.

*Dubois Théo :*
- Tâches réalisées :
  - Sauvegardes de ROM-DC01 : destination, sauvegarde planifiée de l'état du système (Windows Server Backup), sauvegarde planifiée des données de `D:\Partage` (VSS en bonus), test de restauration (\#90, \#96, \#98, \#102, \#106), validées par le Product Owner.
- Tâches à faire :
  - Aucune (toutes les user stories sont terminées).
- Problèmes rencontrés :
  - Aucun.

*Dubie Anne-Gaëlle :*
- Tâches réalisées :
  - GPO par OU : lecteurs Y: (dossier du département) et Z: (Commun) (\#62).
  - Groupes restreints : `GG_Informatique_Systemes` administrateur local des postes (\#66).
  - Console MMC restreinte et retrait des jeux finalisés avec Virginie (\#36, \#64).
  - Validation par le Product Owner.
- Tâches à faire :
  - Lier la GPO du panneau de configuration et de l'invite de commande à l'OU Commerciaux ; nettoyer les liens de `GPO_MenuDemarrer`.
- Problèmes rencontrés :
  - Aucun.

*Quenon Coralie :*
- Tâches réalisées :
  - DNSSEC sur italie.lan : signature de la zone et relevé des paramètres (KSK, ZSK, algorithme, rollover), ancres de confiance et réplication vers Milan, tests côté client, procédure de retrait (\#110 à \#113), validés par le Product Owner.
  - Cahier de bord de SVP-03 (\#120).
- Tâches à faire :
  - Fermer \#108 sur GitHub (sous-tâches toutes validées).
- Problèmes rencontrés :
  - Aucun.

*Silva Da Costa Filipe :*
- Tâches réalisées :
  - RODC pour le site de Milan (\#137).
  - Sauvegardes de SVP-03 : tâche System State vers le NAS, copie et test de restauration (\#134 à \#136).
  - Cahier de bord de SVP-03 (\#120) ; validation par le Product Owner.
- Tâches à faire :
  - Aucune (toutes les user stories sont terminées).
- Problèmes rencontrés :
  - Aucun.

== Sprint review
Sprint review du lundi 07/12/2026 : validation par le Product Owner vers 12:12.

Fonctionnalités terminées (DoD respectée) :
- US05 : délégation par département, avec la console MMC restreinte déployée par GPO (\#31, \#36).
- US07 : configuration IP automatique, avec la date et l'heure du téléphone IP (\#32, \#143).
- US11 : filtrage des types de fichiers (\#70).
- US12 : environnement de travail des employés par GPO, avec les lecteurs par OU, les groupes restreints et le retrait des jeux (\#58, \#62, \#64, \#66).
- US13 : déploiement automatique d'Office (\#71).
- US14 : GPO de sécurité supplémentaires (\#79).
- US15 : sauvegardes planifiées (\#90).
- US17 : scripts PowerShell signés (\#89).
- US18 : site web de la société en HTTPS (\#97).
- US19 : DNSSEC sur italie.lan (\#108).
- Agence 1 : sauvegardes de SVP-03 (\#134), RODC pour le site de Milan (\#137), cahier de bord de SVP-03 (\#120).

User stories validées par le Product Owner :
- Le 04/12 : US12 (\#58), US14 (\#79), US17 (\#89), US18 (\#97).
- Le 07/12 : US05 (\#36), US07 (\#143), US11 (\#70), US12 (\#62, \#66), US13 (\#71), US15 (\#90), US19 (sous-tâches \#110 à \#113), Agence 1 (\#134, \#137, \#120), documentation (\#1, \#7).

User stories non validées par le Product Owner :
- Aucune. Seule l'issue parent \#108 (DNSSEC) reste ouverte sur GitHub alors que ses 4 sous-tâches sont validées.

GPO et mesures de sécurité présentées au client :
- Filtrage des fichiers en liste blanche (Office et images seulement), fichiers Office avec macros refusés : pas d'exécutables ni de macros sur le serveur de fichiers.
- NLA obligatoire pour RDP, verrouillage de compte après plusieurs échecs, audit des connexions réussies et échouées.
- Scripts PowerShell signés par l'AC d'entreprise et stratégie AllSigned : un script modifié ou inconnu ne s'exécute pas.
- Site web en HTTPS : certificat interne, TLS 1.2 minimum, IPS sur la règle FortiGate, pas de RDP depuis le WAN.
- Office installé par GPO depuis un partage caché en lecture seule pour les ordinateurs ; partie utilisateur de la GPO désactivée.
- Heure synchronisée sur les téléphones IP par NTP (options DHCP 042 et 002).
- Basculement DHCP entre Rome et Milan : le service continue si un DC tombe.
- Sauvegardes croisées hors site entre les deux DC ; corbeille AD activée.
- Verrouillage de compte après 5 échecs (15 min) dans la Default Domain Policy.
- RDP des DC limité au VLAN d'administration ; chiffrement SMB obligatoire et SMB1 supprimé sur MIL-DC01 ; iDRAC du serveur de Milan désactivé sur le réseau.
- Certificats publics des membres distribués par GPO dans les Éditeurs approuvés.
- Console MMC des délégués limitée à leur OU, en mode utilisateur ; elle ne donne aucun droit : la sécurité vient de la délégation sur l'OU (moindre privilège).
- Groupes restreints : seuls les administrateurs systèmes sont administrateurs locaux des postes.
- Jeux et Xbox Game Bar retirés des postes pour tous les utilisateurs.
- Zone DNS signée (DNSSEC) : les clients peuvent vérifier que les réponses viennent bien de nos DC.
- RODC pour le site distant : aucun mot de passe stocké sauf ceux des utilisateurs autorisés.

== Vélocité du sprint (User Stories terminées)
- US07 : 5 points.
- US11 : 2 points.
- US12 : 8 points.
- US13 : 3 points.
- US14 : 3 points.
- US15 : 3 points.
- US17 : 5 points.
- US18 : 8 points.
- US19 : 5 points.

Vélocité totale du sprint : 42 points sur les 42 qui restaient à faire (62 planifiés, dont 20 déjà validés en avance au sprint 1 : US05, US06, US08, US09, US10, US16). Sur l'ensemble du projet : 86 points sur 86.

== Sprint retrospective
Points positifs :
- Toutes les user stories du projet sont terminées et validées le 07/12, au Site 1 comme à l'Agence 1.
- Une méthode commune et réutilisable : script de démarrage qui vérifie avant d'agir et écrit un log sur le poste (Office, RSAT, jeux), GPO créées par script puis vérifiées en GUI, comme le professeur les contrôle.
- Diagnostiquer avant de corriger : les logs (installeur d'Office, journal « Group Policy Files », `Get-Acl`) ont donné la cause exacte de chaque problème au lieu de tâtonner.
- Revue croisée du travail : en vérifiant la console MMC et le retrait des jeux d'une collègue, on a trouvé et corrigé des défauts avant la démonstration.
- Sécurité cohérente sur tout le projet : AGDLP respecté (y compris pour les consoles), moindre privilège (ordinateurs en lecture seule sur les sources), scripts signés.
- Entraide entre les sites : basculement DHCP, sauvegardes croisées, autorité de certification commune, document de sécurisation RDP du Site 1 repris à Milan.
- Documentation tenue au jour le jour à partir de l'historique GitHub et des journaux de chaque site.

Points à améliorer :
- Tester chaque GPO sur un vrai client avant de la déclarer terminée : une tâche planifiée sans déclencheur, une commande sans joker et un lien oublié sur l'OU Commerciaux ont été découverts tard.
- Lier une GPO seulement aux OU qu'elle concerne : une GPO ordinateur liée à des OU d'utilisateurs n'a aucun effet et embrouille la lecture.
- Ranger tout ce qu'on produit à un endroit connu de l'équipe (consoles retrouvées dans un profil personnel) et garder le fichier des mots de passe initiaux à jour (délégués absents).
- Préparer les clients de test avec les prérequis (disque assez grand, outils RSAT, accès Internet) : un disque de 14 Go a fait échouer le premier test d'Office.
- Documenter les règles FortiGate dont les serveurs ont besoin : HTTP manquant dans la règle 7, téléchargement d'Office depuis le VLAN 80 toujours inexpliqué.
- Mettre à jour les statuts GitHub au fil de l'eau (\#36 repassé en Todo, \#108 resté ouvert).
