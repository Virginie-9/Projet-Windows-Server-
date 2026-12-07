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
  [/],

  [Dubie Anne-Gaëlle],
  [Avec Théo : préparation du serveur HP, raccordement à l'infrastructure et installation de
   Windows Server 2025 ; cahier de bord du serveur],
  [\#5, \#11, \#12, \#7],
  [\#5, \#11, \#12 faits ; \#7 en cours],
  [/],

  [Quenon Coralie],
  [Nom de domaine `italie.lan` corrigé sur le switch et le routeur de l'Agence 1 ; état des lieux
   du Dell R420 (UEFI, iDRAC Enterprise, PERC H310 Mini) ; iDRAC remis à zéro, mot de passe par
   défaut remplacé et interface réseau de l'iDRAC désactivée ; RAID refait : VD0 `System` en RAID 1
   (2 × 136 Go) pour Windows, VD1 `Data` en RAID 1 (2 × 278 Go) pour NTDS, journaux et SYSVOL,
   un disque de secours global ; installation de Windows Server 2019 Standard et renommage en
   MIL-DC01],
  [\#114, \#115, \#116, \#117, \#118, \#122],
  [Faits],
  [Ancienne configuration RAID et mauvais nom de domaine sur les équipements réseau : RAID
   reconstruit, domaine corrigé avant la promotion],

  [Silva Da Costa Filipe],
  [Planification (cahier des charges, topologie, plan d'adressage) et backlog de l'Agence 1
   (\#114 à \#139) ; réponses du prof (\#139) ; SW2-01 : Fa0/15 en VLAN 80 avec port-security ;
   FortiGate 60F : objets, règle 18 (RDP depuis le VLAN 70), 19 (clients vers MIL-DC01), 20 et 21
   (DC Milan ↔ DC Rome) ; disque `Data` en GPT (`D:`) ; nom MIL-DC01 choisi avec Coralie
   (nommage par ville, modèle ROM-DC01 proposé au Site 1) ; IP 172.20.80.30/24 ; RDP avec NLA ;
   sites AD Rome et Milan créés sur le DC de Rome avec le Site 1],
  [\#139, \#124, \#119, \#122, \#121, \#125, \#16],
  [Faits],
  [Ping et DNS vers le DC de Rome bloqués au dernier saut côté Site 1 (corrigé par le Site 1) ;
   horloge du Dell en 2018, promotion impossible (Kerberos) : heure réglée puis synchronisée sur
   Rome],
)

*Décisions du jour*
- IP du DC racine : 172.16.80.10/24, passerelle 172.16.80.1 (plan d'adressage, VLAN 80).
- Le Site 1 n'a qu'un serveur physique : tous les rôles (AD, DNS, DHCP, fichiers, AD CS,
  sauvegarde) sont sur ROM-DC01 ; le serveur web reste en DMZ.
- RAID de ROM-DC01 : 7 disques, RAID 1 (2 disques) pour le système, RAID 5 (4 disques) pour les
  données, 1 disque de secours global.
- Niveau fonctionnel de la forêt en 2016, à cause du DC de Milan en Windows Server 2019.
- RAID de MIL-DC01 : deux RAID 1 (système ; NTDS, journaux et SYSVOL) et un disque de secours
  global ; iDRAC désactivé sur le réseau.
- Nommage des DC par ville : MIL-DC01 et ROM-DC01 (demande du prof).
- Réplication AD par le tunnel VPN WAN2, WAN1 en secours.
- Politique de mot de passe de 15 caractères par une PSO, la Default Domain Policy étant
  limitée à 14.
- Méthode Scrum : backlog en user stories et sous-issues sur GitHub.

*Questions en attente pour le Product Owner*
- Serveur SMTP pour les alertes de quota : à installer ou à simuler ?
- Téléphones IP : physiques ou simulés ? Le numéro par client se configure-t-il ?

*Réponses du prof à l'Agence 1 (\#139)* : Windows Server 2019 validé sur le Dell R420 ;
réplication AD par le WAN2 ; RODC prévu plus tard sur un PC de l'école.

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
  [/],

  [Dubie Anne-Gaëlle],
  [Avec Théo : niveau fonctionnel 2016 ; tests du contrôleur de domaine (`dcdiag`, `nslookup`) ;
   tâche « time login logout » ; début de la délégation par département et des dossiers partagés],
  [\#14, \#17, \#142, \#31, \#48],
  [\#14, \#17, \#142 faits ; \#31 et \#48 en cours],
  [Réinstallation de ROM-DC01 le matin (forêt reconstruite) : `dcdiag` et `nslookup` faits l'après-midi sur la nouvelle forêt],

  [Quenon Coralie],
  [Script `Get-RHUsers.ps1` qui liste les utilisateurs de l'OU Ressources Humaines ; préparation
   de l'installation d'AD CS, des certificats de signature de code et de la GPO `AllSigned`],
  [\#92, \#80, \#89],
  [\#92 fait ; AD CS préparé],
  [AD CS bloqué par la réinstallation de ROM-DC01 (serveur rendu l'après-midi) : travail
   préparé hors ligne],

  [Silva Da Costa Filipe],
  [Appui au Site 1 pour la réinstallation de ROM-DC01 (listes de vérification : niveau
   fonctionnel 2016, fuseau horaire, source NTP externe sur l'émulateur PDC, redirecteurs DNS),
   avec Théo pour AD DS, DNS et sites AD ; Windows Update sur MIL-DC01 ; promotion de MIL-DC01
   en DC supplémentaire (DNS, catalogue global, site Milan, base sur `D:`) et vérification de la
   réplication dans les deux sens ; DHCP de Milan (VLAN 15, 30, 35, relais du FortiGate 60F) ;
   poste MIL-PC01 joint au domaine ; RDP réservé aux admins],
  [\#13, \#15, \#16, \#138, \#126 à \#129, \#130 à \#133, \#125],
  [Faits (VLAN 35 configuré, non testé)],
  [Promotion refusée avec `ITALIE\filipe.costa` (format UPN utilisé) ; DHCP jeté par IP Source
   Guard (option 82 désactivée sur le 60F) ; DNS fixe d'un ancien labo sur la VM cliente ;
   session avancée Hyper-V réservée aux admins ; carte USB du PC admin en APIPA],
)

*Décisions du jour*
- PSO Direction : 20 caractères, complexité, priorité 10, appliquée au groupe `GG_Direction`
  (plus prioritaire que `PSO_Employes`).
- Le DC de Milan est un contrôleur de domaine secondaire du domaine italie.lan ; le RODC
  reste à traiter à part (\#137).
- AD CS : autorité de certification racine d'entreprise installée sur ROM-DC01 (serveur unique
  du Site 1).
- ROM-DC01 réinstallé le 02/12 (forêt reconstruite) : fuseau horaire, source NTP externe sur
  l'émulateur PDC et redirecteurs DNS vérifiés avant de promouvoir MIL-DC01.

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
  [/],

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
   les postes avec un compte d'administration ; fond d'écran noir sur le client (image en cache, réglé en vidant le cache) ; dossiers de redirection non créés (droits NTFS manquants pour Domain Users sur la racine) ; « copies » d'une GPO qui changeaient toutes ensemble (c'étaient des liens vers la même GPO)],

  [Quenon Coralie],
  [AD CS sur ROM-DC01 : AC racine d'entreprise, modèles Code Signing et Web Server publiés,
   sauvegarde de l'AC dans `C:\Backup_CA` ; certificat de signature de code de Théo, puis un
   certificat par membre (3 sur ROM-DC01, 2 sur MIL-DC01) ; signature et vérification
   (`Get-AuthenticodeSignature`) des scripts de l'équipe (script RH, `Deploiement_AD_Italie`,
   `Config_DHCP_Rome`, horaires de connexion, partages, délégation, import, filtrage FSRM)],
  [\#80, \#84, \#85, \#86, \#91, \#89, \#93],
  [\#80 à \#86 et \#91 faits ; \#89 et \#93 en cours],
  [Un seul membre avait un certificat (droits d'inscription donnés sur le modèle) ; chaque script
   ajouté ou modifié doit être signé à nouveau avant `AllSigned`],

  [Silva Da Costa Filipe],
  [Démonstration de la réplication dans les deux sens ; DNS inverse (DHCP en « Always
   dynamically update », service DHCP dans la règle 19) ; basculement DHCP : relations Milan-Rome
   et Rome-Milan en hot standby (réserve 5 %, MCLT 1 h), TCP 647 ouvert, relais vers les deux
   serveurs des deux côtés, test Rome → Milan validé ; sauvegardes de MIL-DC01 : Windows Server
   Backup vers le partage caché `Sauvegardes_Milan$` sur ROM-DC01, test de restauration (SHA256
   identiques), script `Sauvegarde_MIL-DC01.ps1` planifié chaque nuit à 01:00 (3 versions) ;
   plan de sauvegarde],
  [\#134, \#135, \#136],
  [Faits, en review],
  [Tunnel WAN2 tombé à 09:56 (câble du Site 1 sur le mauvais port de SW3-01, rétabli à 10:04,
   bascule automatique sur WAN1) ; `repadmin` refusé sans PowerShell admin ; une seule version
   gardée sur un partage (script à dossiers datés) ; premier lancement manuel interrompu],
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
- Basculement DHCP entre les deux DC, en hot standby : chaque site est actif pour ses propres
  étendues et sert de secours à l'autre (réserve 5 %, MCLT 1 h).
- Sauvegardes croisées hors site : MIL-DC01 sauvegarde sur ROM-DC01 (`Sauvegardes_Milan$`),
  ROM-DC01 doit sauvegarder sur MIL-DC01 (`BackupRome$`, \#90).
- Un certificat de signature de code par membre de l'équipe.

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
  [/],

  [Dubie Anne-Gaëlle],
  [Validation par le PO de l'environnement des employés (GPO menu Démarrer, fond d'écran,
   redirection de Documents, panneau de configuration et invite de commande, tests
   `gpupdate`/`gpresult` à 13:17), des dossiers partagés, de la délégation et des horaires de
   connexion ; GPO par OU, groupes restreints et console MMC restreinte en cours],
  [\#58 (\#59, \#60, \#64, \#65, \#68), \#48, \#31 (\#38), \#142, \#62, \#66, \#36],
  [Validés ; \#62, \#66 et \#36 en cours],
  [`gpresult /scope computer` refusé hors invite de commandes administrateur ; RSAT impossible à installer sur le client (erreur 0x80072f8f, réglé côté FortiGate) ; copie des consoles dans NETLOGON refusée depuis le client (à faire sur le DC) ],

  [Quenon Coralie],
  [GPO `AllSigned` sur le domaine : certificats publics Code Signing des membres dans les
   Éditeurs approuvés, stratégie « scripts signés uniquement » ; tests : script RH signé exécuté,
   copie non signée refusée ; validation par le PO de l'AC et des scripts signés ; DNSSEC :
   étude du fonctionnement (ZSK, KSK, DNSKEY, RRSIG, DS, NSEC3, Key Master, retrait), configuration
   en attente],
  [\#89 (\#95), \#80, \#108],
  [\#80 et \#89 validés ; \#108 en préparation],
  [Export du `.cer` impossible sur MIL-DC01 (certificat demandé depuis la session de chaque
   membre) ; certificats répartis sur deux DC ; DNSSEC à coordonner avec toute l'équipe],

  [Silva Da Costa Filipe],
  [Sauvegarde planifiée de 01:00 réussie (AD marqué sauvegardé) ; sécurisation RDP selon le
   document du Site 1 (GPO « SEC - RDP NLA », RDP limité au VLAN 70, audit 4624/4625) ;
   verrouillage de compte 5 essais / 15 min dans la Default Domain Policy avec le Site 1 ;
   redirecteurs DNS de MIL-DC01, baux de Milan à 8 h ; basculement DHCP Milan → Rome validé ;
   site web SVP-01 (Apache) en DMZ : certificat de l'AC d'entreprise, HTTPS et redirection 301,
   `www` en CNAME, règle 24 Site 1 → DMZ avec IPS ; chiffrement SMB obligatoire et SMB1 supprimé ;
   corbeille AD vérifiée à Milan ; RODC préparé (site « Turin », portable de l'école) ; guide de
   démonstration ; validation par le PO de Milan et du site web],
  [\#97 (\#99 à \#107), \#121, \#125, \#126, \#130, \#134, \#137],
  [\#97 et Milan validés ; \#134 en review ; \#137 préparé],
  [Verrouillage resté à 0 (`gpupdate` sur l'émulateur PDC) ; `www` introuvable (cache négatif,
   réplication + `Clear-DnsClientCache`) ; avertissement de certificat dû à l'inspection du
   FortiGate ; Site 1 sans accès au site (règle 24 ajoutée)],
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
  re-signés après chaque modification ; les certificats publics des membres sont distribués
  dans les Éditeurs approuvés par GPO.
- Verrouillage de compte après 5 échecs pendant 15 min, dans la Default Domain Policy.
- Corbeille AD activée sur toute la forêt (irréversible).
- Chiffrement SMB obligatoire sur MIL-DC01 (clients SMB 3 uniquement), SMB1 supprimé.
- Site web : clé privée générée sur SVP-01 (elle ne quitte pas le serveur), `www` en alias de
  SVP-01, accès du Site 1 vers la DMZ seulement dans ce sens.
- DNSSEC mis en attente jusqu'à la coordination de toute l'équipe.

*Retour du Product Owner*
- Validés : DHCP, PSO, quotas et alertes, GPO de sécurité, AC et scripts signés, GPO de
  l'environnement des employés, dossiers partagés, délégation, serveur de Milan, site web HTTPS.
- Démonstrations de l'Agence 1 prêtes (RDP, DNS, réplication, basculement DHCP).
- Reste pour la VoIP : régler la date et l'heure du téléphone (fait le jour même, \#143).
- À montrer : filtrage des fichiers (\#70), heure du téléphone (\#143), déploiement d'Office (\#71).

== Lundi 07/12/2026 — sprint review 2

#journee(
  [Mairesse Virginie],
  [Avec Anne-Gaëlle, fin de la console MMC restreinte : 8 consoles copiées dans
   `D:\Deploiement\Consoles`, groupe `GDL_Consoles_Delegues_R` (AGDLP), délégation vérifiée sur
   les 8 OU, `GPO_Consoles_Delegues` (console déposée sur le Bureau de chaque délégué) et
   `GPO_Ordinateurs_RSAT` (outils RSAT installés au démarrage), tests avec le délégué de Finances ;
   correction de `GPO_MenuDemarrer` : script de démarrage qui retire Xbox et Solitaire,
   Game Bar désactivée ; préparation des démonstrations ; validation par le PO à 12:12],
  [\#36, \#64, \#70, \#71, \#143],
  [Tout validé (Done)],
  [Copie dans NETLOGON refusée ; délégués absents du fichier des mots de passe (mot de passe
   réinitialisé) ; console déposée vide (erreur 0x80070005, corrigé en contexte système) ;
   tâche planifiée Xbox sans déclencheur ; modèle Game DVR absent du serveur (valeur de
   registre posée directement)],

  [Dubois Théo],
  [Sauvegardes de ROM-DC01 terminées : choix de la destination, sauvegarde planifiée de l'état
   du système avec Windows Server Backup, sauvegarde planifiée des données de `D:\Partage`
   (VSS en bonus), test de restauration ; validation par le PO],
  [\#90 (\#96, \#98, \#102, \#106)],
  [Validé (Done)],
  [À compléter],

  [Dubie Anne-Gaëlle],
  [GPO par OU (lecteurs Y: vers le dossier du département, Z: vers Commun) et groupes restreints
   (`GG_Informatique_Systemes` administrateur local des postes) terminés ; console MMC
   restreinte et retrait des jeux finalisés avec Virginie ; validation par le PO],
  [\#58 (\#62, \#66, \#64), \#31 (\#36)],
  [Validé (Done)],
  [À compléter],

  [Quenon Coralie],
  [DNSSEC sur italie.lan : signature de la zone et relevé des paramètres (KSK, ZSK, algorithme,
   rollover), ancres de confiance et réplication vers Milan, tests côté client
   (`Resolve-DnsName -Type DNSKEY / RRSIG`, nom inexistant), procédure de retrait ; cahier de bord
   de SVP-03 ; validation par le PO],
  [\#108 (\#110 à \#113), \#120],
  [Sous-tâches validées ; \#108 encore ouverte sur GitHub],
  [À compléter],

  [Silva Da Costa Filipe],
  [RODC pour le site de Milan ; sauvegardes de SVP-03 (tâche System State vers le NAS, copie et
   test de restauration) ; cahier de bord de SVP-03 ; validation par le PO],
  [\#137, \#134 (\#135, \#136), \#120],
  [Validé (Done)],
  [À compléter],
)

*Décisions du jour*
- Consoles des délégués dans `D:\Deploiement\Consoles` (pas dans NETLOGON, réservé aux scripts
  d'ouverture de session) ; lecture par `GDL_Consoles_Delegues_R`, qui contient les 8 groupes
  de délégués (AGDLP).
- Console déposée par une préférence de GPO avec ciblage par groupe : chaque délégué reçoit sa
  console sur n'importe quel poste ; copie faite avec le compte de l'ordinateur.
- Outils RSAT installés sur tous les PC de l'OU Ordinateurs : on ne sait pas sur quel poste un
  délégué se connecte, et les outils seuls ne donnent aucun droit.
- Jeux retirés par un script de démarrage (pour tous les utilisateurs du poste), plutôt que par
  une tâche planifiée ; « Turn off Microsoft consumer experiences » n'agit que sur les éditions
  Entreprise et Éducation.
#pagebreak()
*Retour de la sprint review*
- Validées le 07/12 : filtrage des fichiers, déploiement d'Office, heure du téléphone IP, console
  MMC restreinte, GPO par OU et groupes restreints, sauvegardes de Rome, DNSSEC (sous-tâches),
  RODC et sauvegardes de Milan, cahier de bord de SVP-03, documentation (\#1, \#7).
- Toutes les user stories du projet sont terminées.

= Points ouverts

#petit(table(
  columns: (auto, 2fr, 0.8fr, 1.2fr),
  table.header([Ouvert le], [Point], [Qui], [Statut]),
  [01/12/2026], [Confirmer sur quel switch est branché ROM-DC01 (`show standby brief`) et
   inverser si besoin les distances des routes 80/81 sur le FortiGate], [Virginie, Théo], [Résolu le 03/12 (SWL3-1 Gi1/0/36)],
  [01/12/2026], [Placer NTDS et SYSVOL sur le RAID 1 (le cours déconseille le RAID 5 pour la base AD)], [Théo], [Ouvert],
  [01/12/2026], [Désigner les employés de Milan (groupe `GG_Utilisateurs_Milan`)], [Agence 1], [Ouvert],
  [01/12/2026], [Règles FortiGate miroirs côté Agence 1 pour la réplication AD], [Agence 1], [Résolu (règles 20 et 21 du 60F, 800 et 801 du 60E ; TCP 647 ajouté le 03/12)],
  [03/12/2026], [Faire confirmer par le Product Owner l'usage de smtp4dev pour les alertes de quota (\#9)], [Virginie], [Résolu le 04/12 (quotas validés avec smtp4dev)],
  [03/12/2026], [Remettre à 60 min le délai entre deux alertes FSRM après la démonstration], [Virginie], [Ouvert],
  [03/12/2026], [Ajouter l'IP 172.16.70.53 à l'ACL d'administration des switches], [Théo], [Ouvert],
  [03/12/2026], [Recopier les résultats de `dcdiag` et `nslookup` dans le cahier de bord (\#17)], [Anne-Gaëlle], [Ouvert],
  [03/12/2026], [Corriger E: en D: dans les issues \#11 et \#50], [Théo, Anne-Gaëlle], [Ouvert],
  [04/12/2026], [GPO par OU (\#62) : remettre les liens de l'OU Direction, créer les GPO `GPO_Lecteurs_<Département>` des 7 autres départements, tester Y: et Z:], [Anne-Gaëlle], [Résolu (validé le 07/12)],
  [04/12/2026], [Groupes restreints (\#66) : `GG_Informatique_Systemes` absent des Administrateurs locaux du client (nom du groupe en anglais)], [Anne-Gaëlle], [Résolu (validé le 07/12)],
  [04/12/2026], [Console MMC restreinte (\#36) : tester la console RH sur un client avec le compte délégué], [Anne-Gaëlle], [Résolu le 07/12 (testé avec le délégué de Finances, consoles déployées par GPO)],
  [04/12/2026], [Jeux Xbox encore présents sur les autres postes : tester la tâche immédiate de la GPO (\#64)], [Anne-Gaëlle], [Résolu le 07/12 (tâche remplacée par un script de démarrage)],
  [04/12/2026], [Trouver pourquoi ROM-DC01 (VLAN 80) ne télécharge pas les sources d'Office (règle 802, inspection, SD-WAN, Delivery Optimization)], [Virginie], [Ouvert],
  [04/12/2026], [Sauvegarde des serveurs de Rome (\#90) : destination, état du système, données, test de restauration], [Théo], [Résolu (validé le 07/12)],
  [04/12/2026], [Autoriser le VLAN 60 dans la règle 805 pour joindre le second serveur NTP (DC de Milan)], [Virginie], [Ouvert],
  [04/12/2026], [Passer \#71, \#75 et \#77 en In review sur GitHub], [Virginie], [Résolu (validés le 07/12)],
  [04/12/2026], [Avertissement de certificat sur le site web : inspection HTTPS du FortiGate (mode « Protecting SSL Server » non appliqué)], [Filipe], [Ouvert],
  [04/12/2026], [DNSSEC sur italie.lan : configuration à coordonner avec toute l'équipe], [Coralie], [Résolu (sous-tâches validées le 07/12 ; fermer \#108 sur GitHub)],
  [04/12/2026], [RODC : installer `TUR-RODC01` sur le portable de l'école (site « Turin »)], [Filipe], [Résolu (validé le 07/12)],
  [07/12/2026], [Lier la GPO du panneau de configuration et de l'invite de commande (\#65) à l'OU Commerciaux, oubliée], [Anne-Gaëlle], [Ouvert],
  [07/12/2026], [`GPO_MenuDemarrer` : ne garder que le lien sur l'OU Ordinateurs et désactiver sa partie utilisateur (vide)], [Anne-Gaëlle], [Ouvert],
  ..vides(4, n: 1),
))
