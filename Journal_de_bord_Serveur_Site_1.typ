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
  [Nom du serveur], [ROM-DC01],
  [Nom du domaine], [Italie.lan],
  [Nom de la forêt], [Italie.lan (Forêt 3)],
  [Site AD de ce DC], [Rome],
  [Rôle dans la forêt], [Contrôleur de domaine racine, catalogue global],
  [IPv4 / masque], [172.16.80.10 / 24 (plage serveurs .2 à .99 du plan d'adressage)],
  [Passerelle], [172.16.80.1 (IP virtuelle HSRP du VLAN 80)],
  [DNS], [127.0.0.1 au départ ; une fois Milan en ligne : 172.20.80.30 puis 127.0.0.1],
  [VLAN / port], [VLAN 80 Serveurs, SWL3-1 Gi1/0/36 (à confirmer avec `show standby brief`)],
  [Système], [Windows Server 2025, en anglais],
  [Niveau fonctionnel], [Forêt et domaine en Windows Server 2016 (DC de Milan en 2019)],
  [DC partenaire], [Milan, AG-SVP-P-PR-03, Windows Server 2019, 172.20.80.30, réplication par le VPN WAN2],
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
  columns: (auto, auto, 0.7fr, 1.6fr, 1fr, 1fr),
  table.header([Date et heure], [Qui], [US / tâche], [Ce qui a été fait], [Résultat], [Preuve]),
  [01/12/2026 16:20],
  [Virginie],
  [US03, US04 (\#18, \#25)],
  [Script PowerShell unique `Deploiement_AD_Italie.ps1` : 28 OU, groupes globaux et de domaine local (AGDLP), redircmp, PSO 15 caractères, import des 242 employés, 17 responsables, vérification finale],
  [Écrit ; à tester en `-WhatIf` sur le DC une fois promu],
  [`Deploiement_AD_Italie.ps1`],

  [01/12/2026 15:20],
  [Virginie],
  [\#4],
  [Vérification sur le FortiGate des routes 80/81 et des règles 800 à 803],
  [Script appliqué en entier ; route principale encore via SWL3-2],
  [Sorties `show firewall policy` 800 à 803 et table de routage],

  [01/12/2026 11:50],
  [Virginie],
  [\#8],
  [Export de l'onglet Liste5 de Employés.xlsx (forêt 3) en CSV UTF-8, séparateur point-virgule],
  [242 employés, identique à l'Excel],
  [`Employes_Liste5.csv`],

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
  [01/12/2026],
  [Route principale du VLAN 80 par SWL3-2 alors que le DC serait sur SWL3-1],
  [Le brief d'origine plaçait le DC sur SWL3-2 ; le câblage a changé depuis],
  [Si confirmé, inverser les distances pour un routage symétrique avec la passerelle HSRP active],
  [`show standby brief` sur SWL3-1],
  [Ouvert],

  [01/12/2026 11:50],
  [Employés.xlsx contient 11 onglets de listes différentes],
  [Une liste par forêt],
  [Liste n°5, indiquée pour la forêt 3 dans le tableau des groupes],
  [—],
  [Résolu],

  ..vides(6, n: 1),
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
  [`Deploiement_AD_Italie.ps1`], [Structure de l'annuaire et import des employés (US03, US04)], [1.0 (01/12/2026)], [Non], [Projet Cyber, à copier dans `C:\Scripts` du DC],
  [`script_VLAN80_Site1.txt`], [FortiGate : VLAN 80, réplication AD, sortie Internet, RDP admin], [01/12/2026], [—], [Projet Cyber],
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
