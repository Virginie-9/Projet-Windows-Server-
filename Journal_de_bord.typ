#import "@local/heh-template:1.0.0": *

#show: heh-document.with(
  campus-config-fn: campus.dst-config,
  document-config-fn: config.default-document-config.with(
    title: "Journal de bord de l'équipe",
    description: "Projet Windows Server — Forêt 3, Italie.lan (Site 1 Rome et Agence 1 Milan)",
    formation: "Bachelier en Informatique",
    orientation: "Orientation Télécommunications et Réseaux",
    year: "2026 - 2027",
    authors: (
      ("Dubie Anne-Gaëlle", "anne-gaelle.dubie@std.heh.be"),
      ("Dubois Théo", "theo.dubois@std.heh.be"),
      ("Mairesse Virginie", "virginie.mairesse@std.heh.be"),
      ("Quenon Coralie", "coralie.quenon@std.heh.be"),
      ("Silva Da Costa Filipe", "americofilipe.silvadacosta@std.heh.be"),
    ),
  ),
)

// Correctif d'affichage : le modèle HEH met chaque tableau dans une `box`, qui ne
// peut pas se couper entre deux pages (les longs tableaux étaient tronqués).
// On redessine chaque tableau en grille dans un `block` sécable, avec les mêmes
// couleurs, coins arrondis et l'en-tête répété en haut de chaque page.
#show table: it => {
  let conv(c) = {
    if c.func() == table.header { grid.header(..c.children.map(conv)) }
    else if c.func() == table.cell { let f = c.fields(); let b = f.remove("body"); grid.cell(..f, b) }
    else { c }
  }
  show grid.cell.where(y: 0): set text(white, weight: "bold")
  block(radius: 5pt, clip: true, breakable: true, grid(
    columns: it.columns, inset: it.inset, gutter: 2pt, fill: it.fill,
    stroke: it.stroke, align: it.align,
    ..it.children.map(conv),
  ))
}

// Tableaux larges : texte un peu plus petit pour tenir en A4 portrait
#let petit(body) = {
  set text(size: 9pt)
  body
}

// Lignes vides à remplir à la main (n lignes de c colonnes)
#let vides(c, n: 2) = range(c * n).map(_ => [~])

// Tableau d'une journée : une ligne par personne
#let journee(..lignes) = petit(table(
  columns: (auto, 1.7fr, 0.5fr, 0.6fr, 1fr),
  table.header([Membre], [Ce qui a été fait], [Issue], [Statut], [Problèmes / blocages]),
  ..lignes,
))

Ce journal suit le travail de toute l'équipe, jour par jour. Il complète les cahiers de bord
des serveurs (ROM-DC01 et MIL-DC01), qui détaillent chaque intervention technique, et le
rapport Scrum, qui suit les sprints.

= Équipe et organisation

#table(
  columns: (auto, auto, auto, 1fr),
  table.header([Membre], [Site], [GitHub], [Rôle Scrum]),
  [Mairesse Virginie], [Site 1 (Rome)], [Virginie-9], [Scrum Master],
  [Dubois Théo], [Site 1 (Rome)], [Adnyx], [Admin systèmes],
  [Dubie Anne-Gaëlle], [Site 1 (Rome)], [anne-gaelle7134], [Admin systèmes],
  [Quenon Coralie], [Agence 1 (Milan)], [CoralieQUE], [Admin systèmes],
  [Silva Da Costa Filipe], [Agence 1 (Milan)], [PandaHero42], [Admin systèmes],
)

- Product Owner : M. Pietrzak.
- Suivi des tâches : projet GitHub « Planning Windows-Server » (dépôt `Projet-Windows-Server-`).
- Serveurs : ROM-DC01 (HPE ProLiant DL320 Gen11, Windows Server 2025, 172.16.80.10), DC racine
  de la forêt Italie.lan ; MIL-DC01 (Dell PowerEdge R420, Windows Server 2019, 172.20.80.30).

#table(
  columns: (auto, auto, 1fr),
  table.header([Sprint], [Dates], [Objectif]),
  [Sprint 1], [01/12 → jeudi 03/12 (review)],
  [Socle : réseau serveurs prêt, DC racine opérationnel, annuaire structuré, employés importés],
  [Sprint 2], [04/12 → lundi 07/12 (review)],
  [Services aux employés (DHCP, partages, GPO, sauvegardes) et sécurité (PKI, scripts signés, HTTPS, DNSSEC)],
)

= Journal

== Mardi 01/12/2026 — début du projet et du sprint 1

#journee(
  [Mairesse Virginie],
  [Analyse du cahier des charges et découpage en 19 user stories avec sous-tâches (backlog GitHub) ;
   VLAN 80 Serveurs sur le FortiGate : routes, objets, règles 800 à 803, appliqué et vérifié ;
   export de la liste d'employés n°5 en CSV ; script PowerShell `Deploiement_AD_Italie.ps1`
   (structure de l'annuaire + import des employés) ; structure du cahier de bord et du rapport Scrum],
  [\#1, \#4, \#8, \#18, \#25],
  [Fait (script AD : écrit, non testé)],
  [11 listes dans le fichier employés (résolu : liste n°5) ; route principale du VLAN 80 encore par SWL3-2],

  [Dubois Théo],
  [VLAN 80 Serveurs sur les switches ; avec Anne-Gaëlle : préparation du serveur HP (UEFI,
   Secure Boot, TPM, RAID, partitions GPT), raccordement à l'infrastructure et installation de
   Windows Server 2025 en anglais ; justification des niveaux de RAID ; cahier de bord du serveur],
  [\#3, \#5, \#11, \#12, \#141, \#7],
  [\#3, \#5, \#11, \#12 faits ; \#141 et \#7 en cours],
  [À compléter],

  [Dubie Anne-Gaëlle],
  [Avec Théo : préparation du serveur HP, raccordement à l'infrastructure et installation de
   Windows Server 2025 ; cahier de bord du serveur],
  [\#5, \#11, \#12, \#7],
  [\#5, \#11, \#12 faits ; \#7 en cours],
  [À compléter],

  [Quenon Coralie],
  [Préparation matérielle et nettoyage du serveur Dell R420 ; effacement des configurations
   (Lifecycle Controller / iDRAC) ; installation de Windows Server 2019 en anglais ;
   initialisation des disques en GPT ; renommage du serveur ; configuration réseau du serveur
   avec Filipe ; début du cahier de bord du serveur de Milan],
  [\#114, \#115, \#117, \#118, \#119, \#121, \#122, \#120],
  [\#117 à \#122 faits ; \#114, \#115 et \#120 en cours],
  [À compléter],

  [Silva Da Costa Filipe],
  [Switch SW2-01 et règles du FortiGate 60F pour le serveur de Milan ; configuration réseau du
   serveur avec Coralie ; bureau à distance sécurisé ; effacement iDRAC avec Coralie ;
   IP statique et DNS primaire pointant vers Rome],
  [\#124, \#121, \#125, \#115, \#123],
  [\#124, \#121, \#125 faits ; \#123 en cours],
  [À compléter],
)

*Décisions du jour*
- IP du DC racine : 172.16.80.10/24, passerelle 172.16.80.1 (plan d'adressage, VLAN 80).
- Le Site 1 n'a qu'un serveur physique : tous les rôles (AD, DNS, DHCP, fichiers, AD CS,
  sauvegarde) sont sur ROM-DC01 ; le serveur web reste en DMZ.
- RAID de ROM-DC01 : 7 disques, RAID 1 (2 disques) pour le système, RAID 5 (4 disques) pour les
  données, 1 disque de secours global.
- Niveau fonctionnel de la forêt en 2016, à cause du DC de Milan en Windows Server 2019.
- Réplication AD par le tunnel VPN WAN2, WAN1 en secours.
- Politique de mot de passe de 15 caractères par une PSO, la Default Domain Policy étant
  limitée à 14.
- Méthode Scrum : backlog en user stories et sous-issues sur GitHub.

*Questions en attente pour le Product Owner*
- Serveur SMTP pour les alertes de quota : à installer ou à simuler ?
- Téléphones IP : physiques ou simulés ? Le numéro par client se configure-t-il ?

== Mercredi 02/12/2026

#journee(
  [Mairesse Virginie],
  [Exécution de `Deploiement_AD_Italie.ps1` sur ROM-DC01 : OU, groupes AGDLP, redircmp,
   `PSO_Employes`, import des 242 employés, responsables et délégués ; PSO Direction
   (20 caractères) ajoutée au script, appliquée à `GG_Direction` et vérifiée ;
   préparation du DHCP (analyse de la configuration des 4 switches, premiers scripts)],
  [\#18 à \#30, \#33, \#42 à \#45, \#32],
  [Annuaire et PSO faits ; DHCP en préparation],
  [—],

  [Dubois Théo],
  [Avec Filipe : installation d'AD DS et promotion de ROM-DC01 (nouvelle forêt italie.lan),
   DNS (zone intégrée, zones inverses, redirecteurs), sites AD (Rome, Milan, sous-réseaux) ;
   avec Anne-Gaëlle : niveau fonctionnel 2016 ; justification des RAID terminée],
  [\#13, \#15, \#16, \#14, \#141],
  [Faits],
  [À compléter],

  [Dubie Anne-Gaëlle],
  [Avec Théo : niveau fonctionnel 2016 ; tests du contrôleur de domaine (`dcdiag`, `nslookup`) ;
   tâche « time login logout » ; début de la délégation par département et des dossiers partagés],
  [\#14, \#17, \#142, \#31, \#48],
  [\#14, \#17, \#142 faits ; \#31 et \#48 en cours],
  [À compléter],

  [Quenon Coralie],
  [Fin de la préparation du serveur Dell R420 (nettoyage, effacement iDRAC, reconstruction du
   RAID) ; script qui liste les utilisateurs de l'OU RH ; début de l'autorité de certification
   (AD CS) sur ROM-DC01],
  [\#114, \#115, \#116, \#92, \#80],
  [\#114 à \#116 terminés, \#92 fait ; \#80 en cours],
  [À compléter],

  [Silva Da Costa Filipe],
  [Avec Théo : AD DS, DNS et sites AD de Rome ; à Milan : IP statique et DNS vers Rome,
   installation d'AD DS, promotion en contrôleur de domaine secondaire, vérification de la
   réplication avec Rome ; DHCP de Milan (étendues, options 003/006/015, relais sur le
   FortiGate 60F) et premier poste joint au domaine],
  [\#13, \#15, \#16, \#123, \#126 à \#129, \#130 à \#133],
  [Faits],
  [À compléter],
)

*Décisions du jour*
- PSO Direction : 20 caractères, complexité, priorité 10, appliquée au groupe `GG_Direction`
  (plus prioritaire que `PSO_Employes`).
- Le DC de Milan est un contrôleur de domaine secondaire du domaine italie.lan ; le RODC
  reste à traiter à part (\#137).
- AD CS : autorité de certification racine d'entreprise installée sur ROM-DC01 (serveur unique
  du Site 1).

== Jeudi 03/12/2026 — sprint review 1

#journee(
  [Mairesse Virginie],
  [DHCP de Rome : VLAN 60 voix et relais DHCP sur les 4 switches, règles et routes du FortiGate
   (accès AD entre sites, VLAN invités), retrait du port-security avec les scripts de Théo,
   script `Config_DHCP_Rome.ps1` (3 étendues), tests avec 2 PC et un téléphone Polycom ;
   quotas FSRM : smtp4dev en local, adresses e-mail des responsables, script
   `Config_Quotas_FSRM.ps1` (26 quotas hard), test 80/90/100 % ; documentation],
  [\#32 (\#34, \#37, \#39, \#40, \#41, \#140), \#55 (\#57, \#61, \#63, \#67, \#69), \#7],
  [Faits, en attente de validation],
  [Câblage de SWL3-2 à refaire ; autorisation DHCP réservée aux Enterprise Admins ; téléphone
   sans serveur SIP (appel entrant seulement) ; responsables sans adresse e-mail],

  [Dubois Théo],
  [Scripts de retrait du port-security pour les 4 switches ; sauvegardes de ROM-DC01 avec
   Windows Server Backup (destination, état du système, données de `D:\Partage`, test de
   restauration)],
  [\#90 (\#96, \#98, \#102, \#106)],
  [Non terminées : \#90 remis en Backlog et repris par Théo le 04/12],
  [À compléter],

  [Dubie Anne-Gaëlle],
  [Délégation par département et test avec un compte délégué ; dossiers partagés (partage
   racine, arborescence, permissions NTFS, test des profils d'accès) ; postes joints au domaine
   et ouverture de session ; GPO menu Démarrer, fond d'écran, redirection de Documents,
   panneau de configuration et invite de commande ; début des GPO par OU, groupes restreints et
   tests `gpupdate`/`gpresult`],
  [\#31, \#35, \#38, \#48, \#50 à \#56, \#46, \#47, \#49, \#52, \#59, \#60, \#64, \#65,
   \#62, \#66, \#68],
  [Faits ; \#62, \#66 et \#68 en cours],
  [Les comptes importés doivent changer leur mot de passe à la première connexion : joindre
   les postes avec un compte d'administration],

  [Quenon Coralie],
  [AD CS sur ROM-DC01 : AC racine d'entreprise, modèles Code Signing et Web Server publiés,
   sauvegarde de l'AC ; certificat de signature de code délivré à l'administrateur ; début de la
   signature des scripts et de la GPO AllSigned],
  [\#80, \#84, \#85, \#86, \#91, \#89, \#93, \#95],
  [\#80 à \#86 et \#91 faits ; \#89, \#93, \#95 en cours],
  [À compléter],

  [Silva Da Costa Filipe],
  [Sauvegardes du serveur de Milan (état du système vers le NAS, copie et test de
   restauration) ; RODC pour le site de Milan],
  [\#134, \#135, \#136, \#137],
  [En cours],
  [À compléter],
)

*Décisions du jour*
- DHCP : bail de 4 h pour le VLAN invités, 8 h pour les autres VLAN ; options 003/006/015 au
  niveau des étendues ; DNS publics pour les invités ; pas d'option 150 (propre à Cisco, le
  téléphone est un Polycom SIP).
- HSRP : track et preempt delay ajoutés sur les VLAN 20 et 80, sans authentification.
- Port-security retiré des ports d'accès (il bloquait aux changements de machine), conservé
  sur le port de ROM-DC01.
- Alertes de quota : smtp4dev comme serveur SMTP de test, accessible uniquement en local ;
  e-mail aux responsables du département ou du sous-département, à l'administrateur pour
  Direction et Commun.
- Les données partagées sont sur `D:\Partage` (pas de volume E:).

*Retour de la sprint review*
- Validation des user stories par le Product Owner prévue le 04/12 ; toutes les tâches
  terminées sont en « In review » sur GitHub d'ici là.

== Vendredi 04/12/2026 — validations du PO, début du sprint 2

#journee(
  [Mairesse Virginie],
  [Validation par le PO du DHCP, des PSO et des quotas (11:23) ; filtrage des fichiers :
   script `Config_Filtrage_FSRM.ps1` signé (liste blanche Office et images, filtre actif sur
   `D:\Partage`) et tests ; date et heure du téléphone IP (options DHCP 042 et 002 sur le VLAN 60) ;
   dépannage de l'erreur RSAT d'un client (HTTP ajouté à la règle FortiGate 7) ; déploiement
   d'Office : partage caché `Deploiement$`, `GPO_Ordinateurs_Office`, Office LTSC 2024 par
   l'Office Deployment Tool et un script de démarrage, test réussi sur un client à 17:19],
  [\#32, \#42, \#55, \#70 (\#73, \#76, \#78), \#143, \#71 (\#72, \#74, \#75, \#77)],
  [\#32, \#42, \#55 validés ; \#70, \#143 et \#71 terminés et testés (In review)],
  [Téléchargement d'Office bloqué depuis le serveur (fait depuis un PC du VLAN 70) ; premier
   client avec un disque trop petit (code 17004) ; faute de frappe sur le 2#super[e] serveur NTP],

  [Dubois Théo],
  [Validation par le PO des GPO de sécurité (NLA pour RDP sur l'OU Serveurs, verrouillage de
   compte, audit des connexions, justification) et de la justification des RAID ; reprise de la
   sauvegarde des serveurs (12:02)],
  [\#79 (\#81, \#83, \#87, \#88), \#141, \#90],
  [\#79 et \#141 validés ; \#90 à faire (Backlog)],
  [À compléter],

  [Dubie Anne-Gaëlle],
  [Validation par le PO de l'environnement des employés (GPO menu Démarrer, fond d'écran,
   redirection de Documents, panneau de configuration et invite de commande, tests
   `gpupdate`/`gpresult` à 13:17), des dossiers partagés, de la délégation et des horaires de
   connexion ; GPO par OU, groupes restreints et console MMC restreinte en cours],
  [\#58 (\#59, \#60, \#64, \#65, \#68), \#48, \#31 (\#38), \#142, \#62, \#66, \#36],
  [Validés ; \#62, \#66 et \#36 en cours],
  [À compléter],

  [Quenon Coralie],
  [Validation par le PO de l'autorité de certification et des scripts signés (certificat de
   signature de code, script RH signé, GPO AllSigned) et de l'installation du serveur de Milan ;
   début de DNSSEC sur la zone italie.lan (11:27)],
  [\#80, \#89 (\#91, \#92, \#93, \#95), \#117, \#108 (\#110)],
  [\#80, \#89, \#117 validés ; \#108 en cours],
  [À compléter],

  [Silva Da Costa Filipe],
  [Validation par le PO du serveur de Milan (réseau, bureau à distance, DC secondaire,
   réplication, DHCP, poste joint) ; site web de la société en HTTPS (VM IIS en DMZ, certificat
   Web Server, redirection HTTP vers HTTPS, enregistrement `www`, IP virtuelle et règle avec IPS
   sur le FortiGate, durcissement, test depuis l'extérieur) validé vers 15:20 ; sauvegardes de
   SVP-03 en review, RODC en cours],
  [\#121, \#125, \#126, \#130, \#97 (\#99 à \#107), \#134, \#137],
  [\#97 et Milan validés ; \#134 en review ; \#137 en cours],
  [À compléter],
)

*Décisions du jour*
- Filtrage des fichiers en liste blanche : tout est bloqué sauf les fichiers Office et les
  images ; les fichiers Office avec macros (`.docm`, `.xlsm`, `.pptm`) sont refusés.
- Heure des téléphones IP par les options DHCP 042 (NTP sur les deux DC) et 002.
- Office : plus de paquet MSI depuis 2019, donc Office LTSC 2024 (licence en volume, français,
  64 bits) installé par l'Office Deployment Tool depuis un script de démarrage de GPO ;
  sources dans `D:\Deploiement`, hors du filtrage de `D:\Partage`, en lecture pour les
  ordinateurs du domaine ; Office non activé (pas de KMS).
- Les scripts PowerShell sont signés avec le certificat de signature de code (GPO AllSigned) et
  re-signés après chaque modification.

*Retour du Product Owner*
- Validés : DHCP, PSO, quotas et alertes, GPO de sécurité, AC et scripts signés, GPO de
  l'environnement des employés, dossiers partagés, délégation, serveur de Milan, site web HTTPS.
- Reste pour la VoIP : régler la date et l'heure du téléphone (fait le jour même, \#143).
- À montrer : filtrage des fichiers (\#70), heure du téléphone (\#143), déploiement d'Office (\#71).

= Points ouverts

#petit(table(
  columns: (auto, 1fr, auto, auto),
  table.header([Ouvert le], [Point], [Qui], [Statut]),
  [01/12/2026], [Confirmer sur quel switch est branché ROM-DC01 (`show standby brief`) et
   inverser si besoin les distances des routes 80/81 sur le FortiGate], [Virginie, Théo], [Résolu le 03/12 (SWL3-1 Gi1/0/36)],
  [01/12/2026], [Placer NTDS et SYSVOL sur le RAID 1 (le cours déconseille le RAID 5 pour la base AD)], [Théo], [Ouvert],
  [01/12/2026], [Désigner les employés de Milan (groupe `GG_Utilisateurs_Milan`)], [Agence 1], [Ouvert],
  [01/12/2026], [Règles FortiGate miroirs côté Agence 1 pour la réplication AD], [Agence 1], [Ouvert],
  [03/12/2026], [Faire confirmer par le Product Owner l'usage de smtp4dev pour les alertes de quota (\#9)], [Virginie], [Résolu le 04/12 (quotas validés avec smtp4dev)],
  [03/12/2026], [Remettre à 60 min le délai entre deux alertes FSRM après la démonstration], [Virginie], [Ouvert],
  [03/12/2026], [Ajouter l'IP 172.16.70.53 à l'ACL d'administration des switches], [Théo], [Ouvert],
  [03/12/2026], [Recopier les résultats de `dcdiag` et `nslookup` dans le cahier de bord (\#17)], [Anne-Gaëlle], [Ouvert],
  [03/12/2026], [Corriger E: en D: dans les issues \#11 et \#50], [Théo, Anne-Gaëlle], [Ouvert],
  [04/12/2026], [Trouver pourquoi ROM-DC01 (VLAN 80) ne télécharge pas les sources d'Office (règle 802, inspection, SD-WAN, Delivery Optimization)], [Virginie], [Ouvert],
  [04/12/2026], [Sauvegarde des serveurs de Rome (\#90) : destination, état du système, données, test de restauration], [Théo], [Ouvert],
  [04/12/2026], [Autoriser le VLAN 60 dans la règle 805 pour joindre le second serveur NTP (DC de Milan)], [Virginie], [Ouvert],
  [04/12/2026], [Passer \#71, \#75 et \#77 en In review sur GitHub], [Virginie], [Ouvert],
  ..vides(4, n: 1),
))