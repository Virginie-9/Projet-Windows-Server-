#import "@local/heh-template:1.0.0": *

#show: heh-document.with(
  campus-config-fn: campus.dst-config,
  document-config-fn: config.default-document-config.with(
    title: "Plan d'adressage IP – Forêt 3 (Italie.lan)",
    description: "Projet Windows Server — Site 1 (Rome) et Agence 1 (Milan), local 2/16",
    formation: "Bachelier en Informatique",
    orientation: "Orientation Télécommunications et Réseaux",
    year: "2026 - 2027",
    authors: (
      ("Dubie Anne-Gaëlle", "anne-gaelle.dubie@std.heh.be"),
      ("Dubois Théo", "theo.dubois@std.heh.be"),
      ("Mairesse Virginie", "virginie.mairesse@std.heh.be"),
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

// Tableaux larges : texte un peu plus petit pour tenir en A4 portrait
#let petit(body) = {
  set text(size: 9pt)
  body
}
// Mise en forme des valeurs « à confirmer » (violet italique, comme sur la topologie)
#let aconf(body) = text(fill: rgb("#7b3fa0"), style: "italic", body)

Plan d'adressage de la forêt 3 (domaine `italie.lan`), établi à partir de la topologie de
l'équipe (mise à jour du 06/12/2026) et des règles du plan d'adressage du projet
(Plan-adressage_Cybersec25-26, version 1.2). Les valeurs en #aconf[violet italique] sont
prévues ou à confirmer.

= Règles d'adressage du projet

#table(
  columns: (auto, 1fr),
  table.header([Règle], [Application]),
  [Plages privées], [`172.16.0.0/12` pour les sites et agences des locaux 2/13 et 2/16 ; `192.168.0.0/16` pour les deux WAN (assimilées à des adresses publiques)],
  [Sites et agences], [`172.X.Y.Z/24` : X = 15 + n° du site ou 19 + n° de l'agence, Y = n° du VLAN, Z = n° du périphérique. Site 1 → `172.16.0.0/16`, Agence 1 → `172.20.0.0/16`],
  [Passerelles], [Chaque VLAN a sa passerelle en `.1`],
  [VLAN utilisateurs], [`.2` à `.19` : adresses réservées (imprimantes, IP fixes) ; `.20` à `.254` : pool DHCP],
  [VLAN 80 (serveurs)], [`.2` à `.99` : serveurs en adresse fixe ; `.100` à `.254` : réserve],
  [VLAN 70 (gestion)], [Routeurs `.1`–`.19`, pare-feu `.20`–`.49`, switches L2 `.50`–`.89`, switches L3 `.90`–`.119`],
  [DMZ], [`172.X.250.0/24` : `.1` passerelle, `.2`–`.99` serveurs exposés, `.100`–`.254` réserve],
  [Transit (VLAN 90)], [`172.X.90.0/30` : `.1` routeur, `.2` FortiGate],
  [VDOM], [Liaison inter-VDOM en `172.X.251.0/30`],
  [WAN], [WAN 1 : `192.168.1.0/24` (local 2/16 dans `192.168.1.128/25`) ; WAN 2 : `192.168.2.0/24` découpé en `/30`],
)

#petit(table(
  columns: (auto, auto, 1fr),
  table.header([N°], [Nom du VLAN], [Description]),
  [15], [Informatique], [Postes du département informatique],
  [20], [Commerciaux], [Postes du service commercial],
  [25], [Technique], [Personnel technique],
  [30], [Finance], [Postes du département finances],
  [35], [Marketing], [Postes de l'équipe marketing],
  [40], [RH], [Postes des ressources humaines],
  [45], [Direction], [Postes de la direction générale],
  [50], [Wi-Fi], [Points d'accès sans fil],
  [60], [VoIP], [Téléphones IP et équipements VoIP],
  [70], [Gestion], [Administration des équipements réseau],
  [80], [Serveurs], [Serveurs internes],
  [90], [Transit], [Liaisons routeur – pare-feu],
  [100], [Natif], [Trafic non tagué entre équipements réseau],
  [200], [Impasse], [Ports non utilisés, isolés],
))

= Serveurs Active Directory

#petit(table(
  columns: (1fr, 1.1fr, 0.8fr, 2.2fr, auto),
  table.header([Serveur], [Matériel], [OS], [Rôle], [Site AD]),
  [ROM-DC01], [HPE ProLiant DL320 Gen11], [Windows Server 2025], [DC racine (5 rôles FSMO), DNS, catalogue global, DHCP (étendues de Rome, secours de Milan), AD CS (`italie-ROM-DC01-CA`)], [Rome],
  [MIL-DC01 (SVP-03, AG-SVP-P-PR-03)], [Dell PowerEdge R420], [Windows Server 2019 Standard], [DC supplémentaire, DNS, catalogue global, DHCP (VLAN 15/30/35, basculement hot standby avec ROM-DC01)], [Milan],
  [#aconf[TUR-RODC01]], [#aconf[Portable de l'école]], [#aconf[Windows Server]], [#aconf[RODC (DNS en lecture seule, GC) – prévu, non installé]], [#aconf[Turin]],
))

#petit(table(
  columns: (1fr, 1fr, 1fr, 1.6fr),
  table.header([Serveur], [IPv4 / masque], [Passerelle], [DNS]),
  [ROM-DC01], [`172.16.80.10/24`], [`172.16.80.1`], [`172.16.80.10` + #aconf[`172.20.80.30` (à confirmer)]],
  [MIL-DC01], [`172.20.80.30/24`], [`172.20.80.1`], [`172.16.80.10` puis `127.0.0.1`],
  [#aconf[TUR-RODC01]], [#aconf[`172.20.60.10/24`]], [#aconf[`172.20.60.1`]], [#aconf[`172.20.80.30`]],
))

#table(
  columns: (auto, 1fr, 1.4fr),
  table.header([Site AD], [Sous-réseau associé], [Contrôleur(s) de domaine]),
  [Rome], [`172.16.0.0/16`], [ROM-DC01],
  [Milan], [`172.20.0.0/16`], [MIL-DC01],
  [#aconf[Turin]], [#aconf[`172.20.60.0/24`]], [#aconf[TUR-RODC01 (prévu)]],
)

Lien de site Rome-Milan : réplication toutes les 15 min, par le tunnel IPsec WAN2 (WAN1 en secours).

= Site 1 – Rome (VDOM Site_1) – `172.16.0.0/16`

== Réseaux

#petit(table(
  columns: (1.1fr, 1fr, 2fr),
  table.header([Réseau], [Adresse], [Détail]),
  [VLAN 10 – Invités], [`172.16.10.0/24`], [Passerelle `.1` ; DHCP ROM-DC01 (secours MIL-DC01)],
  [VLAN 20 – Utilisateurs], [`172.16.20.0/24`], [Passerelle `.1` (IP virtuelle HSRP) · SWL3-1 `.2` · SWL3-2 `.3` ; DHCP ROM-DC01 (secours MIL-DC01)],
  [VLAN 60 – VoIP], [`172.16.60.0/24`], [Passerelle `.1` ; DHCP ROM-DC01 (secours MIL-DC01)],
  [VLAN 70 – Gestion], [`172.16.70.0/24`], [Passerelle `.1` (IP virtuelle HSRP) · SWL2-1 `.11` · SWL2-2 `.12` · SWL3-1 `.2` · SWL3-2 `.3`],
  [VLAN 80 – Serveurs], [`172.16.80.0/24`], [Passerelle `.1` (IP virtuelle HSRP) · ROM-DC01 `.10`],
  [SWL3-1 ↔ SWL3-2], [`172.16.90.0/30`], [`.1` ↔ `.2`],
  [SWL3-1 ↔ FortiGate internal2], [`172.16.90.4/30`], [`.5` ↔ `.6` (FortiGate)],
  [SWL3-2 ↔ FortiGate internal3], [`172.16.90.8/30`], [`.9` ↔ `.10` (FortiGate)],
  [FortiGate internal4 ↔ routeur WAN1], [`172.16.90.12/30`], [`.13` ↔ `.14`],
  [DMZ], [`172.16.250.0/24`], [Passerelle `.1` (interface dmz) · SRV_WEB `.10`],
  [Administration], [`192.168.99.0/24`], [internal6 `.1` · LP admin `.100`],
  [Tunnels IPsec], [`172.16.252.1` / `172.16.252.2`], [VPN-AG1-WAN2 (principal) / VPN-AG1-WAN1 (secours)],
  [Loopback SLA], [`172.16.253.1/32`], [Cible des sondes SD-WAN de l'Agence 1],
))

== Équipements

#petit(table(
  columns: (1.3fr, 1fr, 1.6fr),
  table.header([Équipement], [Adresse(s)], [Interface / remarque]),
  [ST1-FW-P-PR-01 (FortiGate 60E, FortiOS 7.4.3, VDOM Site_1)], [`172.16.90.6`, `.10`, `.13` ; `192.168.2.166/30` ; `172.16.250.1` ; `192.168.99.1`], [internal2, internal3, internal4 ; internal5 (WAN2) ; dmz ; internal6 (administration)],
  [ST1-RT-P-PR-01 (routeur WAN1)], [`172.16.90.14/30` ; `192.168.1.203/26`], [Lien vers internal4 ; WAN1, passerelle `192.168.1.193`],
  [ST1-SW3-P-PR-01 (SWL3-1)], [VLAN 20 `.2` · VLAN 70 `.2` ; `172.16.90.5/30` ; lien SWL3 `172.16.90.0/30`], [Switch L3, HSRP actif ; porte ROM-DC01 (Gi1/0/36)],
  [ST1-SW3-P-PR-02 (SWL3-2)], [VLAN 20 `.3` · VLAN 70 `.3` ; `172.16.90.9/30` ; lien SWL3 `172.16.90.0/30`], [Switch L3, HSRP en attente],
  [ST1-SW2-P-PR-01 (SWL2-1)], [`172.16.70.11`], [Switch d'accès],
  [ST1-SW2-P-PR-02 (SWL2-2)], [`172.16.70.12`], [Switch d'accès],
  [ROM-DC01], [`172.16.80.10/24`], [VLAN 80],
  [SRV_WEB], [`172.16.250.10`], [DMZ du Site 1],
  [LP admin], [`192.168.99.100`], [internal6],
  [WS-01 à WS-04], [DHCP (VLAN 20)], [Postes clients],
))

== DHCP (ROM-DC01)

#petit(table(
  columns: (0.9fr, 0.8fr, 0.5fr, 2fr),
  table.header([Étendue], [Plage distribuée], [Bail], [Options]),
  [VLAN 10 – `172.16.10.0/24`], [`.20` à `.254`], [4 h], [003 `172.16.10.1` · 006 DNS publics · 015 `italie.lan`],
  [VLAN 20 – `172.16.20.0/24`], [`.20` à `.254`], [8 h], [003 `172.16.20.1` · 006 `172.16.80.10`, `172.20.80.30` · 015 `italie.lan`],
  [VLAN 60 – `172.16.60.0/24`], [`.20` à `.254`], [8 h], [003 `172.16.60.1` · 006 `172.16.80.10`, `172.20.80.30` · 015 `italie.lan` · 042 NTP `172.16.80.10`, `172.20.80.30` · 002 décalage horaire],
))

- Adresses `.1` à `.19` exclues des étendues (passerelles et adresses fixes).
- Relais DHCP (`ip helper-address`) sur SWL3-1 et SWL3-2 vers `172.16.80.10` et `172.20.80.30`.
- Basculement : relation Rome-Milan en hot standby, ROM-DC01 actif, MIL-DC01 en secours (TCP 647).

= Agence 1 – Milan (VDOM-Ag01) – `172.20.0.0/16`

== Réseaux

#petit(table(
  columns: (0.6fr, 0.9fr, 1fr, 1.3fr, 1.8fr, 0.7fr),
  table.header([VLAN / lien], [Nom], [Réseau], [Passerelle · interface 60F], [Adressage], [Ports SW2-01]),
  [15], [Informatique], [`172.20.15.0/24`], [`172.20.15.1` · internal4.15 (zone Z-Users-Ag01)], [DHCP `.20`–`.254` · MIL-DC01 (secours ROM-DC01) · bail 8 h], [Fa0/4-7],
  [30], [Finance], [`172.20.30.0/24`], [`172.20.30.1` · internal4.30 (zone Z-Users-Ag01)], [DHCP `.20`–`.254` · MIL-DC01 (secours ROM-DC01) · bail 8 h], [Fa0/8-10],
  [35], [Marketing], [`172.20.35.0/24`], [`172.20.35.1` · internal4.35 (zone Z-Users-Ag01)], [DHCP `.20`–`.254` · MIL-DC01 (secours ROM-DC01) · bail 8 h], [Fa0/11-13],
  [70], [Gestion], [`172.20.70.0/24`], [`172.20.70.1` · internal4.70], [DHCP + fixes : SW2-01 `.50`, PC Filipe `.100`], [Fa0/1-3],
  [80], [Serveurs], [`172.20.80.0/24`], [`172.20.80.1` · internal4.80], [Fixes `.2`–`.99` : SVP-02 `.10`, MIL-DC01 (SVP-03) `.30`], [Fa0/14-15],
  [#aconf[60]], [#aconf[Site distant Turin]], [#aconf[`172.20.60.0/24`]], [#aconf[`172.20.60.1` · internal4.60]], [#aconf[Fixe : TUR-RODC01 `.10`]], [#aconf[Fa0/16]],
  [100], [Natif], [`172.20.100.0/24`], [—], [—], [Trunk Gi0/1],
  [200], [Impasse], [`172.20.200.0/24`], [—], [—], [Fa0/16-24 (shutdown)],
  [20, 25, 40, 45], [Réservés], [`172.20.20 / 25 / 40 / 45.0/24`], [Supprimés du 60F], [—], [—],
  [DMZ], [Serveurs exposés], [`172.20.250.0/24`], [`172.20.250.1` · dmz], [Fixes `.2`–`.99` : SVP-01 `.2` (`www.italie.lan`, HTTPS)], [—],
  [Wi-Fi (AP)], [Réseau de l'AP], [`172.20.50.0/24`], [`172.20.50.1` · port b], [DHCP `.10`–`.20` (AP-01)], [—],
  [Wi-Fi (clients)], [SSID-Ag01 (mode tunnel)], [`172.20.51.0/24`], [`172.20.51.1` · SSID-Ag01], [DHCP `.20`–`.254`], [—],
  [Lien RT-01], [Vers le WAN1], [`172.20.90.0/30`], [`.1` RT-01 (Vlan90) · `.2` internal5], [Fixes], [—],
  [Inter-VDOM], [vlink-ag01], [`172.20.251.0/30`], [`.1` root · `.2` VDOM-Ag01], [Fixes], [—],
  [Tunnels], [VPN vers le Site 1], [`172.20.252.1` / `172.20.252.2`], [VPN-S1-WAN2 / VPN-S1-WAN1], [Fixes], [—],
  [Loopback], [LB-SLA], [`172.20.253.1/32`], [Cible des sondes du Site 1], [—], [—],
  [Réservé], [VPN d'accès (dialup)], [`172.20.110.0/24`], [—], [—], [—],
))

== Équipements

#petit(table(
  columns: (1fr, 0.6fr, 1.4fr, 1.4fr, 1.1fr),
  table.header([Nom (documentation)], [Nom court], [Matériel], [Adresse(s) IP], [Interface / port]),
  [AG-RT-P-PR-01], [RT-01], [Cisco C1111-4P], [`192.168.1.201/26` (+ `.231`) · `172.20.90.1/30`], [Gi0/0/0 (WAN1) · Gi0/1/0 (Vlan90)],
  [AG-FW-P-PR-01], [60F], [FortiGate 60F · FortiOS 7.4.13 · VDOM-Ag01 (partagé avec l'Agence 2)], [Passerelles `172.20.x.1` · wan2 `192.168.2.134/30` · internal5 `172.20.90.2/30`], [internal4 (trunk), internal5, wan2, dmz, b],
  [AG-SW2-P-PR-01], [SW2-01], [Cisco WS-C2960+24TC-L], [`172.20.70.50/24` (Vlan70)], [Gi0/1 (trunk vers internal4)],
  [AG-AP-P-PR-01], [AP-01], [FortiAP 231K], [DHCP `172.20.50.10`–`.20`], [Port b du 60F],
  [AG-SVP-V-PR-01], [SVP-01], [VM Debian · Apache HTTPS, `www.italie.lan` (Hyper-V, portable de l'école)], [`172.20.250.2/24`], [dmz],
  [AG-SVP-P-PR-02], [SVP-02], [Raspberry Pi 3B+ (Zabbix, FreeRADIUS)], [`172.20.80.10/24`], [SW2-01 Fa0/14],
  [AG-SVP-P-PR-03], [SVP-03], [Dell PowerEdge R420 · Windows Server 2019 – DC Milan (MIL-DC01)], [`172.20.80.30/24`], [SW2-01 Fa0/15],
  [—], [PC Filipe], [Portable (administration)], [`172.20.70.100/24`], [SW2-01 Fa0/2],
  [—], [PC Coralie], [Portable (administration)], [DHCP (VLAN 70)], [SW2-01 Fa0/1],
  [—], [MIL-PC01], [VM Windows 11 (client du domaine, Hyper-V sur le PC de Filipe)], [DHCP `172.20.15.x`], [SW2-01, port du VLAN 15],
  [#aconf[—]], [#aconf[TUR-RODC01]], [#aconf[Portable de l'école · RODC]], [#aconf[`172.20.60.10/24`]], [#aconf[SW2-01 Fa0/16]],
))

== DHCP (MIL-DC01)

- Étendues des VLAN 15, 30 et 35 sur MIL-DC01 (remplacent le DHCP du 60F), plage `.20`–`.254`, bail 8 h, options 003 (passerelle `.1`), 006 (`172.20.80.30`, `172.16.80.10`) et 015 (`italie.lan`).
- Relais DHCP du 60F vers `172.20.80.30` et `172.16.80.10` (option 82 du relais désactivée).
- Basculement : relation Milan-Rome en hot standby, MIL-DC01 actif, ROM-DC01 en secours (TCP 647).
- Le Wi-Fi (`SSID-Ag01`) reste servi par le DHCP du 60F.

= Interconnexions Site 1 ↔ Agence 1

#petit(table(
  columns: (1.2fr, 1.2fr, 1.3fr, 1.3fr, 1fr),
  table.header([Lien], [Réseau], [Agence 1], [Site 1], [Remarque]),
  [WAN1 (switch d'accès 2/16)], [`192.168.1.192/26` · passerelle `.193` (R1-WAN1)], [`192.168.1.201` (+ `.231` pour le VPN)], [`192.168.1.203`], [Trop lent pour l'AD ; Internet par R2-WAN1 (PAT)],
  [WAN2 – SW3-01 Fa0/1], [`192.168.2.132/30`], [wan2 `.134` ↔ SW3-01 `.133`], [—], [—],
  [WAN2 – SW3-01 Fa0/9], [`192.168.2.164/30`], [—], [internal5 `.166` ↔ SW3-01 `.165`], [—],
  [Tunnel IPsec WAN2 (principal)], [`172.20.252.1` ↔ `172.16.252.1`], [VPN-S1-WAN2 · pair `192.168.2.166`], [VPN-AG1-WAN2 · pair `192.168.2.134`], [IKEv2 · chemin de la réplication AD],
  [Tunnel IPsec WAN1 (secours)], [`172.20.252.2` ↔ `172.16.252.2`], [VPN-S1-WAN1 · pair `192.168.1.203` (mode passif)], [VPN-AG1-WAN1 · pair `192.168.1.231` (NAT-T par RT-01)], [IKEv2],
  [Sondes SD-WAN], [`172.20.253.1` ↔ `172.16.253.1`], [SLA_Site1 (ping chaque seconde)], [SLA_AG1], [—],
  [Sauvegardes], [`\\ROM-DC01\Sauvegardes_Milan$` · `\\MIL-DC01\BackupRome$`], [—], [—], [NAS non configurés : sauvegardes croisées entre les DC],
))

Flux dans le tunnel WAN2 : réplication AD (lien de site 15 min), basculement DHCP (TCP 647) et sauvegardes croisées.

= Écarts par rapport aux règles du projet

#petit(table(
  columns: (1fr, 1.2fr, 1.2fr),
  table.header([Élément], [Règle du projet], [Adressage réel]),
  [Site 1 – VLAN utilisateurs], [Un VLAN par département (15, 20 Commerciaux, 25, 30…)], [Un seul VLAN 20 « Utilisateurs » pour tous les postes],
  [Site 1 – switches (VLAN 70)], [L2 en `.50`–`.89`, L3 en `.90`–`.119`], [SWL2-1 `.11`, SWL2-2 `.12`, SWL3-1 `.2`, SWL3-2 `.3`],
  [Site 1 – transit], [`172.16.90.0/30` : `.1` routeur, `.2` FortiGate], [`172.16.90.0/30` entre les deux SWL3 ; routeur WAN1 en `172.16.90.12/30`],
  [Agence 1 – transit], [`172.20.90.1` routeur, `.2` FortiGate], [Conforme],
))
