#import "@local/heh-template:1.0.0": *

#show: heh-document.with(
  campus-config-fn: campus.dst-config,
  document-config-fn: config.default-document-config.with(
    title: "Carnet de bord – ROM-DC01",
    description: "Projet Windows Server — Serveur unique du Site 1 (Rome), forêt Italie.lan",
    formation: "Bachelier en Informatique",
    orientation: "Orientation Télécommunications et Réseaux",
    year: "2026 - 2027",
    authors: (
      ("Dubie Anne-Gaëlle", "anne-gaelle.dubie@std.heh.be"),
      ("Dubois Théo", "theo.dubois@std.heh.be"),
      ("Mairesse Virginie", "virginie.mairesse@std.heh.be"),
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

Serveur unique du Site 1 (Rome), contrôleur de domaine racine de la forêt Italie.lan.
Projet Windows Server, HEH 2026-2027.

= Fiche signalétique

Format demandé par le cahier des charges, pré-rempli avec les valeurs connues au
01/12/2026. Les valeurs « à confirmer » se corrigent ici dès qu'elles sont validées.

#table(
  columns: (auto, 1fr),
  table.header([Champ], [Valeur]),
  [Nom du serveur], [ROM-DC01],
  [Nom du domaine], [Italie.lan],
  [Nom de la forêt], [Italie.lan (Forêt 3)],
  [Site AD de ce DC], [Rome],
  [Rôle dans la forêt], [Contrôleur de domaine racine, catalogue global],
  [IPv4 / masque], [172.16.80.10 / 24 (plage serveurs .2 à .99 du plan d'adressage)],
  [Passerelle], [172.16.80.1 (IP virtuelle HSRP du VLAN 80)],
  [DNS], [127.0.0.1 au départ ; une fois Milan en ligne : 172.20.80.30 puis 127.0.0.1],
  [VLAN / port], [VLAN 80 Serveurs, SWL3-1 Gi1/0/36 (confirmé le 03/12/2026, port-security conservé sur ce port)],
  [Système], [Windows Server 2025, en anglais],
  [Niveau fonctionnel], [Forêt et domaine en Windows Server 2016 (DC de Milan en 2019)],
  [DC partenaire], [Milan, MIL-DC01, Windows Server 2019, 172.20.80.30, réplication par le VPN WAN2 (WAN1 en secours) ; partenaire de basculement DHCP (relations Rome-Milan et Milan-Rome)],
  [Équipe], [Mairesse Virginie, Dubois Théo, Dubie Anne-Gaëlle],
)

= Matériel, stockage et rôles

Tout le Site 1 tient sur ce serveur physique : chaque rôle installé s'ajoute ici avec sa date.

#table(
  columns: (auto, 1fr),
  table.header([Élément], [Valeur]),
  [Matériel], [HPE ProLiant DL320 Gen11],
  [Firmware], [UEFI, Secure Boot et TPM activés (\#11, 01/12/2026)],
  [RAID], [7 disques : RAID 1 sur 2 disques (système), RAID 5 sur 4 disques (données), 1 disque de secours global (Global Hot Spare) — voir la section RAID],
  [C:], [Windows et rôles],
  [D:], [NTDS, SYSVOL, journaux AD, données partagées (`D:\Partage` : FSRM, quotas, filtrage) et sources de déploiement (`D:\Deploiement`, partage caché `Deploiement$`, hors du filtrage)],
)

#table(
  columns: (1fr, 0.7fr, 0.7fr, 1.2fr),
  table.header([Rôle/feature], [Installé le], [Par], [User story]),
  [AD DS], [02/12/2026], [Théo, Filipe], [US02 (\#13)],
  [DNS], [02/12/2026], [Théo, Filipe], [US02 (\#15)],
  [DHCP], [03/12/2026], [Virginie], [US07 (\#32)],
  [File Server Resource Manager], [03/12/2026], [Virginie], [US10 (\#55, \#57)],
  [AD CS], [03/12/2026], [Coralie], [US16 (\#84)],
  [Windows Server Backup], [Prévu], [Théo], [US15 (\#90, encore en Backlog au 04/12/2026)],
)

= Journal des interventions

Une ligne par intervention, la plus récente en haut. La colonne _Preuve_ renvoie à une
capture ou un export horodaté rangé dans le dossier des preuves.

#petit(table(
  columns: (auto, 0.9fr, 0.8fr, 2fr, 1.2fr, 1.2fr),
  table.header([Date et heure], [Qui], [US / tâche], [Ce qui a été fait], [Résultat], [Preuve]),
  [04/12/2026],
  [Anne-Gaëlle],
  [\#58 (\#64)],
  [Jeux Xbox (applications Windows) retirés avec PowerShell sur le client de test ; tâche immédiate (compte SYSTEM) ajoutée dans une GPO pour les autres postes],
  [Retirés sur le client de test ; GPO à tester sur un autre poste],
  [Captures PowerShell],

  [04/12/2026],
  [Anne-Gaëlle],
  [\#31 (\#36)],
  [8 consoles MMC (une par OU de département) en mode utilisateur, accès limité, une seule fenêtre ; copiées dans NETLOGON depuis le DC],
  [Consoles créées ; test sur un client avec le délégué à faire],
  [Issue \#36],

  [04/12/2026],
  [Anne-Gaëlle],
  [\#58 (\#66)],
  [`GPO_​AdminsLocaux` (groupes restreints) : `GG_​Informatique_​Systemes` membre des Administrateurs locaux des postes de l'OU Ordinateurs],
  [GPO appliquée (`gpresult`), mais le groupe n'apparaît pas encore dans les Administrateurs du client : en cours],
  [Captures `gpresult`, `lusrmgr​.msc`],

  [04/12/2026],
  [Anne-Gaëlle],
  [\#58 (\#62)],
  [`GPO_​Lecteurs_​Direction` : Y: vers le dossier du département, Z: vers Commun (préférences, mappage de lecteurs) ; GPO des 7 autres départements à créer par copie],
  [En cours],
  [Issue \#62],

  [04/12/2026 17:19],
  [Virginie],
  [\#71 (\#77)],
  [Test sur un nouveau client Windows 10 (disque de 30 Go) joint au domaine, dans l'OU Ordinateurs : au démarrage, le script de `GPO_​Ordinateurs_​Office` lance l'installation depuis `\\​ROM-DC01\​Deploiement$`],
  [Début 17:17:36, fin 17:19:34, code 0 ; `WINWORD​.EXE` présent ; Office LTSC Professionnel Plus 2024 fr-fr],
  [`C:\​Windows\​Temp\​Office​Install_​GPO​.log`, `gpresult /r`],

  [04/12/2026 16:22],
  [Virginie],
  [\#71 (\#77)],
  [Premier test sur un client (DESKTOP-9KUPRAN) : la GPO lance bien le script et l'installeur lit les sources sur le partage],
  [Échec, code 17004 (erreur 30179 dans le log) : disque du client trop petit, voir Incidents],
  [Logs `DESKTOP-9KUPRAN-​20261204-​1622*​.log`],

  [04/12/2026 16:06],
  [Virginie],
  [\#71 (\#72)],
  [Sources d'Office LTSC 2024 (version 16.0.17932.21140, 64 bits, français) téléchargées avec l'ODT depuis un PC du VLAN 70 (14:58 à 16:04), puis copiées dans `D:\​Deploiement\​Office\​Office` par le partage],
  [3,49 Go sur le serveur, tous les fichiers stream, `.cab` et `.cat` présents ; `Domain Computers` en lecture (RX) hérité],
  [`Get-ChildItem`, `icacls`],

  [04/12/2026 15:20],
  [Filipe],
  [\#97 (\#99 à \#107)],
  [Site web de la société en HTTPS sur SVP-01 (Apache) en DMZ : clé et demande de certificat générées sur SVP-01, certificat signé par `italie-ROM-DC01-CA` (modèle Web Server, 2 ans), HTTPS et redirection 301 de HTTP vers HTTPS, enregistrements DNS `SVP-01` (A et PTR) et `www` (CNAME) dans la zone italie.lan, règle FortiGate 24 « Site1-to-DMZ-Web » avec IPS, durcissement (TLS 1.2 minimum, pare-feu, pas de RDP depuis le WAN), test depuis l'extérieur],
  [Validé par le professeur (issues fermées)],
  [Issues \#97 à \#107],

  [04/12/2026 15:10],
  [Virginie],
  [\#71 (\#75)],
  [Ajout du script de démarrage `\\​ROM-DC01\​Deploiement$\​Office\​install_​office​.bat` dans `GPO_​Ordinateurs_​Office` (Computer Configuration) ; partie utilisateur de la GPO désactivée],
  [Rapport GPMC : script en Startup, SyncForegroundPolicy activé, MaxGPOScriptWait = 0, User settings disabled],
  [Onglet Settings de GPMC],

  [04/12/2026 14:43],
  [Virginie],
  [\#71 (\#72)],
  [Office Deployment Tool 16.0.20527.20150 (site Microsoft) extrait dans `D:\​Deploiement\​Office` ; création de `configuration​.xml` (ProPlus2024Volume, canal PerpetualVL2024, fr-fr, sans Teams/Lync ni OneDrive, installation silencieuse) et de `install_​office​.bat`],
  [`setup​.exe`, `configuration​.xml`, `install_​office​.bat` en place ; le téléchargement lancé depuis le serveur ne reçoit rien (voir Incidents)],
  [`Get-ChildItem D:\​Deploiement\​Office`],

  [04/12/2026 14:15],
  [Virginie],
  [\#71 (\#74, \#75)],
  [Dossier `D:\​Deploiement\​Office` (héritage coupé : Administrators et SYSTEM en contrôle total, `Domain Computers` en lecture) et partage caché `Deploiement$` (lecture pour Authenticated Users) ; GPO `GPO_​Ordinateurs_​Office` créée, liée à l'OU Ordinateurs, avec SyncForegroundPolicy = 1 et MaxGPOScriptWait = 0],
  [Partage et GPO vérifiés (`Get-SmbShare`, `Get-GPInheritance`)],
  [Sorties des commandes],

  [04/12/2026 13:17],
  [Anne-Gaëlle],
  [\#58 (\#68)],
  [Tests des GPO avec `gpupdate /force` et `gpresult /r` sur un client],
  [GPO appliquées ; validé par le professeur],
  [Issue \#68],

  [04/12/2026 12:02],
  [Virginie],
  [\#32 (\#143)],
  [Date et heure du téléphone IP : options DHCP 042 (serveurs NTP 172.16.80.10 et 172.20.80.30) et 002 (décalage horaire) sur l'étendue du VLAN 60, répliquées vers Milan par le basculement DHCP ; vérification de `w32tm` sur le DC],
  [Le téléphone affiche la bonne date et la bonne heure],
  [Sortie `Get-Dhcp​Server​v4​Option​Value`, photo du téléphone],

  [04/12/2026 11:28],
  [Professeur (PO)],
  [\#32, \#42, \#55, \#79, \#80, \#89, \#31, \#58],
  [Sprint review : validation du DHCP (\#140), des PSO, des quotas et alertes, des GPO de sécurité de Théo (NLA pour RDP sur l'OU Serveurs \#81, verrouillage de compte \#83, audit des connexions \#87, justification \#88), de l'AC et des scripts signés de Coralie (\#80, \#89, GPO AllSigned \#95), des GPO d'Anne-Gaëlle (\#59, \#60, \#64, \#65) et de la délégation (\#38)],
  [Issues passées en Done],
  [Historique GitHub],

  [04/12/2026 11:27],
  [Coralie],
  [\#108 (\#110)],
  [DNSSEC passé en In progress : étude du fonctionnement (ZSK, KSK, DNSKEY, RRSIG, DS, NSEC3, Key Master, ancres de confiance, procédure de retrait) ; la zone italie.lan n'est pas encore signée],
  [Configuration en attente de coordination avec l'équipe],
  [Issues \#108, \#110],

  [04/12/2026 09:16],
  [Virginie],
  [\#70 (\#73, \#76, \#78)],
  [Script `Config_​Filtrage_​FSRM​.ps1`, signé avec le certificat de signature de code (stratégie AllSigned) : groupe de fichiers « Italie - Tout sauf Office et images » (Include `*`, Exclude 35 types Office et images), modèle de filtre actif avec événement, filtre appliqué à `D:\​Partage`],
  [`.docx` et `.png` acceptés ; `.txt`, renommage en `.exe` et `.docm` refusés ; événements 8215],
  [Sortie du script, Observateur d'événements, commentaire de \#78],

  [04/12/2026],
  [Coralie],
  [\#89 (\#95)],
  [`GPO_​Scripts_​AllSigned` sur le domaine : certificats publics Code Signing des membres (`.cer`, sans clé privée) dans les Éditeurs approuvés, stratégie d'exécution « scripts signés uniquement »],
  [`Get-ExecutionPolicy -List` : MachinePolicy en AllSigned ; script RH signé exécuté, copie non signée refusée],
  [Captures PowerShell],

  [04/12/2026],
  [Site 1, Filipe],
  [\#79 (\#83)],
  [Verrouillage de compte dans la Default Domain Policy : 5 essais, 15 min, remise à zéro après 15 min ; `gpupdate` sur ROM-DC01 (émulateur PDC, qui applique les stratégies de compte) puis réplication forcée vers MIL-DC01],
  [Testé avec un compte jetable],
  [Sortie `net accounts`],

  [04/12/2026],
  [Site 1],
  [—],
  [Activation de la corbeille AD sur ROM-DC01 (maître d'attribution des noms) : irréversible, pour toute la forêt],
  [Activée ; réplication et activation vérifiées sur MIL-DC01 par Filipe],
  [Centre d'administration Active Directory],

  [04/12/2026],
  [Filipe],
  [—],
  [Basculement DHCP : test dans le sens Milan → Rome ; baux des étendues de Milan passés à 8 h et répliqués sur ROM-DC01 (`Invoke-Dhcp​Server​v4​Failover​Replication`)],
  [ROM-DC01 sert les clients de Milan quand le DHCP de MIL-DC01 est arrêté : secours validé dans les deux sens],
  [JDB de l'Agence 1],

  [03/12/2026 16:36],
  [Anne-Gaëlle],
  [\#58 (\#62, \#66)],
  [GPO par OU et GPO groupes restreints (administrateurs locaux) en cours],
  [En cours],
  [Issues \#62, \#66],

  [03/12/2026 16:35],
  [Anne-Gaëlle],
  [\#58 (\#65)],
  [GPO qui interdit le panneau de configuration et l'invite de commande, avec une exception pour le département Informatique],
  [Fait],
  [Issue \#65],

  [03/12/2026],
  [Théo],
  [US15 (\#90 : \#96, \#98, \#102, \#106)],
  [Sauvegardes avec Windows Server Backup : choix de la destination, sauvegarde planifiée de l'état du système du DC (AD, DNS, DHCP), sauvegarde planifiée des données de `D:\Partage` (VSS en bonus), test de restauration],
  [Pas encore réalisé : US remise en Backlog et reprise par Théo le 04/12 à 12:02],
  [Issues \#96 à \#106],

  [03/12/2026 15:52],
  [Virginie],
  [\#69],
  [Test du quota de `Finances\​Comptabilite` (100 Mo) avec `fsutil file createnew` : 85 Mo, puis 6 Mo, puis 10 Mo et 9 Mo ; fichiers de test supprimés ensuite],
  [E-mail à 80 % ; e-mail et événement 12325 à 90 % ; écriture refusée au-delà (Error 112) avec e-mail et événement à 100 %],
  [Captures smtp4dev et Observateur d'événements (source SRMSVC)],

  [03/12/2026 15:47],
  [Virginie],
  [\#55 (\#61, \#67)],
  [Script `Config_​Quotas_​FSRM​.ps1` (`-WhatIf` puis `-ModeDemo`) : 2 modèles hard (500 Mo, 100 Mo) avec seuils 80/90/100 %, 26 quotas sur `D:\Partage`, destinataires lus dans l'AD],
  [26 quotas sur 26, tous Hard, seuils 80/90/100, bon destinataire par dossier],
  [Sortie de la partie 5 du script, log sur le Bureau],

  [03/12/2026 15:42],
  [Virginie],
  [\#67],
  [Attribut mail des 17 responsables (groupes `GG_​Responsables_​*`) renseigné à partir de leur UPN, après un `-WhatIf`],
  [17 adresses `prenom​.nom@​italie​.lan`],
  [Sortie `Get-ADUser -Properties mail`],

  [03/12/2026 15:37],
  [Virginie],
  [\#63],
  [Configuration SMTP de FSRM (`Set-FsrmSetting`, serveur `localhost`, expéditeur `fsrm@italie.lan`) et e-mail de test FSRM],
  [E-mail de test reçu dans smtp4dev],
  [Capture smtp4dev],

  [03/12/2026 15:33],
  [Virginie],
  [\#63],
  [Installation de smtp4dev 3.16.1 (version stable, GitHub officiel) dans `C:\​Tools\​smtp4dev`, `Allow​Remote​Connections` à false, service Windows `Smtp4dev`],
  [Service Running, écoute uniquement sur 127.0.0.1 et ::1 ; e-mail de test reçu],
  [Sortie `Get-Net​TCPConnection`, capture smtp4dev],

  [03/12/2026],
  [Virginie],
  [\#57],
  [Installation du rôle File Server Resource Manager],
  [Rôle installé],
  [Sortie `Get-Windows​Feature FS-Resource-Manager`],

  [03/12/2026 14:42],
  [Anne-Gaëlle],
  [\#58 (\#60)],
  [Partage de redirection et GPO de redirection du dossier Documents],
  [Fait],
  [Issue \#60],

  [03/12/2026 14:42],
  [Anne-Gaëlle],
  [\#46 (\#47, \#49, \#52)],
  [Postes clients joints au domaine italie.lan, arrivée vérifiée dans l'OU Ordinateurs, ouverture de session avec un employé importé],
  [Fait],
  [Issues \#47, \#49, \#52],

  [03/12/2026 14:42],
  [Anne-Gaëlle],
  [\#48 (\#56)],
  [Test de chaque profil d'accès aux dossiers partagés avec un compte réel],
  [Fait],
  [Issue \#56],

  [03/12/2026 14:39],
  [Virginie],
  [\#32 (\#140)],
  [Tests DHCP : deux PC dans le VLAN 20 et un téléphone Polycom SoundPoint IP 330 sur SWL2-1 ; appel de test depuis MicroSIP],
  [Baux 172.16.20.20 et .21 (PC), 172.16.60.20 (téléphone) ; appel PC vers téléphone réussi],
  [Sortie `Get-Dhcp​Serverv4Lease`, captures],

  [03/12/2026 14:00],
  [Anne-Gaëlle],
  [\#58 (\#59)],
  [GPO fond d'écran de la société],
  [Fait],
  [Issue \#59],

  [03/12/2026 13:53],
  [Anne-Gaëlle],
  [\#58 (\#64)],
  [GPO menu Démarrer : retrait des jeux et applications inutiles],
  [Fait],
  [Issue \#64],

  [03/12/2026 12:12],
  [Coralie],
  [\#89 (\#91)],
  [Délivrance d'un certificat de signature de code à l'administrateur],
  [Certificat délivré],
  [Issue \#91],

  [03/12/2026 11:33],
  [Virginie],
  [\#32 (\#34, \#37, \#39)],
  [Script `Config_​DHCP_​Rome​.ps1` : rôle DHCP, autorisation dans l'AD, 3 étendues (VLAN 10 invités, VLAN 20 utilisateurs, VLAN 60 voix), exclusions .1 à .19, options 003/006/015 au niveau des étendues],
  [Exécuté avec le compte Administrateur du domaine ; 3 étendues actives, serveur autorisé],
  [Sortie du script et de la partie vérification],

  [03/12/2026],
  [Virginie],
  [\#32],
  [Retrait du port-security sur SWL2-1 et SWL2-2 (scripts de Théo vérifiés et simplifiés) ; conservé sur SWL3-1 Gi1/0/36 (port du DC)],
  [Ports réactivés, plus de blocage au changement de machine],
  [Sorties `show port-security`],

  [03/12/2026 11:25],
  [Coralie],
  [US16 (\#86)],
  [Sauvegarde de l'autorité de certification : clé privée dans un fichier `.p12` protégé par mot de passe et base de l'AC, dans `C:\​Backup_CA`],
  [Sauvegarde faite],
  [Issue \#86],

  [03/12/2026 11:13],
  [Coralie],
  [US16 (\#85)],
  [Publication des modèles de certificats Code Signing et Web Server],
  [Modèles publiés],
  [Issue \#85],

  [03/12/2026 10:52],
  [Anne-Gaëlle],
  [\#31 (\#38)],
  [Test avec un compte délégué, dans son OU et en dehors],
  [Le délégué n'agit que sur son département],
  [Issue \#38],

  [03/12/2026 10:06],
  [Virginie],
  [\#32 (\#41)],
  [FortiGate : route du VLAN 81 via SWL3-1 (distance 10), groupe de services `GRP_AD_CLIENTS`, règles 804 (Agence 1 vers DC Rome) et 805 (VLAN 20 vers DC Milan), routes et règle 810 du VLAN 10 invités vers Internet],
  [Appliqué et vérifié],
  [Export de la configuration du FortiGate de 10:00, `script_​FW_​DHCP_​AD_​Site1​.txt`],

  [03/12/2026 09:40],
  [Virginie],
  [\#32 (\#40)],
  [Switches : VLAN 60 voix sur les 4 switches (STP, HSRP sur SWL3-1/SWL3-2, trunks, voice VLAN sur les ports d'accès), relais DHCP (`ip helper-address 172.16.80.10`) sur les VLAN 10, 20 et 60, track et preempt delay HSRP ajoutés sur les VLAN 20 et 80],
  [HSRP actif sur SWL3-1, en attente sur SWL3-2],
  [`Etape1_​Switches_​VLAN60_​Relais​.txt`, sorties `show standby brief`],

  [03/12/2026 09:40],
  [Anne-Gaëlle],
  [\#48 (\#50, \#51, \#53, \#54)],
  [Dossiers partagés : vérification du volume de données, partage racine (seul le dossier parent est partagé), arborescence départements / sous-départements / Commun, permissions NTFS par groupes (héritage désactivé, Direction en lecture/écriture partout)],
  [Fait],
  [Issues \#50 à \#54],

  [03/12/2026 09:40],
  [Anne-Gaëlle],
  [\#31 (\#35)],
  [Délégation par département : Assistant Délégation de contrôle sur chaque OU de département (réinitialisation des mots de passe, appartenance aux groupes)],
  [Fait],
  [Issue \#35],

  [03/12/2026 09:12],
  [Coralie],
  [US16 (\#80, \#84)],
  [Installation d'AD CS sur ROM-DC01 : autorité de certification racine d'entreprise],
  [AC installée],
  [Issue \#84],

  [03/12/2026],
  [Filipe],
  [\#134 à \#136],
  [Partage caché `Sauvegardes_​Milan$` sur ROM-DC01, accès restreint au compte ordinateur `MIL-DC01$` : destination hors site des sauvegardes de MIL-DC01 (tâche planifiée chaque nuit à 01:00, 3 versions gardées)],
  [Sauvegarde manuelle (12,6 Go) puis planifiée du 04/12 à 01:00 réussies ; restauration d'un fichier testée (SHA256 identiques)],
  [JDB de l'Agence 1],

  [03/12/2026],
  [Filipe, Site 1],
  [\#32],
  [Basculement DHCP : relation Rome-Milan (étendues de Rome, ROM-DC01 actif, MIL-DC01 en secours) et Milan-Rome (étendues de Milan, MIL-DC01 actif), mode hot standby, réserve 5 %, MCLT 1 h ; TCP 647 ouvert (règles 800 et 801 du 60E, 20 et 21 du 60F) ; relais `ip helper-address` vers les deux serveurs sur SWL3-1 et SWL3-2],
  [Test Rome → Milan : DHCP de ROM-DC01 arrêté, PC de Rome servi par MIL-DC01 (bail d'1 h = MCLT)],
  [Console DHCP (onglet Failover), `ipconfig /all`],

  [03/12/2026],
  [Coralie],
  [\#89 (\#91, \#93)],
  [Certificat de signature de code pour chaque membre (droits d'inscription sur le modèle Code Signing ; 3 sur ROM-DC01, 2 sur MIL-DC01) ; signature avec `Set-Authenticode​Signature` des scripts de l'équipe : `Get-RHUsers​.ps1`, `Deploiement_​AD_​Italie_​V2​.ps1`, `Config_​DHCP_​Rome​.ps1`, `login_​time_​conf​.ps1`, `partage_​de_​fichiers​.ps1`, `role_​perm_​delegue​.ps1`, `admin_​setup​.ps1`, script d'import, `Config_​Filtrage_​FSRM​.ps1`],
  [`Get-Authenticode​Signature` : Status Valid sur chaque script],
  [Sortie de la commande],

  [02/12/2026 16:35],
  [Virginie],
  [US06 (\#45)],
  [Vérification de la PSO Direction avec `Get-ADUser​Resultant​Password​Policy` sur un membre de `GG_Direction`],
  [`PSO_Direction` appliquée],
  [Sortie de la commande],

  [02/12/2026 16:17],
  [Coralie],
  [\#92],
  [Script qui liste les utilisateurs de l'OU Ressources Humaines (exigence du cahier des charges)],
  [Écrit],
  [Issue \#92],

  [02/12/2026 15:59],
  [Anne-Gaëlle],
  [\#142],
  [Tâche « time login logout » (horaires de connexion et de déconnexion)],
  [Fait],
  [Issue \#142],

  [02/12/2026 15:40],
  [Virginie],
  [US03, US04, US06 (\#18 à \#29, \#33, \#42 à \#44)],
  [Ajout de la PSO Direction (`PSO_Direction`, 20 caractères, priorité 10, appliquée à `GG_Direction`) dans `Deploiement_​AD_​Italie​.ps1` (version 1.1), puis exécution du script sur le DC : OU, groupes AGDLP, redircmp, `PSO_Employes`, import des employés, responsables et délégués],
  [OU, groupes, PSO et utilisateurs créés],
  [`Deploiement_​AD_​Italie​.ps1`, transcript],

  [02/12/2026 14:46],
  [Théo, Filipe],
  [US02 (\#15)],
  [DNS : zone intégrée à l'AD, zones inverses, redirecteurs vers Internet],
  [Fait],
  [Issue \#15],

  [02/12/2026 14:46],
  [Théo],
  [\#141],
  [Justification des niveaux de RAID choisis],
  [Rédigée],
  [Issue \#141, section RAID],

  [02/12/2026 13:39],
  [Théo, Filipe],
  [US02 (\#13)],
  [Installation d'AD DS et promotion : nouvelle forêt italie.lan, mot de passe DSRM, NTDS et SYSVOL sur D:],
  [Contrôleur de domaine racine en service],
  [Issue \#13],

  [02/12/2026 13:39],
  [Théo, Anne-Gaëlle],
  [US02 (\#14)],
  [Niveau fonctionnel de la forêt et du domaine fixé à Windows Server 2016 (DC de Milan en 2019)],
  [Fait],
  [Issue \#14],

  [02/12/2026 13:39],
  [Théo, Filipe],
  [US02 (\#16)],
  [Sites AD : Default-First-Site-Name renommé en Rome, site Milan créé, sous-réseaux 172.16.0.0/16 (Rome) et 172.20.0.0/16 (Milan), lien Rome-Milan répliqué toutes les 15 min (déjà fait le 01/12 sur l'ancienne forêt, refait sur la nouvelle)],
  [Fait],
  [Issue \#16],

  [02/12/2026 13:39],
  [Anne-Gaëlle],
  [US02 (\#17)],
  [Tests du contrôleur de domaine : `dcdiag`, `nslookup` interne et externe],
  [Voir la section Tests et preuves],
  [Issue \#17],

  [02/12/2026 matin],
  [Site 1, Filipe],
  [US02],
  [Réinstallation de ROM-DC01 et reconstruction de la forêt italie.lan (serveur rendu l'après-midi) ; listes de vérification de Filipe avant et après la promotion : niveau fonctionnel 2016, fuseau horaire, source NTP externe sur l'émulateur PDC, redirecteurs DNS],
  [Forêt reconstruite ; MIL-DC01 promu ensuite (heure synchronisée sur ROM-DC01, écart 0,0007 s)],
  [JDB de l'Agence 1],

  [01/12/2026 16:20],
  [Virginie],
  [US03, US04 (\#18, \#25)],
  [Script PowerShell unique `Deploiement_​AD_​Italie​.ps1` : 28 OU, groupes globaux et de domaine local (AGDLP), redircmp, PSO 15 caractères, import des 242 employés, 17 responsables, vérification finale],
  [Écrit ; à tester en `-WhatIf` sur le DC une fois promu],
  [`Deploiement_​AD_​Italie​.ps1`],

  [01/12/2026 15:20],
  [Virginie],
  [\#4],
  [Vérification sur le FortiGate des routes 80/81 et des règles 800 à 803],
  [Script appliqué en entier ; route principale encore via SWL3-2],
  [Sorties `show firewall policy` 800 à 803 et table de routage],

  [01/12/2026 14:40],
  [Théo, Anne-Gaëlle],
  [\#5, \#11],
  [Préparation du serveur HP et raccordement à l'infrastructure : UEFI, Secure Boot et TPM activés, RAID configuré sur le contrôleur, partitions GPT (C: système et rôles, D: NTDS/SYSVOL/journaux et données partagées)],
  [Fait (issues fermées)],
  [Issues \#5 et \#11, section RAID],

  [01/12/2026 14:40],
  [Théo, Anne-Gaëlle],
  [US02 (\#12)],
  [Installation de Windows Server 2025 en anglais, renommage du serveur, IP fixe],
  [Fait (issue fermée)],
  [Issue \#12],

  [01/12/2026 13:42],
  [Équipe (Rome et Milan)],
  [\#6],
  [Validation avec l'Agence 1 : rôle et OS de chaque serveur, emplacement du RODC, noms, IP],
  [Validé (issue fermée)],
  [Issue \#6],

  [01/12/2026 11:50],
  [Virginie],
  [\#8],
  [Export de l'onglet Liste5 de Employés.xlsx (forêt 3) en CSV UTF-8, séparateur point-virgule],
  [242 employés, identique à l'Excel],
  [`Employes_​Liste5​.csv`],

  [01/12/2026 11:43],
  [Théo],
  [\#3],
  [Création du VLAN 80 Serveurs sur les switches],
  [Fait (issue fermée)],
  [Issue \#3],

  [01/12/2026 11:37],
  [Virginie],
  [US02],
  [Choix de l'IP du DC : 172.16.80.10/24, passerelle 172.16.80.1],
  [Conforme au plan d'adressage],
  [Section 1],

  [01/12/2026],
  [Virginie],
  [\#4],
  [Script FortiGate VLAN 80 : routes 80/81, objets, services AD, règles 800 (DC Rome → DC Milan), 801 (retour), 802 (VLAN 80 → Internet), 803 (RDP depuis le PC admin)],
  [Appliqué],
  [`script_​VLAN80_​Site1​.txt`],

  ..vides(6),
))

= Tests et preuves

Une ligne par critère d'acceptation du backlog : c'est ce tableau qu'on montre en sprint
review pour faire valider une story.

#petit(table(
  columns: (auto, 1.8fr, 1.4fr, 1.3fr, auto, 1.1fr),
  table.header([US], [Test], [Résultat attendu], [Résultat obtenu], [Date], [Preuve]),
  [US02], [`dcdiag` sur le DC], [Aucun test en échec], [À recopier depuis \#17 (Anne-Gaëlle)], [02/12/2026], [Issue \#17],
  [US02],
  [`nslookup` d'un nom interne et d'un nom Internet depuis un client],
  [Les deux répondent],
  [À recopier depuis \#17 (Anne-Gaëlle)], [02/12/2026], [Issue \#17],
  [US04],
  [Compter les comptes créés par le script],
  [Autant que de lignes dans le fichier Employés],
  [], [], [],
  [US06],
  [`Get-ADUser​Resultant​Password​Policy` sur un membre de Direction],
  [La PSO de 20 caractères s'applique],
  [`PSO_Direction` appliquée (\#45)],
  [02/12/2026],
  [Sortie `Get-ADUser​Resultant​Password​Policy`],
  [US07],
  [Un PC du VLAN 20 reçoit une adresse par DHCP],
  [Adresse dans 172.16.20.20 à .254, passerelle .1, DNS des deux DC],
  [172.16.20.20 et 172.16.20.21],
  [03/12/2026],
  [`Get-Dhcp​Serverv4Lease`],
  [US07],
  [Le téléphone IP reçoit une adresse dans le VLAN voix],
  [Adresse dans 172.16.60.0/24],
  [172.16.60.20 (Polycom SoundPoint IP 330)],
  [03/12/2026],
  [`Get-Dhcp​Serverv4Lease`],
  [US07],
  [Appel du PC (MicroSIP) vers le téléphone],
  [Le téléphone sonne],
  [Réussi (l'appel dans l'autre sens échoue : pas de serveur SIP)],
  [03/12/2026],
  [Capture],
  [US10],
  [E-mail de test FSRM],
  [E-mail reçu par le serveur SMTP],
  [Reçu dans smtp4dev],
  [03/12/2026],
  [Capture smtp4dev],
  [US10],
  [Remplir `Finances\​Comptabilite` à 85 %],
  [E-mail au responsable],
  [E-mail à `jil​.comes@​italie​.lan`],
  [03/12/2026],
  [Capture smtp4dev],
  [US10],
  [Remplir à 91 %],
  [E-mail et événement dans le journal],
  [E-mail et événement 12325 (Warning, SRMSVC)],
  [03/12/2026],
  [Captures smtp4dev et journal],
  [US10],
  [Écrire au-delà de 100 Mo],
  [Écriture refusée, e-mail et événement],
  [Error 112 ; e-mail et événement 12325 à 100 %],
  [03/12/2026],
  [Captures],
  [US07],
  [Le téléphone IP affiche la date et l'heure],
  [Heure correcte, reçue par NTP],
  [Correcte après les options 042 et 002],
  [04/12/2026],
  [Photo du téléphone],
  [US10],
  [Copier un `.docx` et un `.png` dans `D:\​Partage`],
  [Acceptés],
  [Acceptés],
  [04/12/2026],
  [Sortie PowerShell],
  [US10],
  [Copier un `.txt`, un fichier renommé en `.exe` et un `.docm`],
  [Refusés, événement dans le journal],
  [Refusés (accès refusé), événements 8215],
  [04/12/2026],
  [Observateur d'événements],
  [\#71],
  [`gpresult /r /scope computer` sur un client de l'OU Ordinateurs],
  [`GPO_​Ordinateurs_​Office` appliquée],
  [Appliquée (DESKTOP-9KUPRAN)],
  [04/12/2026],
  [Capture `gpresult`],
  [\#71],
  [Redémarrer un client neuf joint au domaine],
  [Office installé automatiquement au démarrage],
  [Code 0 en 2 min, `WINWORD​.EXE` présent, Office LTSC Pro Plus 2024 dans Paramètres > Applications],
  [04/12/2026],
  [`Office​Install_​GPO​.log`, captures],
  [US02],
  [Créer un objet à Milan et en supprimer un à Rome],
  [Changements visibles sur l'autre DC],
  [Réplication dans les deux sens (`repadmin /syncall /AeP`, `/showobjmeta`)],
  [03/12/2026],
  [Sorties `repadmin`],
  [US07],
  [Arrêter le DHCP de ROM-DC01 et renouveler le bail d'un PC de Rome],
  [Le PC est servi par MIL-DC01],
  [Bail d'1 h reçu de MIL-DC01],
  [03/12/2026],
  [`ipconfig /all`],
  [US07],
  [Arrêter le DHCP de MIL-DC01 et renouveler le bail d'un PC de Milan],
  [Le PC est servi par ROM-DC01],
  [Validé],
  [04/12/2026],
  [JDB de l'Agence 1],
  [US14],
  [Échouer 5 fois l'ouverture de session d'un compte jetable],
  [Compte verrouillé 15 min],
  [Verrouillé],
  [04/12/2026],
  [JDB de l'Agence 1],
  [US17],
  [Lancer le script RH signé, puis une copie non signée],
  [Le signé s'exécute, la copie est refusée],
  [Conforme],
  [04/12/2026],
  [Captures PowerShell],
  [US18],
  [Ouvrir `http://www.italie.lan` depuis un poste du Site 1],
  [Redirection vers HTTPS, page de la société],
  [Conforme (avertissement de certificat dû à l'inspection du FortiGate)],
  [04/12/2026],
  [Navigateur, `openssl s_client`],
  [US12],
  [Ouvrir une session avec un employé],
  [Fond d'écran de la société],
  [Conforme],
  [03/12/2026],
  [Capture du bureau],
  [US12],
  [Ouvrir le menu Démarrer d'un employé],
  [Pas de jeux ni d'applications inutiles],
  [Conforme (jeux Xbox : tâche immédiate à tester sur les autres postes)],
  [03/12/2026],
  [Capture du menu Démarrer],
  [US12],
  [Créer un fichier dans Documents avec un employé],
  [Le fichier est dans son dossier sur le partage de redirection],
  [Conforme],
  [03/12/2026],
  [Capture de l'Explorateur sur le serveur],
  [US12],
  [Ouvrir `cmd` et le panneau de configuration avec un employé, puis avec un membre d'Informatique],
  [Refusé pour l'employé, autorisé pour Informatique],
  [Conforme],
  [03/12/2026],
  [Captures du message de blocage],
  [US12],
  [`gpupdate /force` puis `gpresult /r` sur un client],
  [Les GPO de l'utilisateur et de l'ordinateur sont listées],
  [Conforme],
  [04/12/2026 13:17],
  [Capture `gpresult`],
  [US12],
  [Ouvrir une session avec un employé de chaque département (\#62)],
  [Y: = dossier du département, Z: = Commun],
  [En cours],
  [],
  [],
  [US12],
  [`lusrmgr​.msc` sur un client (\#66)],
  [`GG_​Informatique_​Systemes` dans les Administrateurs locaux],
  [En cours],
  [],
  [],
  [US05],
  [Agir avec le délégué RH dans son OU puis dans une autre OU],
  [Autorisé dans son OU, refusé ailleurs],
  [Conforme],
  [03/12/2026],
  [Issue \#38],
  [US05],
  [Ouvrir la console MMC restreinte avec le délégué sur un client (\#36)],
  [Il ne voit que l'OU de son département],
  [À faire],
  [],
  [],
))

= Incidents et dépannage

Chaque problème rencontré, même résolu en cinq minutes : c'est la base de la procédure
de dépannage demandée en livrable.

#petit(table(
  columns: (auto, 1fr, 1fr, 1fr, 1fr, auto),
  table.header([Date], [Symptôme], [Cause trouvée], [Solution], [Commandes utiles], [Statut]),
  [01/12/2026],
  [Route principale du VLAN 80 par SWL3-2 alors que le DC serait sur SWL3-1],
  [Le brief d'origine plaçait le DC sur SWL3-2 ; le câblage a changé depuis],
  [Inverser les distances pour un routage symétrique avec la passerelle HSRP active. Fait le 03/12 : DC confirmé sur SWL3-1 Gi1/0/36, route du VLAN 81 via SWL3-1 en distance 10],
  [`show standby brief` sur SWL3-1],
  [Résolu],

  [01/12/2026 11:50],
  [Employés.xlsx contient 11 onglets de listes différentes],
  [Une liste par forêt],
  [Liste n°5, indiquée pour la forêt 3 dans le tableau des groupes],
  [—],
  [Résolu],

  [03/12/2026],
  [smtp4dev écoute sur toutes les cartes réseau (port 25, IMAP, POP3)],
  [Réglage par défaut : AllowRemoteConnections à true],
  [Passage à false dans le fichier `appsettings.json` de smtp4dev, avant l'installation du service],
  [`Get-Net​TCPConnection -State Listen`],
  [Résolu],

  [03/12/2026],
  [Les responsables n'ont pas d'adresse e-mail (attribut mail vide)],
  [Le script AD ne remplissait pas cet attribut],
  [Attribut mail rempli à partir de l'UPN pour les 17 responsables],
  [`Get-ADGroup​Member -Recursive`, `Set-ADUser -EmailAddress`],
  [Résolu],

  [03/12/2026],
  [Pas d'événement à 100 % lors de la lecture du journal juste après l'écriture refusée],
  [Lecture trop rapide : l'e-mail à 100 % était bien parti],
  [Attendre quelques secondes avant de lire le journal],
  [`Get-WinEvent -FilterHashtable @​{Log​Name=​'Application';​ Provider​Name=​'SRMSVC'}`],
  [Résolu],

  [03/12/2026],
  [`Add-Dhcp​Server​In​DC` refusé avec le compte d'administration habituel],
  [Autoriser un serveur DHCP demande le groupe Administrateurs de l'entreprise (Enterprise Admins)],
  [Script lancé avec le compte Administrateur du domaine racine],
  [`whoami /groups`],
  [Résolu],

  [03/12/2026],
  [Un client ne peut pas rejoindre le domaine avec un compte du script],
  [Les comptes doivent changer leur mot de passe à la première connexion],
  [Joindre le poste au domaine avec un compte d'administration],
  [—],
  [Résolu],

  [03/12/2026],
  [HSRP du VLAN 60 en priorité 80 sur SWL3-2],
  [Gi1/0/1, Gi1/0/2 et Gi1/0/7 de SWL3-2 déconnectés (le track faisait baisser la priorité)],
  [Recâblage de SWL3-2],
  [`show standby brief`, `show interfaces status`],
  [Résolu],

  [03/12/2026],
  [Le téléphone ne peut pas appeler (tonalité occupée)],
  [Téléphone SIP sans serveur SIP où s'enregistrer ; l'option 150 est propre à Cisco],
  [Limite acceptée : appel direct PC vers téléphone seulement],
  [—],
  [Limite],

  [04/12/2026],
  [Code d'erreur `0x80072f8f` à l'installation des outils RSAT sur un client du VLAN 20],
  [La règle FortiGate 7 (LAN vers Internet) n'autorisait pas le HTTP, utilisé par Windows Update pour vérifier les certificats],
  [Ajout du service HTTP dans la règle 7],
  [Journal de trafic du FortiGate],
  [Résolu],

  [04/12/2026],
  [Second serveur NTP de l'option 042 saisi en 172.16.80.30],
  [Faute de frappe (le DC de Milan est en 172.20.80.30)],
  [Option corrigée puis basculement DHCP répliqué],
  [`Invoke-Dhcp​Server​v4​Failover​Replication`],
  [Résolu],

  [04/12/2026 14:47],
  [Téléchargement d'Office lancé depuis ROM-DC01 bloqué (dossier à 0,04 Go, aucun octet reçu sur la carte réseau)],
  [Non trouvée (piste : règle 802 du VLAN 80, inspection ou SD-WAN du FortiGate, Delivery Optimization)],
  [Téléchargement fait depuis un PC du VLAN 70 (environ 56 Mo/min), puis copie vers `Deploiement$` par SMB ; session `net use` et identifiants enregistrés supprimés ensuite],
  [`Get-Net​Adapter​Statistics`, `Get-Delivery​Optimization​Status`],
  [Contourné],

  [04/12/2026 16:22],
  [Office non installé sur le premier client, code 17004 dans `Office​Install_​GPO​.log`],
  [Log de l'installeur : erreur 30179 `Pipeline​Insufficient​DiskSpace`, 4422 Mo requis pour 3161 Mo libres (disque de la VM de 14 Go)],
  [Nouveau client avec un disque de 30 Go ; prérequis noté : 4,5 Go libres sur les postes],
  [`Select-String` sur `C:\​Windows\​Temp\​<machine>-*​.log`],
  [Résolu],

  [04/12/2026],
  [Icône « Office » dans le menu Démarrer d'un client sans Office],
  [Application « Office » (hub Microsoft 365) préinstallée dans Windows 10, pas la suite Office],
  [Preuve de l'installation par `WINWORD​.EXE` et le log du script, pas par cette icône],
  [`Test-Path`],
  [Expliqué],

  [04/12/2026],
  [Entrée `ITALIE\​virginie​.mairesse` en contrôle total sur `D:\​Deploiement`],
  [Ajoutée par l'Explorateur Windows (bouton « Continuer » de l'UAC à l'ouverture du dossier)],
  [Laissée en place (compte déjà administrateur) ; préférer PowerShell en mode administrateur pour ce type de dossier],
  [`icacls`],
  [Connu],

  [01/12/2026],
  [Depuis Milan, ping et DNS vers le DC de Rome en échec],
  [Tunnel WAN2 opérationnel, blocage au dernier saut côté Site 1],
  [Corrigé par le Site 1 ; ping, DNS (UDP et TCP), Kerberos, LDAP et SMB vérifiés],
  [`tracert`, `Test-Net​Connection`],
  [Résolu],

  [01/12/2026],
  [Heure de MIL-DC01 décalée d'1 h par rapport à ROM-DC01 après synchronisation],
  [Mauvais fuseau horaire sur ROM-DC01],
  [Corrigé à la source sur ROM-DC01 le 02/12 (forêt reconstruite avec la bonne heure)],
  [`w32tm /query /status`, `tzutil /g`],
  [Résolu],

  [03/12/2026 09:56],
  [Tunnel VPN WAN2 vers Milan tombé],
  [Câble du Site 1 branché sur Fa0/10 au lieu de Fa0/9 de SW3-01],
  [Câble remis en place, tunnel rétabli à 10:04 ; le SD-WAN avait basculé seul sur le WAN1, sans couper la réplication],
  [Moniteur SD-WAN du FortiGate],
  [Résolu],

  [03/12/2026],
  [Un seul membre (Théo) avait un certificat de signature de code],
  [Droits d'inscription du modèle Code Signing non donnés aux autres membres],
  [Droits d'inscription accordés et un certificat par membre ; tout script ajouté ou modifié est signé à nouveau],
  [`certmgr​.msc`, `Get-Authenticode​Signature`],
  [Résolu],

  [04/12/2026],
  [Verrouillage de compte toujours à 0 après la modification de la Default Domain Policy],
  [Les stratégies de compte du domaine sont appliquées par l'émulateur PDC (ROM-DC01)],
  [`gpupdate` sur ROM-DC01 puis réplication forcée vers MIL-DC01],
  [`net accounts`, `repadmin /syncall`],
  [Résolu],

  [04/12/2026],
  [`www​.italie​.lan` introuvable juste après sa création],
  [MIL-DC01 interroge ROM-DC01 en premier et avait gardé la réponse « n'existe pas » en cache],
  [Réplication forcée et `Clear-Dns​Client​Cache`],
  [`Resolve-Dns​Name`],
  [Résolu],

  [04/12/2026],
  [Avertissement de certificat dans le navigateur sur le site web],
  [Inspection HTTPS du FortiGate qui re-signe le certificat avec sa propre AC ; Apache présente bien le certificat de l'AC d'entreprise],
  [Mode « Protecting SSL Server » sur le FortiGate (non appliqué)],
  [`openssl s_client`],
  [Ouvert],

  [04/12/2026],
  [Les postes du Site 1 n'atteignent pas le site web],
  [La DMZ était exclue des règles du VPN],
  [Règle 24 ajoutée sur le 60F, dans le sens Site 1 → DMZ uniquement],
  [Journal de trafic du FortiGate],
  [Résolu],

  [03/12/2026],
  [Fond d'écran noir sur le client alors que la GPO est appliquée],
  [Ancienne image gardée en cache (`TranscodedWallpaper`) ; à la première ouverture de session, le fond n'est appliqué qu'à la session suivante],
  [Vider le cache, puis recharger les paramètres de l'utilisateur],
  [`RUNDLL32​.EXE user32​.dll,​UpdatePerUserSystemParameters`],
  [Résolu],

  [03/12/2026],
  [Dossiers de redirection non créés, accès refusé],
  [Domain Users sans droits NTFS sur la racine du partage de redirection],
  [Donner à Domain Users le droit de créer un dossier à la racine (le reste est donné au créateur)],
  [`icacls (Get-SmbShare Doc*).Path /grant "ITALIE\Domain Users:(RD,AD,X,RA)"`],
  [Résolu],

  [03/12/2026],
  [Modifier une « copie » de GPO changeait toutes les autres],
  [Ce n'étaient pas des copies mais des liens vers la même GPO],
  [Copier la GPO dans le dossier Group Policy Objects (ou `Copy-GPO`), puis lier la copie],
  [`Copy-GPO`, `Get-GPInheritance`],
  [Résolu],

  [04/12/2026],
  [`gpresult /scope computer` : accès refusé],
  [Les résultats ordinateur demandent les droits administrateur],
  [Ouvrir l'invite de commandes en tant qu'administrateur],
  [`gpresult /r /scope computer`],
  [Résolu],

  [04/12/2026],
  [RSAT ne s'installe pas sur le client (erreur 0x80072f8f)],
  [Téléchargement HTTPS bloqué par le FortiGate],
  [Règle du FortiGate corrigée (HTTP ajouté à la règle 7), puis installation relancée],
  [`Add-Windows​Capability -Online -Name Rsat​.ActiveDirectory…`],
  [Résolu],

  [04/12/2026],
  [Copie des consoles `.msc` dans NETLOGON refusée depuis le client],
  [NETLOGON n'est modifiable que par les administrateurs du domaine],
  [Copier les consoles sur le DC, dans `C:\Windows\SYSVOL\sysvol\Italie​.lan\scripts`],
  [`Copy-Item`],
  [Résolu],

  [04/12/2026],
  [Jeux Xbox toujours dans le menu Démarrer],
  [Applications Windows (Appx) installées pour tous les utilisateurs, pas des raccourcis ; `XboxGameCallableUI` et `Xbox​.TCUI` sont des composants système non supprimables],
  [`Remove-AppxPackage` et `Remove-AppxProvisionedPackage` ; tâche immédiate (au moins Windows 7, compte SYSTEM) dans une GPO pour les autres postes],
  [`Get-AppxPackage -AllUsers *xbox*`],
  [En cours],

  [04/12/2026],
  [`GG_​Informatique_​Systemes` absent des Administrateurs locaux malgré `GPO_​AdminsLocaux` appliquée],
  [Groupe « Administrators » choisi par son nom sur le DC anglais ; le client français l'appelle « Administrateurs »],
  [Choisir le groupe avec Parcourir (italie.lan/Builtin) ou utiliser les préférences « Administrators (built-in) »],
  [`gpresult /r /scope computer`, `lusrmgr​.msc`],
  [En cours],

  [04/12/2026],
  [Utilisateur de Direction sans lecteurs Y:/Z: ni restrictions],
  [Liens de `GPO_​Restrictions`, `GPO_​MenuDemarrer` et `GPO_​Lecteurs_​Direction` disparus de l'OU Direction],
  [Relier les trois GPO à l'OU Direction (Link an Existing GPO)],
  [`gpresult /r`, `Get-GPInheritance`],
  [En cours],

  ..vides(6, n: 1),
))

= Décisions et justifications

Les choix qu'on devra défendre en sprint review, avec qui a décidé et pourquoi.

#petit(table(
  columns: (auto, 1fr, 1fr, auto),
  table.header([Date], [Décision], [Pourquoi], [Décidé avec]),
  [01/12/2026],
  [Un seul serveur physique porte tous les rôles du Site 1],
  [Matériel disponible : un serveur par site],
  [Équipe Site 1],

  [01/12/2026],
  [AD CS sur le contrôleur de domaine],
  [Imposé par le serveur unique ; Microsoft le déconseille (plus de renommage ni de rétrogradation)],
  [Équipe Site 1],

  [01/12/2026],
  [Niveau fonctionnel de la forêt en 2016],
  [Le DC de Milan est en Windows Server 2019],
  [Site 1 + Agence 1],

  [01/12/2026],
  [Passerelle HSRP du VLAN 80 active sur le switch qui porte le DC (SWL3-1, à confirmer), route principale du FortiGate du même côté],
  [Le trafic reste symétrique : le FortiGate voit l'aller et le retour sur la même interface],
  [Équipe Site 1],

  [01/12/2026],
  [Réplication AD par le VPN WAN2, WAN1 en secours],
  [Le WAN1 est trop lent pour l'AD],
  [Site 1 + Agence 1],

  [01/12/2026],
  [IP du DC : 172.16.80.10/24],
  [Dans la plage des serveurs (.2 à .99) du plan d'adressage ; déjà utilisée par le script FortiGate],
  [Équipe Site 1],

  [01/12/2026],
  [Règles FortiGate de réplication vers la zone SD-WAN `Z-VPN-AG1`, ports AD seulement, avec IPS],
  [Un membre SD-WAN ne peut pas être utilisé seul dans une règle ; bascule automatique sur le WAN1 ; moindre privilège],
  [Virginie],

  [01/12/2026],
  [Politique de 15 caractères par une PSO (`PSO_Employes`) et non par la Default Domain Policy],
  [La Default Domain Policy est limitée à 14 caractères ; l'option qui lève la limite n'est pas gérée par le DC de Milan en 2019],
  [Virginie],

  [01/12/2026],
  [OU et groupes créés par script, avec un seul script pour la structure et l'import],
  [Une trentaine d'OU et près de 90 groupes : pas de faute de frappe, rejouable, sert de documentation],
  [Virginie],

  [01/12/2026],
  [Nommage : `GG_` pour les groupes globaux, `GDL_..._R` / `_RW` pour les groupes de domaine local, OU sans accents],
  [Méthode AGDLP ; noms identiques entre la structure et l'import],
  [Équipe Site 1],

  [01/12/2026],
  [Responsable de sous-département : l'employé au plus petit numéro interne],
  [Règle neutre et reproductible ; modifiable dans le script],
  [Virginie],

  [03/12/2026],
  [Baux DHCP : 4 h pour le VLAN invités, 8 h pour les autres VLAN],
  [Les invités tournent beaucoup, la plage se libère plus vite ; 8 h couvre une journée de travail],
  [Équipe Site 1],

  [03/12/2026],
  [Options DHCP (routeur, DNS, suffixe) au niveau des étendues ; DNS publics pour le VLAN invités],
  [Chaque VLAN a sa propre passerelle, comme dans le cours ; les invités n'ont pas besoin de l'AD],
  [Virginie],

  [03/12/2026],
  [Pas d'option 150 (TFTP) pour la voix],
  [Option propre aux téléphones Cisco ; le Polycom est un téléphone SIP],
  [Virginie],

  [03/12/2026],
  [HSRP sur les VLAN 20 et 80 : track et preempt delay ajoutés, sans authentification],
  [Même comportement que le VLAN 60 sans couper les utilisateurs déjà connectés],
  [Virginie, Théo],

  [03/12/2026],
  [Port-security retiré des ports d'accès, conservé sur le port du DC (SWL3-1 Gi1/0/36)],
  [Les changements de machines bloquaient les ports ; le port du serveur reste protégé],
  [Virginie, Théo],

  [03/12/2026],
  [smtp4dev comme serveur SMTP de test, en local uniquement],
  [Pas de serveur de messagerie dans le projet ; le cahier des charges demande des e-mails ; aucun port ouvert sur le réseau],
  [Virginie],

  [03/12/2026],
  [Destinataires des alertes : tous les responsables pour un département, le responsable du sous-département pour un sous-département, l'administrateur pour Direction et Commun],
  [Direction et Commun n'ont pas de groupe de responsables],
  [Équipe Site 1],

  [03/12/2026],
  [Adresse e-mail des responsables = leur UPN],
  [Convention standard ; le nom de compte est tronqué à 20 caractères, pas l'UPN],
  [Virginie],

  [03/12/2026],
  [Délai entre deux alertes à 1 min pour la démonstration (60 min par défaut)],
  [Pouvoir refaire le test devant le professeur ; remis à 60 min après validation],
  [Virginie],

  [04/12/2026],
  [Filtrage en liste blanche : groupe « tout sauf Office et images » (Include `*`, Exclude des types autorisés), filtre actif],
  [Le cahier des charges n'autorise que les fichiers Office et les images ; une liste noire laisserait passer les types non prévus],
  [Virginie],

  [04/12/2026],
  [Fichiers Office avec macros (`.docm`, `.xlsm`, `.pptm`) refusés],
  [Les macros sont un vecteur courant de logiciels malveillants],
  [Virginie],

  [04/12/2026],
  [Options DHCP 042 (NTP) et 002 (décalage horaire) pour l'heure du téléphone],
  [Le Polycom prend son heure par NTP ; les deux DC servent l'heure du domaine],
  [Virginie],

  [04/12/2026],
  [Office LTSC 2024 (licence en volume) déployé avec l'Office Deployment Tool, lancé par un script de démarrage d'une GPO ordinateur, au lieu d'un paquet MSI attribué],
  [Office n'existe plus en MSI depuis 2019 et aucun média Office 2016 n'est disponible ; LTSC 2024 est la version perpétuelle la plus récente],
  [Virginie],

  [04/12/2026],
  [Sources dans `D:\​Deploiement` (partage caché `Deploiement$`), en dehors de `D:\​Partage`],
  [Le filtrage FSRM de `D:\​Partage` bloquerait les `.exe`, `.dat` et `.cab` d'Office ; les postes n'ont que la lecture],
  [Virginie],

  [04/12/2026],
  [SyncForegroundPolicy = 1, MaxGPOScriptWait = 0 et partie utilisateur désactivée dans `GPO_​Ordinateurs_​Office`],
  [Attendre le réseau au démarrage, ne pas couper l'installation au bout de 10 min, traitement plus rapide],
  [Virginie],

  [04/12/2026],
  [Office installé en français, 64 bits, sans Teams/Lync ni OneDrive, sans activation],
  [Postes et utilisateurs francophones ; pas de serveur KMS ni de clé MAK dans le projet],
  [Virginie],

  [01/12/2026],
  [Nommage des contrôleurs de domaine par ville : ROM-DC01 et MIL-DC01],
  [Demandé par le prof ; proposé par l'Agence 1],
  [Site 1 + Agence 1],

  [03/12/2026],
  [Basculement DHCP en hot standby entre ROM-DC01 et MIL-DC01, chaque DC actif pour les étendues de son site (réserve 5 %, MCLT 1 h)],
  [Le DHCP continue si un des deux serveurs tombe ; le trafic DHCP reste local en temps normal],
  [Site 1 + Agence 1],

  [03/12/2026],
  [Sauvegardes croisées hors site : MIL-DC01 sur ROM-DC01 (`Sauvegardes_​Milan$`), ROM-DC01 sur MIL-DC01 (`BackupRome$`)],
  [Une sauvegarde gardée sur le serveur sauvegardé est perdue avec lui],
  [Site 1 + Agence 1],

  [03/12/2026],
  [Un certificat de signature de code par membre de l'équipe],
  [Chacun signe ses propres scripts ; la signature identifie l'auteur],
  [Coralie],

  [04/12/2026],
  [Verrouillage de compte : 5 essais, 15 min, dans la Default Domain Policy],
  [Freine les attaques par force brute sans bloquer longtemps un employé qui s'est trompé],
  [Site 1 + Agence 1],

  [04/12/2026],
  [Corbeille AD activée],
  [Restaurer un objet supprimé par erreur sans restauration de l'annuaire ; irréversible et pour toute la forêt],
  [Site 1],

  [04/12/2026],
  [Clé privée du site web générée sur SVP-01, certificat signé par l'AC d'entreprise ; `www` en alias (CNAME) de SVP-01],
  [La clé ne quitte jamais le serveur web ; un seul enregistrement A à tenir à jour],
  [Filipe],

  [04/12/2026],
  [DNSSEC mis en attente],
  [Signer la zone touche les deux DC et tous les clients : à faire quand toute l'équipe est disponible],
  [Coralie],

  ..vides(4, n: 1),
))

= Inventaires

Ce qui existe sur le serveur, tenu à jour à chaque ajout.

== GPO

#table(
  columns: (1fr, 1fr, 1.6fr, auto),
  table.header([Nom de la GPO], [Liée à], [Ce qu'elle fait], [US]),
  [`GPO_​FondEcran`], [S'applique à l'OU Ordinateurs (gpresult du 04/12)], [Fond d'écran de la société], [\#59],
  [`GPO_​MenuDemarrer`], [S'applique à l'OU Ordinateurs (gpresult du 04/12)], [Retire les jeux et applications inutiles], [\#64],
  [`GPO_​RedirectionDocuments`], [OU des départements (à vérifier dans GPMC)], [Redirige le dossier Documents vers `\\ROM-DC01\Documents$`, un dossier par utilisateur avec droits exclusifs], [\#60],
  [`GPO_​Restrictions`], [OU des départements sauf Informatique], [Interdit le panneau de configuration et l'invite de commande (scripts autorisés)], [\#65],
  [`GPO_​Lecteurs_​Direction`], [OU Direction], [Lecteur Y: vers `\\ROM-DC01\Partage\Direction`, Z: vers Commun (préférences, mappage de lecteurs) ; copiée pour les 7 autres départements (en cours)], [\#62],
  [`GPO_​AdminsLocaux`], [S'applique à l'OU Ordinateurs (gpresult du 04/12)], [Administrateurs locaux des postes (groupes restreints, en cours)], [\#66],
  [`GPO_​HorrairesConnexions`], [S'applique à l'OU Ordinateurs (gpresult du 04/12)], [Horaires de connexion et de déconnexion], [\#142],
  [`GPO_​Scripts_​AllSigned`], [Domaine italie.lan], [Stratégie d'exécution PowerShell AllSigned et certificats Code Signing des membres dans les Éditeurs approuvés (Coralie)], [\#95],
  [« SEC - RDP NLA »], [OU Domain Controllers], [NLA obligatoire pour RDP (Théo) ; appliquée aussi à MIL-DC01], [\#81],
  [Default Domain Policy], [Domaine italie.lan], [Verrouillage de compte : 5 essais, 15 min, remise à zéro après 15 min], [\#83],
  [Audit des connexions (nom à compléter)], [À compléter], [Audit des connexions réussies et échouées (événements 4624 et 4625)], [\#87],
  [`GPO_​Ordinateurs_​Office`], [OU Ordinateurs], [Script de démarrage qui installe Office LTSC 2024 ; attendre le réseau au démarrage ; pas de limite de temps pour les scripts ; partie utilisateur désactivée], [\#75],
  ..vides(2, n: 1),
)

== Scripts

#petit(table(
  columns: (1.5fr, 1.6fr, 0.9fr, 0.8fr, 1fr),
  table.header([Script], [Rôle], [Version], [Signé], [Emplacement]),
  [`Deploiement_​AD_​Italie​.ps1`], [Structure de l'annuaire et import des employés (US03, US04), PSO Direction (US06)], [1.1 (02/12/2026), V2 sur le DC], [Oui (V2, 03/12)], [Projet Cyber, `C:\Scripts` du DC],
  [`Config_​DHCP_​Rome​.ps1`], [Rôle DHCP, autorisation, étendues des VLAN 10, 20 et 60 (US07)], [03/12/2026], [Oui (03/12)], [`C:\Scripts` du DC],
  [`login_​time_​conf​.ps1`, `partage_​de_​fichiers​.ps1`, `role_​perm_​delegue​.ps1`, `admin_​setup​.ps1`, script d'import], [Horaires de connexion, partages, délégation, administration (auteurs à compléter)], [—], [Oui (03/12)], [`C:\Scripts` du DC],
  [`Config_​Quotas_​FSRM​.ps1`], [Modèles et quotas FSRM avec alertes (US10)], [03/12/2026], [Non], [Projet Cyber, `C:\Scripts` du DC],
  [`Etape1_​Switches_​VLAN60_​Relais​.txt`], [Switches : VLAN 60, HSRP, relais DHCP], [03/12/2026], [—], [Dossier de l'équipe],
  [`script_​FW_​DHCP_​AD_​Site1​.txt`], [FortiGate : accès AD entre sites, VLAN invités], [03/12/2026], [—], [Dossier de l'équipe],
  [`script_​VLAN80_​Site1​.txt`], [FortiGate : VLAN 80, réplication AD, sortie Internet, RDP admin], [01/12/2026], [—], [Projet Cyber],
  [`Get-RHUsers​.ps1` (Coralie, \#92)], [Liste les utilisateurs de l'OU Ressources Humaines, exigence du cahier des charges], [02/12/2026], [Oui (\#93)], [`C:\Scripts` du DC],
  [`Config_​Filtrage_​FSRM​.ps1`], [Groupe de fichiers, modèle et filtre actif FSRM sur `D:\​Partage` (US11, \#70)], [04/12/2026], [Oui], [`C:\​Scripts` du DC],
  [`configuration​.xml`], [Configuration de l'Office Deployment Tool : Office LTSC 2024, fr-fr, 64 bits, silencieux (\#71)], [04/12/2026], [—], [`D:\​Deploiement\​Office`],
  [`install_​office​.bat`], [Script de démarrage de `GPO_​Ordinateurs_​Office` : installe Office si Word est absent et écrit un log sur le poste (\#71)], [04/12/2026], [—], [`D:\​Deploiement\​Office`],
))

== Sauvegardes

#table(
  columns: (1.4fr, 1fr, 0.8fr, 1fr),
  table.header([Quoi], [Destination], [Fréquence], [Dernier test de restauration]),
  [État du système (AD, DNS, DHCP) de ROM-DC01 — Théo, \#98], [MIL-DC01, partage `BackupRome$` (prévu)], [À compléter], [À faire (\#106) ; en Backlog au 04/12],
  [Données partagées (`D:\Partage`), VSS en bonus — Théo, \#102], [À compléter (\#96)], [À compléter], [À faire (\#106) ; en Backlog au 04/12],
  [État du système de MIL-DC01, exports DHCP et GPO — Filipe, \#134], [ROM-DC01, partage caché `Sauvegardes_​Milan$`], [Tous les jours à 01:00, 3 versions], [03/12/2026 : fichier restauré, SHA256 identiques],
)

== Comptes d'administration

#IMPORTANT[Jamais de mot de passe dans ce journal : seulement où il est rangé.]

#table(
  columns: (auto, 1fr, 1fr),
  table.header([Compte], [Usage], [Où est le mot de passe]),
  [Administrateur du domaine], [Administration quotidienne], [],
  [DSRM], [Restauration de l'annuaire], [],
)

= Règles de tenue du journal

+ On écrit pendant l'intervention, pas le soir de mémoire.
+ Chaque ligne porte la date, l'heure et le nom de celui qui a agi.
+ Chaque action est rattachée à une user story ou une sous-tâche du backlog.
+ Une preuve par action vérifiable : capture avec l'horloge visible, ou export de
  commande (`dcdiag`, `gpresult`, `Get-…`) avec la date.
+ Les preuves vont dans un dossier unique, nommées `AAAAMMJJ-HHMM_US-xx_sujet`
  (ex. `20261202-1030_US02_dcdiag.png`).
+ Un échec s'écrit aussi : symptôme, cause, solution dans la section 5.
+ Aucun mot de passe, aucune clé dans le journal.

= RAID
01/12/2026: Mise en place de RAID sur le serveur
7 disques au total
-> RAID 1 avec deux disques sur lesquels seront installé l'OS
-> RAID 5 sur quatres disques sur lesquels seront situés les données
-> Le dernier disque sert de Global Hot Spare au cas où un disque tombe.
