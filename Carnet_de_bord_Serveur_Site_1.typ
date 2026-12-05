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
  [DC partenaire], [Milan, MIL-DC01, Windows Server 2019, 172.20.80.30, réplication par le VPN WAN2],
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
  columns: (1fr, auto, auto, auto),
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
  [Site web de la société en HTTPS sur une VM IIS en DMZ : certificat Web Server de l'AC d'entreprise, liaison 443 et redirection HTTP vers HTTPS, enregistrement DNS `www` dans la zone italie.lan, IP virtuelle et règle WAN vers DMZ avec IPS sur le FortiGate, durcissement (TLS 1.2 minimum, pare-feu, pas de RDP depuis le WAN), test depuis l'extérieur],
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
  [Début de DNSSEC sur la zone italie.lan : signature de la zone, relevé des paramètres (KSK, ZSK, algorithme, rollover)],
  [En cours],
  [Issues \#108, \#110],

  [04/12/2026 09:16],
  [Virginie],
  [\#70 (\#73, \#76, \#78)],
  [Script `Config_​Filtrage_​FSRM​.ps1`, signé avec le certificat de signature de code (stratégie AllSigned) : groupe de fichiers « Italie - Tout sauf Office et images » (Include `*`, Exclude 35 types Office et images), modèle de filtre actif avec événement, filtre appliqué à `D:\​Partage`],
  [`.docx` et `.png` acceptés ; `.txt`, renommage en `.exe` et `.docm` refusés ; événements 8215],
  [Sortie du script, Observateur d'événements, commentaire de \#78],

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
  [Sauvegarde de l'autorité de certification (clé privée et base)],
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
  [Sites AD : Default-First-Site-Name renommé en Rome, site Milan créé, sous-réseaux et lien inter-sites],
  [Fait],
  [Issue \#16],

  [02/12/2026 13:39],
  [Anne-Gaëlle],
  [US02 (\#17)],
  [Tests du contrôleur de domaine : `dcdiag`, `nslookup` interne et externe],
  [Voir la section Tests et preuves],
  [Issue \#17],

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

  ..vides(4, n: 1),
))

= Inventaires

Ce qui existe sur le serveur, tenu à jour à chaque ajout.

== GPO

#table(
  columns: (1fr, auto, 1fr, auto),
  table.header([Nom de la GPO], [Liée à], [Ce qu'elle fait], [US]),
  [`GPO_​FondEcran`], [S'applique à l'OU Ordinateurs (gpresult du 04/12)], [Fond d'écran de la société], [\#59],
  [`GPO_​MenuDemarrer`], [S'applique à l'OU Ordinateurs (gpresult du 04/12)], [Retire les jeux et applications inutiles], [\#64],
  [Redirection de Documents (nom à compléter)], [À compléter], [Redirige le dossier Documents vers le partage de redirection], [\#60],
  [Panneau de configuration et invite de commande (nom à compléter)], [À compléter], [Interdit le panneau de configuration et l'invite de commande, sauf pour Informatique], [\#65],
  [`GPO_​AdminsLocaux`], [S'applique à l'OU Ordinateurs (gpresult du 04/12)], [Administrateurs locaux des postes (groupes restreints, en cours)], [\#66],
  [`GPO_​HorrairesConnexions`], [S'applique à l'OU Ordinateurs (gpresult du 04/12)], [Horaires de connexion et de déconnexion], [\#142],
  [`GPO_​Scripts_​AllSigned`], [S'applique à l'OU Ordinateurs (gpresult du 04/12)], [Stratégie d'exécution PowerShell AllSigned (Coralie)], [\#95],
  [GPO de sécurité de Théo (noms à compléter)], [OU Serveurs pour la NLA], [NLA obligatoire pour RDP, verrouillage de compte, audit des connexions], [\#81, \#83, \#87],
  [`GPO_​Ordinateurs_​Office`], [OU Ordinateurs], [Script de démarrage qui installe Office LTSC 2024 ; attendre le réseau au démarrage ; pas de limite de temps pour les scripts ; partie utilisateur désactivée], [\#75],
  ..vides(2, n: 1),
)

== Scripts

#petit(table(
  columns: (1.5fr, 1.4fr, auto, auto, 1fr),
  table.header([Script], [Rôle], [Version], [Signé], [Emplacement]),
  [`Deploiement_​AD_​Italie​.ps1`], [Structure de l'annuaire et import des employés (US03, US04), PSO Direction (US06)], [1.1 (02/12/2026)], [Non], [Projet Cyber, `C:\Scripts` du DC],
  [`Config_​DHCP_​Rome​.ps1`], [Rôle DHCP, autorisation, étendues des VLAN 10, 20 et 60 (US07)], [03/12/2026], [Non], [`C:\Scripts` du DC],
  [`Config_​Quotas_​FSRM​.ps1`], [Modèles et quotas FSRM avec alertes (US10)], [03/12/2026], [Non], [Projet Cyber, `C:\Scripts` du DC],
  [`Etape1_​Switches_​VLAN60_​Relais​.txt`], [Switches : VLAN 60, HSRP, relais DHCP], [03/12/2026], [—], [Dossier de l'équipe],
  [`script_​FW_​DHCP_​AD_​Site1​.txt`], [FortiGate : accès AD entre sites, VLAN invités], [03/12/2026], [—], [Dossier de l'équipe],
  [`script_​VLAN80_​Site1​.txt`], [FortiGate : VLAN 80, réplication AD, sortie Internet, RDP admin], [01/12/2026], [—], [Projet Cyber],
  [Liste des utilisateurs RH (Coralie, \#92)], [Liste les utilisateurs de l'OU Ressources Humaines, exigence du cahier des charges], [02/12/2026], [Oui (\#93)], [À compléter],
  [`Config_​Filtrage_​FSRM​.ps1`], [Groupe de fichiers, modèle et filtre actif FSRM sur `D:\​Partage` (US11, \#70)], [04/12/2026], [Oui (certificat de signature de code)], [`C:\​Scripts` du DC],
  [`configuration​.xml`], [Configuration de l'Office Deployment Tool : Office LTSC 2024, fr-fr, 64 bits, silencieux (\#71)], [04/12/2026], [—], [`D:\​Deploiement\​Office`],
  [`install_​office​.bat`], [Script de démarrage de `GPO_​Ordinateurs_​Office` : installe Office si Word est absent et écrit un log sur le poste (\#71)], [04/12/2026], [—], [`D:\​Deploiement\​Office`],
))

== Sauvegardes

#table(
  columns: (1fr, auto, auto, auto),
  table.header([Quoi], [Destination], [Fréquence], [Dernier test de restauration]),
  [État du système (AD, DNS, DHCP) — Théo, \#98], [À compléter (\#96)], [À compléter], [À faire (\#106) ; en Backlog au 04/12],
  [Données partagées (`D:\Partage`), VSS en bonus — Théo, \#102], [À compléter (\#96)], [À compléter], [À faire (\#106) ; en Backlog au 04/12],
)

== Comptes d'administration

#important[Jamais de mot de passe dans ce journal : seulement où il est rangé.]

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