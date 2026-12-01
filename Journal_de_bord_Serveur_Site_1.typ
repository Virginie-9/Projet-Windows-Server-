#import "@local/heh-template:1.0.0": *

#show: heh-document.with(
  campus-config-fn: campus.dst-config,
  document-config-fn: config.default-document-config.with(
    title: "Journal de bord – ST1-SVP-P-PR-01",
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
  [Nom du serveur], [ST1-SVP-P-PR-01],
  [Nom du domaine], [Italie.lan],
  [Nom de la forêt], [Italie.lan (Forêt 3)],
  [Site AD de ce DC], [Rome],
  [Rôle dans la forêt], [Contrôleur de domaine racine, catalogue global],
  [IPv4 / masque], [172.16.80.10 / 24 (à confirmer)],
  [Passerelle], [172.16.80.1 (IP virtuelle HSRP du VLAN 80, active sur SWL3-2)],
  [DNS], [127.0.0.1 au départ ; une fois Milan en ligne : 172.20.80.30 puis 127.0.0.1],
  [VLAN / port], [VLAN 80 Serveurs, SWL3-2 Gi1/0/10],
  [Système], [Windows Server 2025, en anglais],
  [Niveau fonctionnel], [Forêt et domaine en Windows Server 2016 (DC de Milan en 2019)],
  [DC partenaire], [Milan, Windows Server 2019, 172.20.80.30, réplication par le VPN WAN2],
  [Équipe], [Mairesse Virginie, Dubois Théo, Dubie Anne-Gaëlle],
)

= Matériel, stockage et rôles

Tout le Site 1 tient sur ce serveur physique : chaque rôle installé s'ajoute ici avec sa date.

#table(
  columns: (auto, 1fr),
  table.header([Élément], [Valeur]),
  [Matériel], [HPE ProLiant DL320 Gen11],
  [Firmware], [UEFI, Secure Boot et TPM activés (à vérifier)],
  [RAID], [Niveau et nombre de disques à compléter],
  [C:], [Windows et rôles],
  [D:], [NTDS, SYSVOL et journaux AD],
  [E:], [Données partagées (FSRM, quotas, filtrage)],
)

#table(
  columns: (1fr, auto, auto, auto),
  table.header([Rôle ou fonctionnalité], [Installé le], [Par], [User story]),
  [AD DS], [], [], [US02],
  [DNS], [], [], [US02],
  [DHCP], [], [], [US07],
  [File Server Resource Manager], [], [], [US10],
  [AD CS], [], [], [US16],
  [Windows Server Backup], [], [], [US15],
)

= Journal des interventions

Une ligne par intervention, la plus récente en haut. La colonne _Preuve_ renvoie à une
capture ou un export horodaté rangé dans le dossier des preuves.

#petit(table(
  columns: (auto, auto, auto, 1.6fr, 1fr, auto),
  table.header([Date et heure], [Qui], [US / tâche], [Ce qui a été fait], [Résultat], [Preuve]),
  [01/12/2026],
  [Virginie],
  [—],
  [Script FortiGate VLAN 80 préparé : routes 80/81, règles 800 à 803],
  [Préparé, pas encore appliqué],
  [`script_VLAN80_Site1.txt`],
  ..vides(6),
))

= Tests et preuves

Une ligne par critère d'acceptation du backlog : c'est ce tableau qu'on montre en sprint
review pour faire valider une story.

#petit(table(
  columns: (auto, 2fr, 1.5fr, 1fr, auto, 1fr),
  table.header([US], [Test], [Résultat attendu], [Résultat obtenu], [Date], [Preuve]),
  [US02], [`dcdiag` sur le DC], [Aucun test en échec], [], [], [],
  [US02],
  [`nslookup` d'un nom interne et d'un nom Internet depuis un client],
  [Les deux répondent],
  [], [], [],
  [US04],
  [Compter les comptes créés par le script],
  [Autant que de lignes dans le fichier Employés],
  [], [], [],
  [US06],
  [`Get-ADUserResultantPasswordPolicy` sur un membre de Direction],
  [La PSO de 20 caractères s'applique],
  [], [], [],
))

= Incidents et dépannage

Chaque problème rencontré, même résolu en cinq minutes : c'est la base de la procédure
de dépannage demandée en livrable.

#petit(table(
  columns: (auto, 1fr, 1fr, 1fr, 1fr, auto),
  table.header([Date], [Symptôme], [Cause trouvée], [Solution], [Commandes utiles], [Statut]),
  ..vides(6),
))

= Décisions et justifications

Les choix qu'on devra défendre en sprint review, avec qui a décidé et pourquoi.

#table(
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
  [Passerelle HSRP du VLAN 80 active sur SWL3-2],
  [Le DC y est branché : le trafic reste symétrique avec le FortiGate],
  [Équipe Site 1],

  [01/12/2026],
  [Réplication AD par le VPN WAN2, WAN1 en secours],
  [Le WAN1 est trop lent pour l'AD],
  [Site 1 + Agence 1],

  ..vides(4, n: 1),
)

= Inventaires

Ce qui existe sur le serveur, tenu à jour à chaque ajout.

== GPO

#table(
  columns: (1fr, auto, 1fr, auto),
  table.header([Nom de la GPO], [Liée à], [Ce qu'elle fait], [US]),
  ..vides(4),
)

== Scripts

#petit(table(
  columns: (1fr, 1fr, auto, auto, 1fr),
  table.header([Script], [Rôle], [Version], [Signé], [Emplacement]),
  [Import des employés], [Création des comptes depuis le CSV], [], [Non], [],
  [Liste des utilisateurs RH], [Exigence du cahier des charges], [], [Non], [],
))

== Sauvegardes

#table(
  columns: (1fr, auto, auto, auto),
  table.header([Quoi], [Destination], [Fréquence], [Dernier test de restauration]),
  [État du système (AD, DNS, DHCP)], [], [], [],
  [Volume E: (données partagées)], [], [], [],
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
