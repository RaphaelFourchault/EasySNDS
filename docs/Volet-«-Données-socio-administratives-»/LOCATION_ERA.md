# Description de la table

Cette table contient l'historique des lieux de résidence d'un bénéficiaire. Dans le SNDS, la commune de résidence est renseignée dans le référentiel patient IR_BEN_R (dernière résidence connue) et dans la table de prestations ER_PRS_F (variables BEN_RES_DPT et BEN_RES_COM) avec le code commune INSEE ; dans les tables du PMSI avec le code postal. Des informations complémentaires sont disponibles sur la page Localisation géographique des bénéficiaires du HDH : https://documentation-snds.health-data-hub.fr/snds/fiches/localisation_geographique_beneficiaires.html

La table LOCATION_ERA utilise uniquement les données de la table de prestations ER_PRS_F. On crée pour chaque bénéficiaire autant de lignes que d'épisodes de localisation. 

# ⚠️ Avertissement sur la qualité des données remontées dans ER_PRS_F

En théorie, lors d'une consultation chez un PS, celui-ci doit renseigner la commune de résidence de l'ouvreur de droits; en pratique cela est rarement fait. La connaissance principale de la commune de résidence provient donc de la mise à jour de la carte vitale en pharmacie. L'information renseignée est donc par nature imparfaite : fiabilité limitée si renseignée, non renseignée pour les non-consommants, parcellaire pour les assurés rarement bénéficiaires de soins. 

On notera que le lieu de résidence disponible dans le SNDS est celui de l'ouvreur de droit au moment où a lieu le remboursement. Si le bénéficiaire est ayant droit, ou si la demande de remboursement a été envoyée après le soin, on ne peut pas déduire avec certitude le lieu de résidence de la personne au moment du soin.

# :trophy:  Pour aller plus loin. 
L'utilisateur peut affiner la table d'historique des lieux de résidence en utilisant les informations présentes dans le PMSI. Les codes de Némo Gouaud Gosteau font cela en créant un panel mensuel de localisation des bénéficiaires [creation_panel_sante_v2.qmd](uploads/f3fff6a7fcd17599517290f3798ce204/creation_panel_sante_v2.qmd) .



| **Nom variable**   | **Description**                           | **Type**     | **Champ requis** | **Exemple** |
|---------------------|-------------------------------------------|--------------|-------------------|-------------|
| **ben_nir_psa**     | Pseudo NIR de l'individu                 | VARCHAR(20)  | Oui               | YYYYYYY     |
| **ben_rng_gem**     | Rang gémellaire de l'individu            | VARCHAR(1)   | Oui               | 1           |
| **location_start_year** | Année d'arrivée sur le lieu de résidence | INTEGER     | Oui               | 2012        |
| **location_start_month** | Mois d'arrivée sur le lieu de résidence | INTEGER     | Non               | 01          |
| **location_end_year** | Année de départ du lieu de résidence    | INTEGER      | Non               | 2016        |
| **location_end_month** | Mois de départ du lieu de résidence    | INTEGER      | Non               | 03          |
| **location_id**     | Clé étrangère vers la table LOCATION. Commune de résidence de la personne sur la période. | INTEGER | Oui       |             |

# Description des transformations à partir du SNDS

| **Nom variable**       | **Tables sources utilisées** | **Variables utilisées**        | **Règles de la transformation**                                                                                                      |
|-------------------------|------------------------------|---------------------------------|---------------------------------------------------------------------------------------------------------------------------------------|                                                                                                                                      
| **ben_nir_psa**         | IR_BEN_R                    | ben_nir_psa                     | Correspondance directe, jointure immédiate avec ER_PRS_F.                                                                             |
| **ben_rng_gem**         | IR_BEN_R                    | ben_rng_gem                     | Correspondance directe, jointure immédiate avec ER_PRS_F.                                                                             |
| **location_start_year** | ER_PRS_F                    | flx_trt_dtd                     | Première année d'enregistrement de la commune de résidence. L'année est extraite de la variable <code>flx_trt_dtd</code>.<li>Il s'agit de la date de traitement de la prestation et non de la date de soin. |
| **location_start_month**| ER_PRS_F                    | flx_trt_dtd                     | Premier mois d'enregistrement de la commune de résidence. Le mois est extrait de la variable <code>flx_trt_dtd</code>.                                   |
| **location_end_year**   | ER_PRS_F                    | flx_trt_dtd                     | Dernière année d'enregistrement de la commune de résidence sur une période continue. Il s'agit de la dernière année pour laquelle la variable est encore observée au 31/12. |
| **location_end_month**  | ER_PRS_F                    | flx_trt_dtd                     | Dernier mois d'enregistrement de la commune de résidence sur une période continue. Il s'agit du dernier mois pour lequel la variable est encore observée au 31/12. |
| **location_id**     | ER_PRS_F                    | ben_res_com, ben_res_dpt, flx_trt_dtd | Clé étrangère de la table LOCATION. <ul><li>On calcule le code commune en suivant [l'algorithme produit par la CNAM](https://documentation-snds.health-data-hub.fr/snds/fiches/localisation_geographique_beneficiaires.html#construction-de-la-localisation-dans-le-sniiram).</li><li>On effectue la jointure sur : <ul><li>le code commune obtenu,</li><li>et <code>flx_trt_dtd</code> compris entre <code>validity_start_date</code> et <code>validity_end_date</code> de la table LOCATION.</li></ul></li></ul> |





