#import "@local/heh-template:1.0.0": *

#show: heh-document.with(
  campus-config-fn: campus.dst-config,
  document-config-fn: config.default-document-config.with(
    title: "Cahier de bord technique — Serveur MIL-DC01",
    description: "Projet Windows Server",
    formation: "Bachelier en Informatique",
    orientation: "Orientation Télécommunications et Réseaux",
    year: "2026 - 2027",
    authors: (
      ("Quenon Coralie", "coralie.quenon@std.heh.be"),
      ("Silva Da Costa Américo Filipe", "americofilipe.silvadacosta@std.heh.be"),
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

// Les titres du carnet sont déjà numérotés : la numérotation automatique est gardée
// (elle sert à la table des matières) mais n'affiche rien, pour éviter « 1. 1. … »
#set heading(numbering: (..n) => none)

// Tableaux larges : texte un peu plus petit pour tenir en A4 portrait
#let petit(body) = {
  set text(size: 9pt)
  body
}


#quote(block: true)[
*Dernière mise à jour :* 06/12/2026 · *Rédaction :* Coralie Quenon, Filipe Silva da Costa

Matériel rendu le 04/12/2026 : ce cahier décrit l'état du serveur à cette date. Aucun mot de passe ni secret n'y figure (ils sont dans le gestionnaire de mots de passe).
]

= 1. Fiche signalétique du serveur

- *Nom du serveur :* `MIL-DC01`
- *Étiquette physique châssis :* `Forêt 3 – italie.lan – Agence 1 – SVP-03`
- *Matériel :* Dell PowerEdge R420 (Service Tag : `G1C95Z1`)
- *Système d'exploitation :* Windows Server 2019 Standard (Desktop Experience — Anglais)
- *Nom du domaine :* `italie.lan` (NetBIOS : `ITALIE`)
- *Nom de la forêt :* `italie.lan` (Groupe Forêt 3) — niveau fonctionnel forêt et domaine : *Windows Server 2016*
- *Nom du site dans lequel ce DC se trouve :* `Milan` (Agence 1 — Local 2/16)
- *Rôles et fonctionnalités installés :*
  - Active Directory Domain Services (AD DS — Contrôleur de domaine secondaire & Catalogue Global)
  - Serveur DNS (Zones intégrées à Active Directory)
  - Serveur DHCP (étendues des VLAN 15, 30 et 35 — basculement avec `ROM-DC01`)
  - Windows Server Backup (sauvegarde quotidienne de l'état du système)
  - Outils d'administration AD CS (`RSAT-ADCS`)
  - SMB 1.0 : *supprimé* (`FS-SMB1` en état _Removed_)
- *Configuration IPv4 :*
  - *IPv4/Mask :* `172.20.80.30/24` (`255.255.255.0`)
  - *Passerelle :* `172.20.80.1` (FortiGate 60F, `internal4.80`)
  - *DNS :* `172.16.80.10` (Primaire : `ROM-DC01.italie.lan`), `127.0.0.1` / `172.20.80.30` (Secondaire : bouclage local)
- *Raccordement :* switch `SW2-01`, port `Fa0/15` en VLAN 80 (serveurs), port-security activé
- *Administration :* RDP depuis le VLAN 70 (gestion) uniquement

= 2. Architecture matérielle et stockage

== 2.1 Paramètres BIOS / UEFI et gestion hors-bande
- *Mode d'amorçage (Boot Mode) :* `UEFI`
- *Contrôleur RAID :* `PERC H310 Mini` (sans cache protégé par batterie)
- *Interface iDRAC :*
  - Licence : `iDRAC Enterprise`
  - Configuration : Réinitialisée aux paramètres d'usine, identifiants par défaut (`root/calvin`) remplacés par le mot de passe administrateur du projet.
  - Sécurité : Interface réseau de l'iDRAC désactivée manuellement afin de réduire la surface d'attaque.

== 2.2 Configuration des volumes virtuels (RAID Matériel)
L'ancienne configuration RAID a été intégralement effacée avant la création de deux grappes distinctes afin d'isoler le système d'exploitation des bases critiques de l'annuaire :

#petit(table(
  columns: (auto, auto, auto, 1fr, auto, 2fr),
  table.header([Volume Virtuel], [Nom], [Niveau RAID], [Disques physiques], [Table / Format], [Rôle et contenu]),
  [*VD0*], [`System`], [RAID 1], [2x 136 Go], [GPT / NTFS], [Système d'exploitation Windows Server 2019 (`C:\`)],
  [*VD1*], [`Data`], [RAID 1], [2x 278 Go], [GPT / NTFS], [Volume `D:\` : base Active Directory (`D:\NTDS`), journaux de transactions (`D:\Logs`), `D:\SYSVOL`, exports de sauvegarde (`D:\Sauvegardes`), scripts (`D:\Scripts`), sauvegardes reçues de Rome (`D:\Backups\DC-Rome`)],
  [*Hot Spare*], [_Global_], [Secours à chaud], [1x 278 Go (`00:01:02`)], [—], [Disque de secours global assurant une reconstruction automatique en cas de panne disque],
))

- *Choix du RAID 1 plutôt que RAID 10 :* le tuto recommande un RAID 10 et un contrôleur avec cache. Avec 2 disques de 136 Go et 3 de 278 Go, un RAID 10 se serait aligné sur 136 Go et aurait supprimé la séparation entre l'OS et les données ; le PERC H310 n'a de toute façon pas de cache.

= 3. Configuration système et réseau

== 3.1 Paramètres généraux de l'OS
- *Fuseau horaire :* `Romance Standard Time` (synchronisé avec le contrôleur racine `ROM-DC01` pour le bon fonctionnement de Kerberos).
- *Source de temps :* `ROM-DC01` (émulateur PDC, lui-même synchronisé sur `be.pool.ntp.org`), réglée avec `w32tm` ; écart mesuré après synchronisation : 0,0007 s.
- *Paramètres régionaux / Clavier :* Belge.
- *Intégration réseau (Agence 1 - Milan) :* Le nom de domaine `italie.lan` a été configuré sur le switch (`SW2-01`) et le routeur (`FortiGate 60F`) afin d'assurer la cohérence du suffixe DNS et le routage inter-sites avec Rome (`172.16.80.0/24`).
- *Liaison avec Rome :* tunnel IPsec WAN2 (consigne du prof), avec bascule automatique SD-WAN sur le tunnel WAN1 en cas de panne (constatée et validée le 03/12).

== 3.2 Règles du FortiGate 60F (VDOM-Ag01) concernant MIL-DC01

#petit(table(
  columns: (1fr, 1.2fr, 1.2fr, 1.6fr),
  table.header([Policy], [Sens], [Services], [Rôle]),
  [*18* « Mgmt-to-SVP03-RDP »], [VLAN 70 (gestion) → MIL-DC01], [RDP], [Administration à distance, uniquement depuis le VLAN de gestion],
  [*19* « Users-to-SVP03-AD »], [VLAN 15 / 30 / 35 → MIL-DC01], [Windows AD, NTP, PING, *DHCP*], [Clients de l'agence ; DHCP ajouté le 03/12 (renouvellements et libérations de bail en unicast)],
  [*20 / 21*], [MIL-DC01 ↔ ROM-DC01], [Windows AD, AD-GC (TCP 3268-3269), NTP, PING, *DHCP-Failover (TCP 647)*], [Réplication AD et basculement DHCP (règles miroir 800 / 801 sur le 60E du Site 1)],
  [*22* « Site1-Relay-to-SVP03-DHCP »], [LAN du Site 1 → MIL-DC01], [DHCP], [Relais DHCP du Site 1 vers MIL-DC01 (secours)],
  [*23* « Users-to-DCRome-DHCP »], [VLAN 15 / 30 / 35 → ROM-DC01], [DHCP], [Renouvellements directs vers ROM-DC01 quand il sert de secours],
))

- *ADWS (TCP 9389) volontairement non ouvert* vers Rome : l'administration de l'AD se fait en RDP sur MIL-DC01 (le multi-maître réplique vers Rome).
- *Relais DHCP* du 60F sur `internal4.15` / `.30` / `.35` vers `172.20.80.30` et `172.16.80.10` (réglage global du 60F), option 82 du relais désactivée.

== 3.3 Mises à jour
- Windows Update effectué avant la promotion (02/12).
- Mise à jour cumulative 2026-09 en échec (`0x8024200D`) et redémarrage en attente : voir §9 (points ouverts).

= 4. Architecture Active Directory et DNS

== 4.1 Positionnement dans la forêt `italie.lan`
- *Type de contrôleur :* Contrôleur de domaine secondaire réplicable en écriture, promu le 02/12/2026 (« ajouter un DC à un domaine existant », avec DNS et catalogue global, site Milan).
- *Emplacement de la base :* `D:\NTDS` (base), `D:\Logs` (journaux), `D:\SYSVOL`.
- *Catalogue Global (GC) :* Activé (assure l'authentification locale et la résolution des groupes universels sur le site de Milan).
- *Rôles FSMO :* Détenus par le contrôleur racine `ROM-DC01.italie.lan` (Site 1 - Rome), vérifié avec `netdom query fsmo` (04/12).
- *Pool RID :* `2100-2599` reçu du maître RID (`ROM-DC01`), `dcdiag /test:RidManager` réussi.
- *SYSVOL :* répliqué en DFS-R, initialisé depuis `ROM-DC01` (événement 4604).
- *Sites AD :* `Rome` (172.16.0.0/16) et `Milan` (172.20.0.0/16), lien de site `Rome-Milan` toutes les *15 minutes*.
- *Réplication :* Réplication inter-sites configurée et validée avec `ROM-DC01` (vérifiée via `dcdiag /test:replications` et `repadmin /syncall`) : 5 partitions répliquées dans les deux sens (`repadmin /replsummary` : 0 échec). Démonstration du multi-maître le 03/12 : objet créé à Milan visible à Rome (`repadmin /showobjmeta` : _Originating DSA_ = `Milan\MIL-DC01`), suppression faite à Rome revenue à Milan.
- *Corbeille AD :* activée le 04/12 pour toute la forêt (par le Site 1 sur `ROM-DC01`, maître d'attribution des noms) ; activation vérifiée sur MIL-DC01 (`Get-ADOptionalFeature`).
- *Poste de test :* `MIL-PC01` (VM Windows 11, VLAN 15) joint au domaine, rangé dans `OU=Ordinateurs` (redirection `redircmp` faite par le Site 1) ; ouverture de session d'un employé avec `LOGONSERVER = \\MIL-DC01`.

== 4.2 Service DNS
- *Type de zones :* Zones DNS principales intégrées à Active Directory (répliquées automatiquement via les partitions d'application AD).
  - `italie.lan` (partition DomainDnsZones), mises à jour dynamiques *sécurisées uniquement*, serveurs de noms : `mil-dc01` et `rom-dc01`.
  - `_msdcs.italie.lan` (partition ForestDnsZones).
  - Zones inverses `16.172.in-addr.arpa` et `20.172.in-addr.arpa` ; PTR de MIL-DC01 enregistré (`ipconfig /registerdns`, 03/12).
- *Résolution :* Capable de résoudre en autonomie l'espace de noms `italie.lan` et les enregistrements `SRV` de l'annuaire pour les clients du site de Milan (SRV `_ldap._tcp.Milan._sites…` → `mil-dc01`).
- *Redirecteurs :* `8.8.8.8` et `1.1.1.1` depuis le 04/12 (auparavant `ROM-DC01` : la résolution d'Internet à Milan dépendait du tunnel).
- *Enregistrements du serveur web (DMZ) :* hôte `SVP-01` → `172.20.250.2` (A + PTR) et alias `www` → `SVP-01.italie.lan` (CNAME).
- *Non activés :* vieillissement / nettoyage des enregistrements ; DNSSEC (étudié, non déployé sur `italie.lan`).

== 4.3 Stratégies de groupe appliquées à MIL-DC01
- `Default Domain Controllers Policy`
- `Default Domain Policy` — verrouillage de compte *5 essais / 15 min / 15 min* (appliqué le 04/12 via l'émulateur PDC puis répliqué)
- `SEC - RDP NLA` (GPO du Site 1 liée à l'OU _Domain Controllers_) — NLA et chiffrement TLS
- GPO `AllSigned` du domaine (voir §6.2)

= 5. Services du serveur

== 5.1 DHCP
- *Rôle :* installé et *autorisé dans l'AD* (02/12). DHCP du FortiGate désactivé sur ces VLAN.

#petit(table(
  columns: (1fr, 0.8fr, 0.4fr, 2fr),
  table.header([Étendue], [Plage], [Bail], [Options]),
  [`172.20.15.0/24` (VLAN 15)], [`.20` à `.254`], [8 h], [003 `172.20.15.1` · 006 `172.20.80.30`, `172.16.80.10` · 015 `italie.lan`],
  [`172.20.30.0/24` (VLAN 30)], [`.20` à `.254`], [8 h], [003 `172.20.30.1` · 006 et 015 identiques],
  [`172.20.35.0/24` (VLAN 35)], [`.20` à `.254`], [8 h], [003 `172.20.35.1` · 006 et 015 identiques],
))

- *Mises à jour DNS :* « Always dynamically update DNS records » + mise à jour pour les clients qui ne la demandent pas (le DHCP crée les PTR).
- *Basculement (DHCP Failover, hors cours) :*
  - Relation *Milan-Rome* (étendues de Milan) : mode _Hot Standby_, MIL-DC01 *actif*, ROM-DC01 en secours, réserve 5 %, MCLT 1 h, authentification des messages activée.
  - Relation *Rome-Milan* (étendues 172.16.10.0 / 20.0 / 60.0 du Site 1) : ROM-DC01 actif, MIL-DC01 en secours.
  - Synchronisation des baux en direct sur *TCP 647*.
  - Tests validés *dans les deux sens* (03/12 et 04/12) : pendant la panne, le serveur de secours distribue des baux d'1 h (= MCLT).
  - Le basculement copie les baux mais pas les réglages des étendues : après chaque modification, `Invoke-DhcpServerv4FailoverReplication -Name Milan-Rome -Force`.
- *Hors périmètre :* le Wi-Fi (`SSID-Ag01`) reste servi par le DHCP du 60F.

== 5.2 Sauvegardes
- *Fonctionnalité :* Windows Server Backup.
- *Script :* `D:\Scripts\Sauvegarde_MIL-DC01.ps1` (dossier verrouillé : Administrators + SYSTEM).
  + Vérifications (partage joignable, place libre sur `D:`).
  + Exports dans `D:\Sauvegardes\<type>\AAAA-MM-JJ` : DHCP (`Export-DhcpServer -Leases` + `Backup-DhcpServer`), toutes les GPO (`Backup-GPO -All`), rapport HTML.
  + `wbadmin start backup -systemState -include:D:\Sauvegardes,D:\Scripts -vssFull` vers `\\ROM-DC01.italie.lan\Sauvegardes_Milan$\AAAA-MM-JJ`.
  + Si la sauvegarde a réussi : seules les *3 dernières versions* sont gardées (Windows Server Backup n'en garde qu'une sur un partage réseau).
  + Journal texte + événements Application 1000 / 1001 / 1002.
- *Planification :* tâche `\Agence1\Sauvegarde MIL-DC01`, tous les jours à *01:00*, compte *SYSTEM*, _StartWhenAvailable_.
- *Destination hors site :* partage caché `Sauvegardes_Milan$` sur ROM-DC01 — Domain Admins (contrôle total) + compte ordinateur `ITALIE\MIL-DC01$` (modification), NTFS sans héritage.
- *Sauvegardes croisées :* le Site 1 sauvegarde ROM-DC01 sur MIL-DC01 (partage `BackupRome$` → `D:\Backups\DC-Rome`).
- *Vérifications :*
  - sauvegarde manuelle du 03/12 : état du système 12,63 Go + `D:\Sauvegardes`, environ 1 h 10 ;
  - première exécution planifiée le 04/12 : réussie en 70 min (code de retour 0) ; `repadmin /showbackup` : les 5 partitions marquées sauvegardées à 02:08 ;
  - test de restauration d'un fichier (`DHCP_MIL-DC01.xml` vers `D:\Test_Restauration`) : empreintes SHA256 identiques.
- *Limites :* durée due au PERC H310 sans cache, aux disques mécaniques et au tunnel IPsec inspecté par l'IPS ; NAS Synology non configuré (règle 3-2-1 incomplète).

== 5.3 Sécurité du serveur
- *RDP :*
  - NLA (`UserAuthentication = 1`) et TLS (`SecurityLayer = 2`) imposés par la GPO `SEC - RDP NLA`.
  - Pare-feu Windows : règles « Remote Desktop » (TCP / UDP) limitées à `172.20.70.0/24` ; règle « Remote Desktop - Shadow » *désactivée*.
  - Double filtrage : policy 18 du 60F + pare-feu Windows.
  - Droit RDP réservé aux administrateurs : un compte standard est refusé (testé).
  - Audit des connexions : événements 4624 (type 10) et 4625.
- *Comptes d'administration :* comptes nominatifs `ITALIE\filipe.costa` et `ITALIE\coralie.quenon`, membres de `GG_Admins_Italie` (lui-même membre de Domain Admins).
- *SMB :* chiffrement obligatoire (`EncryptData = True`) → seuls les clients SMB 3.x sont acceptés ; SMB1 supprimé ; preuve : session de MIL-PC01 en dialecte *3.1.1*.

= 6. Sécurité : PKI (AD CS) et Stratégie PowerShell

== 6.1 Infrastructure à clés publiques (AD CS)
- *Autorité de Certification (AC) :* Autorité de Certification d'Entreprise Racine hébergée sur `ROM-DC01.italie.lan` (`italie-ROM-DC01-CA`).
- *Modèles de certificats publiés :* _Code Signing_ (Signature de code) et _Web Server_ (Serveur Web).
- *Certificats émis pour l'administration :* Chaque membre du groupe Forêt 3 dispose d'un certificat personnel _Code Signing_ dans son magasin utilisateur (`Cert:\CurrentUser\My`), incluant les comptes administrateurs opérant sur `MIL-DC01` (Coralie Quenon, Filipe Costa) — 3 certificats demandés sur `ROM-DC01`, 2 sur `MIL-DC01`.
- *Certificat du serveur web :* demande de `SVP-01` (`www.italie.lan`) soumise depuis MIL-DC01 avec `certreq` (modèle _WebServer_), valide jusqu'au 03/12/2028. `C:\Certs` ne contient que la demande (CSR) et le certificat, *pas de clé privée* (elle n'a jamais quitté SVP-01).

== 6.2 Stratégie de sécurité PowerShell (`AllSigned`)
- *GPO de domaine (`italie.lan`) :*
  - *Stratégie d'exécution :* Configurée au niveau ordinateur (`MachinePolicy`) sur *`AllSigned`* (_Autoriser uniquement les scripts signés_).
  - *Éditeurs approuvés (_Trusted Publishers_) :* Les certificats publics (`.cer`) des 5 membres du groupe Forêt 3 sont déployés centralement via GPO dans le magasin _Éditeurs approuvés_ de l'ensemble du domaine.
  - *Tests (04/12) :* `Get-ExecutionPolicy -List` → `MachinePolicy = AllSigned` ; script signé exécuté sans invite ; copie non signée refusée.
- *Inventaire des scripts signés numériquement (`Authenticode` — Statut : `Valid`) :*
  - `Get-RHUsers.ps1` (Vérification de la réplication des comptes de l'OU _Ressources Humaines_ — Liste 5)
  - `admin_setup.ps1`
  - `Deploiement_AD_Italie_V2.ps1`
  - `login_time_conf.ps1`
  - `partage_de_fichiers.ps1`
  - `role_perm_delegue.ps1`
  - `Config_DHCP_Rome.ps1`
  - `Config_Filtrage_FSRM.ps1`
- ⚠ *`Sauvegarde_MIL-DC01.ps1` ne figure pas dans cet inventaire.* Une stratégie `AllSigned` définie par GPO l'emporte sur un `-ExecutionPolicy Bypass` en ligne de commande : si le script n'est pas signé, la tâche de 01:00 échoue depuis l'activation d'`AllSigned`. À signer (`Set-AuthenticodeSignature`) ou à vérifier (§9).

= 7. Problèmes techniques rencontrés et solutions pérennes

#petit(table(
  columns: (0.8fr, 1.5fr, 2fr),
  table.header([Composant], [Problème identifié], [Résolution appliquée]),
  [*Contrôleur RAID (`PERC H310`)*], [Raccourci `Ctrl+R` inactif au démarrage et blocage de l'interface lors de l'effacement des anciennes métadonnées RAID.], [Passage par le _System Setup_ (`F2 -> Device Settings`) imposé par le mode `UEFI`, redémarrage matériel à froid, puis retrait manuel du statut _Hot Spare_ résiduel avant recréation propre des volumes `VD0` et `VD1`.],
  [*Équipements réseau (Milan)*], [Nom de domaine résiduel incorrect sur le switch et le routeur de l'agence.], [Mise à jour immédiate du domaine en `italie.lan` sur le switch et le routeur FortiGate avant la promotion du serveur.],
  [*Horloge*], [Horloge du Dell réglée en 2018 (≈ 8 ans d'écart) : promotion impossible, Kerberos tolérant 5 min d'écart.], [Heure réglée puis synchronisée sur `ROM-DC01` (`w32tm`) ; le décalage restant d'1 h venait du fuseau de `ROM-DC01`, corrigé à la source le 02/12.],
  [*Liaison avec Rome*], [Ping et DNS vers `ROM-DC01` en échec (01/12).], [`tracert` : tunnel WAN2 fonctionnel, blocage côté Site 1, corrigé par le Site 1 (ping, DNS, Kerberos, LDAP, SMB).],
  [*Promotion*], [Identifiants `ITALIE\filipe.costa` refusés alors que le compte fonctionne.], [Format UPN `filipe.costa@italie.lan` : le nom NetBIOS `ITALIE` ne se résout pas à travers le tunnel, le nom DNS oui.],
  [*Relais DHCP*], [Adresses relayées par le FortiGate jamais reçues par les PC du VLAN 15.], [Réponse revenant sans l'option 82 du switch, jetée par IP Source Guard (mode ip-mac) : option 82 du relais désactivée sur le 60F, IP Source Guard passé en mode IP seul sur `Fa0/4-13`.],
  [*DNS inverse*], [PTR des clients jamais créés.], [DHCP réglé sur « Always dynamically update » ; service DHCP ajouté à la policy 19 (les libérations et renouvellements de bail partent en unicast) ; bail renouvelé.],
  [*Réplication*], [`repadmin` → « Replication access was denied » (8453).], [Console PowerShell non élevée (UAC) → relancée en administrateur.],
  [*Tunnel WAN2*], [Tunnel tombé le 03/12 à 09:56.], [Bascule automatique SD-WAN sur le tunnel WAN1, réplication non interrompue ; câble du Site 1 remis sur le bon port de `SW3-01`, tunnel rétabli à 10:04.],
  [*Sauvegarde*], [Windows Server Backup ne garde qu'une version sur un partage réseau ; premier lancement manuel interrompu pendant `wbadmin`.], [Script avec dossiers datés et rotation sur 3 versions ; cause de l'interruption non trouvée, exécution planifiée du 04/12 réussie.],
  [*Verrouillage de compte*], [Seuil toujours à 0 après modification de la _Default Domain Policy_.], [`gpupdate` sur l'émulateur PDC (`ROM-DC01`), qui applique les stratégies de compte du domaine, puis réplication forcée vers MIL-DC01.],
  [*DNS (`www`)*], [`www.italie.lan` introuvable juste après sa création.], [MIL-DC01 interroge `ROM-DC01` en premier et avait gardé la réponse négative en cache : réplication forcée + `Clear-DnsClientCache`.],
  [*Administration AD CS*], [Absence de la console `certsrv.msc` sur `MIL-DC01`.], [Installation ciblée des outils d'administration distants (`RSAT-ADCS`) sur `MIL-DC01` sans installer localement le rôle d'autorité de certification.],
  [*GPO `AllSigned` & Certificats*], [Clés privées des certificats _Code Signing_ liées aux sessions utilisateurs sur le serveur où la demande est effectuée (`Cert:\CurrentUser\My`).], [Demande de certificat individuel depuis la session de chaque membre sur `MIL-DC01` / `ROM-DC01`, exportation des clés publiques (`.cer`) et centralisation dans la GPO _Éditeurs approuvés_ du domaine `italie.lan`.],
))

= 8. Historique des interventions

#petit(table(
  columns: (auto, auto, 1fr),
  table.header([Date], [Intervenant], [Interventions sur MIL-DC01]),
  [01/12], [Coralie], [État des lieux du Dell, sécurisation de l'iDRAC, RAID (VD0 / VD1 + hot spare), installation de Windows Server 2019, renommage en `MIL-DC01`, correction du nom de domaine sur le switch et le routeur],
  [01/12], [Filipe], [Port `Fa0/15` en VLAN 80, règles 18 à 21 du 60F, volume `D:` en GPT, IP fixe, RDP + NLA, sites AD Rome / Milan, correction de l'horloge],
  [02/12], [Filipe], [Windows Update, fuseau et source de temps, promotion en DC (DNS + GC, site Milan), vérification de la réplication, rôle DHCP et étendues, relais du 60F, jonction de `MIL-PC01`],
  [02/12], [Coralie], [Préparation du script `Get-RHUsers.ps1` et des procédures AD CS / signature de code],
  [03/12], [Filipe], [Démonstration de la réplication, DNS inverse, basculement DHCP avec `ROM-DC01`, Windows Server Backup, script et tâche de sauvegarde quotidienne, test de restauration],
  [03/12], [Coralie], [AD CS sur `ROM-DC01`, certificats _Code Signing_, signature des scripts],
  [04/12], [Filipe], [Vérification de la sauvegarde de nuit, durcissement RDP, verrouillage de compte, redirecteurs DNS, baux à 8 h, certificat du serveur web (`certreq`), SMB 3 uniquement, corbeille AD, préparation du RODC],
  [04/12], [Coralie], [GPO `AllSigned` + Éditeurs approuvés, tests d'exécution, veille DNSSEC],
  [04/12], [—], [Restitution du matériel],
  [06/12], [Filipe], [Mise à jour de la documentation (journal de bord, topologie, plan d'adressage, ce cahier)],
))

= 9. Points ouverts et évolutions prévues

- *À confirmer :* redémarrage de fin de suppression de SMB1 et mise à jour cumulative 2026-09 (`0x8024200D`) — non confirmés avant la restitution du matériel.
- *Sauvegarde et `AllSigned` :* signer `Sauvegarde_MIL-DC01.ps1` ou vérifier l'exécution de 01:00 depuis l'activation de la GPO (voir §6.2).
- *Nettoyage :* supprimer le compte de test `test.verrouillage` et le dossier `D:\Test_Restauration`.
- *Démonstration de la corbeille AD :* non faite (création d'un compte de test, suppression, `Restore-ADObject`, vérification du SID).
- *GPO `SEC - RDP NLA` (Site 1) :* chiffrement « High », limites de session et redirections pas encore appliqués.
- *Côté Rome :* ajout de `172.20.80.30` en DNS secondaire sur `ROM-DC01` à confirmer ; place libre sur le `D:` de `ROM-DC01` pour 3 versions de sauvegarde (≈ 38 Go) à vérifier.
- *Relais DHCP global du 60F :* information de l'Agence 2 à confirmer.
- *NAS Synology :* non configuré ; sauvegarde vers le NAS à mettre en place si les informations arrivent.
- *RODC (\#137) :* préparé, non installé — `TUR-RODC01` (portable de l'école), site AD `Turin`, VLAN 60 (`172.20.60.0/24`, `SW2-01 Fa0/16`), répliquant depuis MIL-DC01 ; installation en deux temps (compte pré-créé puis promotion), groupes `GG_RODC_Turin` / `GG_RODC_Turin_Admins`.
- *DNSSEC :* étudié, non déployé sur `italie.lan`.
