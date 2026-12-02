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
      ("Quenon Coralie", "[adresse e-mail]"),
      ("Silva Da Costa Filipe", "[adresse e-mail]"),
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
  [VLAN 80 Serveurs sur les switches ; justification des niveaux de RAID ;
   cahier de bord du serveur],
  [\#3, \#7],
  [\#3 fait, RAID et \#7 en cours],
  [À compléter],

  [Dubie Anne-Gaëlle],
  [Cahier de bord du serveur],
  [\#7],
  [En cours],
  [À compléter],

  [Quenon Coralie],
  [Préparation matérielle et nettoyage du serveur Dell R420 ; effacement des configurations
   (Lifecycle Controller / iDRAC)],
  [\#114, \#115],
  [En cours],
  [À compléter],

  [Silva Da Costa Filipe],
  [Switch SW2-01 et règles du FortiGate 60F pour le serveur de Milan ; renommage du serveur ;
   IP statique et DNS primaire pointant vers Rome],
  [\#121, \#124],
  [\#124 fait, le reste en cours],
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
- Le DC en lecture seule (RODC) : celui de Milan ou un troisième serveur ?

== Mercredi 02/12/2026

#journee(
  [Mairesse Virginie], [], [], [], [],
  [Dubois Théo], [], [], [], [],
  [Dubie Anne-Gaëlle], [], [], [], [],
  [Quenon Coralie], [], [], [], [],
  [Silva Da Costa Filipe], [], [], [], [],
)

*Décisions du jour*
- 

== Jeudi 03/12/2026 — sprint review 1

#journee(
  [Mairesse Virginie], [], [], [], [],
  [Dubois Théo], [], [], [], [],
  [Dubie Anne-Gaëlle], [], [], [], [],
  [Quenon Coralie], [], [], [], [],
  [Silva Da Costa Filipe], [], [], [], [],
)

*Retour de la sprint review*
- [User stories validées, remarques du Product Owner.]

= Points ouverts

#petit(table(
  columns: (auto, 1fr, auto, auto),
  table.header([Ouvert le], [Point], [Qui], [Statut]),
  [01/12/2026], [Confirmer sur quel switch est branché ROM-DC01 (`show standby brief`) et
   inverser si besoin les distances des routes 80/81 sur le FortiGate], [Virginie, Théo], [Ouvert],
  [01/12/2026], [Placer NTDS et SYSVOL sur le RAID 1 (le cours déconseille le RAID 5 pour la base AD)], [Théo], [Ouvert],
  [01/12/2026], [Désigner les employés de Milan (groupe `GG_Utilisateurs_Milan`)], [Agence 1], [Ouvert],
  [01/12/2026], [Règles FortiGate miroirs côté Agence 1 pour la réplication AD], [Agence 1], [Ouvert],
  ..vides(4, n: 1),
))
