# Description de la table

Ces tables contiennent les informations caractérisant les séjours réalisés à l'hôpital, qu'ils soient en
hospitalisation complète (le patient ne peut pas sortir de l'hôpital), partielle (le patient est à l'hôpital pendant une plage horaire définie) ou ambulatoire (le patient entre le matin et ressort le soir après sa prise en charge). 
Un séjour hospitalier correspond à une prise en charge d'un patient au sein d'un établissement de santé, délimitée par une date d'entrée et une date de sortie. Il constitue l'unité statistique de base du PMSI et regroupe l'ensemble des actes, diagnostics et prestations réalisés de manière continue pour un même patient dans une même unité médicale. 
Quatre champs hospitaliers sont distingués dans le PMSI : 
- médecine, chirurgie et obstétrique (MCO), le champ regroupant la plupart des séjours 
- les soins de suite et de réadaptation (SSR), qui accompagnent le patient dans le recouvrement de toutes ses capacités
- l'hospitalisation à domicile (HAD)
- la psychiatrie (RIP)

Des variables spécifiques à chaque champ existent et seront traitées spécifiquement par la suite. 

⚠️ Les séjours sont à distinguer des actes et consultations externes (ACE), qui correspondent à des passages en établissement sans hébergement et sont tracés dans des tables dédiées dans le PMSI et se retrouvent dans la table PHYSICIAN_VISIT de ce projet. 


| **Nom**              | **Description**                  | **Type**        | **Obligatoire** | **Exemple**  |
|-----------------------|----------------------------------|-----------------|-----------------|--------------|
| **hospitalisation_id** | Identifiant unique du séjour hospitalier | INTEGER         | Oui             |  9805007630000003248            |
| **public_ownership** | Statut de l'établissement | VARCHAR(3)         | Oui             |0 (privé) ou 1 (public)            |
| **ben_nir_psa**       | Pseudo NIR de l'individu        | VARCHAR(20)     | Oui             | BLc8LdwTUE8VPr8K3      |
| **ben_rng_gem**       | Rang gémellaire de l'individu   | VARCHAR(1)      | Oui             | 1            |
| **hospitalisation_start_date** | Date de début de séjour            | DATE            | Oui             | 22/03/2024    |
| **hospitalisation_end_date**   | Date de fin de séjour              | DATE            | Oui             | 22/04/2024   |
| **care_site_id**      | Clé (FINESS géographique) vers la table CARE_SITE.<br>Établissement où a lieu le séjour. | INTEGER         | Non             |  980500763            |
| **hospitalisation_source_value** | Source de données (HAD, RIP, SSR, MCO) de laquelle est issue le séjour. | VARCHAR(3)     | Non             |       MCO       |
| **hospitalisation_type** | Type de séjour hospitalier (ambulatoire, hospitalisation partielle...) | VARCHAR(20)     | Non             |      A        |
| **admitting_source_value** | Mode d'entrée dans le séjour (par les urgences, depuis le domicile, transfert d'un autre hôpital...) | VARCHAR(20)     | Non             |  U            | 
| **main_diagnostic**   |   Diagnostic principal au format CIM10   |VARCHAR(20) | Non |   Z491   | 
| **other_diagnostic**   |   Autre(s) diagnostics affectant la prise en charge au format CIM10   |List | Non |  N185, C349    | 
# Description des transformations à partir du SNDS

# Filtres implémentés

Pour les quatres champs, la date de début de séjour doit être renseignée. Les codes de retour indiquant la réussite de la procédure de saisie des données administratives doivent être à 0. Les séjours en erreur et les prestations inter-établissements doivent être supprimées, comme les doublons existant jusqu'en 2017 pour les séjours de l'APHP, l'APHM et les HCL (envoyés pour le FINESS juridique et le FINESS géographique).

Ces filtres sont implémentés et commentés dans le code SAS. 

Par la suite, on fera référence :

-   Par « Tables de chaînage » aux tables :

    -   T_MCOaaC

    -   T_HADaaC

    -   T_RIPaaC

    -   T_SSRaaC
    
    -   T_cccaaC si on fait référence à la table de chaînage d'un des quatre champs
   

-   Par « Tables des séjours » aux tables :

    -   T_MCOaaB

    -   T_HADaaB

    -   T_RIPaaRSA

    -   T_SSRaaB
    
    -   T_cccaaB si on fait référence à la table des séjours d'un des quatre champs



# Description des transformations à partir du SNDS 

Les variables ci-dessous sont traitées de façon identique pour les quatre champs :

  | **Nom variable**            | **Tables sources utilisées** | **Variables utilisées** | **Règles de la transformation**                                                                                           |
|------------------------------|-----------------------------|--------------------------|--------------------------------------------------------------------------------------------------------------------------|
| **hospitalisation_id**       | T_cccaaB  | ETA_NUM&RSA_NUM ou ETA_NUM_EPMSI&RHAD_NUM  | Concaténation des deux variables établissement et séjour formant un identifiant unique pour chaque séjour hospitalier                                                                                                                       |
| **ownership** |   T_cccaaE   |  STA_ETA    |      Lecture directe                                                                                                                    |
| **ben_nir_psa**              | T_cccaaC        |  NIR_ANO_17         |  Lecture directe, chaînage possible avec IR_BEN_R  |
| **ben_rng_gem**              | T_cccaaC                  | rng_nai              | Attention, le remplissage du rang gémellaire n'est ni contrôlé, ni obligatoire. Il peut donc être impossible de distinguer deux jumeaux de même sexe ayant le même ouvreur de droit. |
| **hospitalisation_start_date** |   T_cccaaC   |  EXE_SOI_DTD    |      Lecture directe                                                                                                                    |
| **hospitalisation_end_date** | T_cccaaC      |   EXE_SOI_DTF  |   Lecture directe                                                                                                                       |
| **care_site_id**             |    T_cccaa_UM, CARE_SITE    |    care_site_id       |     eta_num_geo, jointure avec CARE_SITE                                                                                                       |
| **hospitalisation_source_value** |    T_cccaaB    |   ccc   |    prend la valeur du champ lu dans le nom de la table                                                                                                                     |


# Commentaires 

Le FINESS renseigné dans les tables de séjour (B) est un FINESS juridique pour les établissements publics et privés à but non lucratif, géographique pour les établissements privés à but lucratif. On joint donc à la table des unités médicales (UM) pour connaître le FINESS géographique de chaque entité et permettre la jointure avec CARE_SITE.

⚠️ Avant 2016, le séjour d’un patient qui passait dans plusieurs sites
géographiques d’une même entité juridique dans un ES public figurait
dans le PMSI dans un seul séjour (RSA). Pour les ES privés, il y
avait autant de séjours que de sites géographiques.
Depuis janvier 2016, harmonisation public/privé : quel que soit le statut
juridique de l’établissement, les passages successifs (date d’entrée du
2ème résumé = date de sortie du 1er résumé) d’un même patient dans
des unités médicales situées sur des sites géographiques différents,
relevant d’une même entité juridique, peuvent (?) donner lieu à la
production (et facturation pour le champ MCO) d’autant de séjours
que de passages successifs dans des entités géographiques
différentes (slide 97/294 de la [formation PMSI](uploads/2f0f80238a973ea2c2e86d0df3bd8d35/10_Formation_Initiation_au_PMSI_a_travers_le_SNDS_Mars_2026_1_.pdf)).



# Les variables ci-dessous sont traitées de façon spécifique par champ :

Pour MCO les transformations ci-après sont appliquées :
| **Variable**               | **Table source** | **Variables utilisées / règles**          | **Commentaires**                       |
| -------------------------- | ---------------- | ----------------------------------------- | -------------------------------------- |
| **hospitalisation_type**   | T_MCO_aaB        | `exe_soi_dtf = exe_soi_dtd` → ambulatoire |  |
| **admitting_source_value** | T_MCO_aaB        | ENT_MOD et STC_URG (depuis 01/03/2023)    |       Voir page 54/297 [formation PMSI](uploads/2f0f80238a973ea2c2e86d0df3bd8d35/10_Formation_Initiation_au_PMSI_a_travers_le_SNDS_Mars_2026_1_.pdf)          |
| **main_diagnostic**        | T_MCO_aaB        | DGN_PAL                                   | Format CIM-10                          |
| **other_diagnostic**       | T_MCO_aaB        | DGN_REL                                   | Format CIM-10                          |


Un format est disponible sur l'espace commun ESNDS pour les modalités de admitting_source_value (voir pages 55 à 57 de la [formation PMSI](uploads/2f0f80238a973ea2c2e86d0df3bd8d35/10_Formation_Initiation_au_PMSI_a_travers_le_SNDS_Mars_2026_1_.pdf)).

Pour SSR les transformations ci-après sont appliquées :

| **Variable**               | **Table source** | **Variables utilisées** | **Commentaires**                                                        |
| -------------------------- | ---------------- | ----------------------- | ----------------------------------------------------------------------- |
| **hospitalisation_type**   | T_SSR_aaS        | ACT_TYP                 |  page 156/294 [formation PMSI](uploads/2f0f80238a973ea2c2e86d0df3bd8d35/10_Formation_Initiation_au_PMSI_a_travers_le_SNDS_Mars_2026_1_.pdf) |
| **admitting_source_value** | T_SSR_aaS        | ENT_MOD                 |                                                                         |
| **main_diagnostic**        | T_SSR_aaB        | MOR_PRP                 | Format CIM-10                                                           |
| **other_diagnostic**       | T_SSR_aaB        | ETL_AFF                 | Format CIM-10                                                           |


L'unité de recueil  en SSR n'est pas le séjour hospitalier comme en MCO mais la semaine calendaire d'hospitalisation, du lundi au dimanche. Les informations recueillies constituent les Résumés Hebdomadaires Standardisés (RHS), qui forment un séjour hospitalier. Ils sont ici synthétisés en une ligne.

Un format est disponible sur l'espace commun ESNDS pour les modalités de hospitalisation_type (voir page 156 de la [formation PMSI](uploads/2f0f80238a973ea2c2e86d0df3bd8d35/10_Formation_Initiation_au_PMSI_a_travers_le_SNDS_Mars_2026_1_.pdf)).

Pour HAD les transformations ci-après sont appliquées :


| **Variable**               | **Table source** | **Variables utilisées** | **Commentaires**                              |
| -------------------------- | ---------------- | ----------------------- | --------------------------------------------- |
| **hospitalisation_type**   | T_HAD_aaB        | PEC_PAL                 | pages 203–212/294 [formation PMSI](uploads/2f0f80238a973ea2c2e86d0df3bd8d35/10_Formation_Initiation_au_PMSI_a_travers_le_SNDS_Mars_2026_1_.pdf)  |
| **admitting_source_value** | T_HAD_aaS        | ENT_MOD                 |                                               |
| **main_diagnostic**        | T_HAD_aaB        | DGN_PAL                 |                                               |
| **other_diagnostic**       | T_HAD_aaDMPP     | DGN_ASS_MPP             | Liste de 0 à 20 diagnostics associés (CIM-10) |



Pour PSY les transformations ci-après sont appliquées :


| **Variable**               | **Table source** | **Variables utilisées** | **Commentaires**                              |
| -------------------------- | ---------------- | ----------------------- | --------------------------------------------- |
| **hospitalisation_type**   | T_RIP_aaRSA      | FOR_ACT                 | pages 240-241/294 [formation PMSI](uploads/2f0f80238a973ea2c2e86d0df3bd8d35/10_Formation_Initiation_au_PMSI_a_travers_le_SNDS_Mars_2026_1_.pdf)    |
| **admitting_source_value** | T_RIP_aaS        | ENT_MOD                 |                                               |
| **main_diagnostic**        | T_RIP_aaRSA      | DGN_PAL                 |                                               |
| **other_diagnostic**       | T_RIP_aaRSAD     | ASS_DGN                 | Liste de 0 à 20 diagnostics associés (CIM-10) |








Suite du wiki redondante - suppression à confirmer 












Pour SSR : 

  | **Nom variable**            | **Tables sources utilisées** | **Variables utilisées** | **Règles de la transformation**                                                                                           |
|------------------------------|-----------------------------|--------------------------|--------------------------------------------------------------------------------------------------------------------------|
| **hospitalisation_id**       | T_SSR_aaB  | ETA_NUM&RHA_NUM  | Concaténation des deux variables formant un identifiant unique pour chaque séjour hospitalier                                                                                                                       |
| **sequence_num**       | T_SSR_aaB  | RHS_NUM  | Identifiant de la séquence d'un séjour (diagnostics séquence-dépendants)                                                                                                                       |
| **ownership** |   T_SSR_aaE   |  STA_ETA    |      Lecture directe                                                                                                                    |
| **ben_nir_psa**              | T_SSR_aaC        | ben_nir_psa = NIR_ANO_17         |  Lecture directe, chaînage possible avec IR_BEN_R                                           |
| **hospitalisation_start_date** |   T_SSR_aaC   |  ENT_DAT ou EXE_SOI_DTD    |      Lecture directe                                                                                                                    |
| **hospitalisation_end_date** | T_SSR_aaC      |  SOR_DAT ou EXE_SOI_DTF  |   Lecture directe                                                                                                                       |
| **care_site_id**             |     CARE_SITE    |    care_site_id       |     jointure eta_num_geo = care_site_id                                                                                                       |
| **hospitalisation_source_value** |    T_SSR_aaS    |   SSR   |                                                                                                                          |
| **hospitalisation_type**     |     T_SSR_aaS    |     ACT_TYP    |   1 = hospitalisation complète ou de semaine ; 2 = hospitalisation partielle de jour ; 3 = hospitalisation partielle de nuit ; 4 = séances (page 156/297 formation PMSI)                                                                                                             |
| **admitting_source_value**   |    T_SSR_aaS      |   ENT_MOD     |                                                                                                                          |
| **main_diagnostic**   | T_SSR_aaB |    MOR_PRP      | Au format CIM10|
| **other_diagnostic**   |    T_SSR_aaB      |   ETL_AFF     |     Au format CIM10                                                                                                                     |

L'unité de recueil n'est pas le séjour hospitalier comme en MCO mais la semaine calendaire d'hospitalisation, du lundi au dimanche. Les informations recueillies constituent les Résumés Hebdomadaires Standardisés (RHS). Un séjour hospitalier en SSR est couvert par un ou plusieurs Résumés Hebdomadaires
Standardisés (RHS). Les RHS sont restitués dans le PMSI SSR sous forme de RHA (RHS anonymisés) et suites de RHA, formant ainsi un séjour administratif. 

Pour HAD : 

  | **Nom variable**            | **Tables sources utilisées** | **Variables utilisées** | **Règles de la transformation**                                                                                           |
|------------------------------|-----------------------------|--------------------------|--------------------------------------------------------------------------------------------------------------------------|
| **hospitalisation_id**       | T_HAD_aaS  | ETA_NUM_ePMSI &RHAD_NUM  | Concaténation des deux variables formant un identifiant unique par séjour                                                                                                                    |
| **sequence_num**       | T_HAD_aaB  | SEQ_NUM  | Identifiant de la séquence d'un séjour (diagnostics séquence-dépendants)                                                                                                                       |
| **ownership** |   T_HAD_aaE   |  STA_ETA    |      Lecture directe                                                                                                                    |
| **ben_nir_psa**              | T_HAD_aaC        | ben_nir_psa = NIR_ANO_17         |  Lecture directe, chaînage possible avec IR_BEN_R                                            |
| **hospitalisation_start_date** |   T_HAD_aaC   |  ENT_DAT ou EXE_SOI_DTD    |      Lecture directe                                                                                                                    |
| **hospitalisation_end_date** | T_HAD_aaC      |  SOR_DAT ou EXE_SOI_DTF  |   Lecture directe                                                                                                                       |
| **care_site_id**             |     CARE_SITE    |    care_site_id       |     jointure eta_num_geo = care_site_id                                                                                                        |
| **hospitalisation_source_value** |    T_HAD_aaS    |   HAD   |                                                                                                              |
| **hospitalisation_type**     |     T_HAD_aaB    |     PEC_PAL    |   Infos page 202 à 212/297 formation PMSI CNAM                                                                                                       |
| **admitting_source_value**   |    T_HAD_aaS      |   ENT_MOD     |                                                                                                                          |
| **main_diagnostic**   | T_HAD_aaB |    DGN_PAL      | |
| **other_diagnostic**   |    T_HAD_aaDMPP      |   DGN_ASS_MPP     |     Liste de 0 à 20 diagnostics associés au MPP au format CIM10                                                                                                                     |

Pour PSY : 

  | **Nom variable**            | **Tables sources utilisées** | **Variables utilisées** | **Règles de la transformation**                                                                                           |
|------------------------------|-----------------------------|--------------------------|--------------------------------------------------------------------------------------------------------------------------|
| **hospitalisation_id**       | T_RIP_aaRSA  | ETA_NUM_ePMSI &RIP_NUM | Concaténation des deux variables formant un identifiant unique par séjour                                                                                                                       |
| **sequence_num**       | T_RIP_aaB  | SEQ_NUM  | Identifiant de la séquence d'un séjour (diagnostics séquence-dépendants)                                                                                                                       |
| **ownership** |   T_RIP_aaE   |  STA_ETA    |      Lecture directe                                                                                                                    |
| **ben_nir_psa**              | T_RIP_aaC       | ben_nir_psa = NIR_ANO_17         |  Lecture directe, chaînage IR_BEN_R                      |
| **hospitalisation_start_date** |   T_RIP_aaC   |  ENT_DAT ou EXE_SOI_DTD    |      Lecture directe                                                                                                                    |
| **hospitalisation_end_date** | T_RIP_aaC      |  SOR_DAT ou EXE_SOI_DTF  |   Lecture directe                                                                                                                       |
| **care_site_id**             |     CARE_SITE    |    care_site_id       |     jointure eta_num_geo = care_site_id                                                                                                         |
| **hospitalisation_source_value** |    T_RIP_aaS    |   PSY   |                                                                                                             |
| **hospitalisation_type**     |     T_RIP_aaRSA    |     FOR_ACT    |   Infos page 239/297 formation PMSI CNAM                                                                                                       |
| **admitting_source_value**   |    T_RIP_aaS      |   ENT_MOD     |                                                                                                                          |
| **main_diagnostic**   | T_RIP_aaRSA |    DGN_PAL      | 
| **other_diagnostic**   |    T_RIP_aa_RSAD    |   ASS_DGN     |     Liste de 0 à 20 diagnostics associés au format CIM10                                                                                                                     |
