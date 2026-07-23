# Description de la table

Cette table permet de stocker la date de décès des individus décédés sur
la période, ainsi que la cause initiale de décès lorsqu'elle est connue (donc lorsque le CépiDC est constitué et disponible). Sinon, on
s'en tient aux données disponibles dans le référentiel des bénéficiaires
de l'assurance maladie.

| **Nom**         | **Description**                                                                 | **Type**        | **Obligatoire** | **Exemple**     |
|------------------|---------------------------------------------------------------------------------|-----------------|-----------------|-----------------|
| **ben_nir_psa** | Pseudo NIR de l'individu                                                        | VARCHAR(20)     | Oui             | YYYYYYY         |
| **ben_rng_gem** | Rang gémellaire de l'individu                                                   | VARCHAR(1)      | Oui             | 1               |
| **date_of_death** | Date de décès de l'individu                                                  | DATE            | Oui             | 22/03/2024      |
| **cause_of_death** | Cause initiale de décès de l'individu, renseignée sous la forme d'un diagnostic CIM10 | VARCHAR(5)      | Non             |                 |
| **location_id** | Clé étrangère vers la table LOCATION. Commune où le décès de la personne est survenu. | INTEGER         | Non             |                 |

# Description des transformations à partir du SNDS

| **Nom variable** | **Tables sources utilisées** | **Variables utilisées**  | **Règles de la transformation**              |
|-------------------|------------------------------|---------------------------|-----------------------------------------------|
| **BEN_NIR_PSA**   | IR_BEN_R                    | ben_nir_psa               | Correspondance directe, jointure immédiate avec les tables citées dans le tableau. |
| **BEN_RNG_GEM**   | IR_BEN_R                    | ben_rng_gem               | Correspondance directe, jointure immédiate avec les tables citées dans le tableau. |
| **date_of_death** | <ul><li>IR_BEN_R</li><li>KI_CCI_R</li></ul> | <ul><li>IR_BEN_R : ben_dcd_dte</li><li>KI_CCI_R : ben_dcd_dte</li></ul> | <ul><li>Du début du traitement jusqu'à la date de la dernière livraison : ben_dcd_dte de KI_CCI_R.</li><li>Au-delà : ben_dcd_dte de IR_BEN_R.</li></ul> |
| **cause_of_death**| KI_CCI_R                    | dcd_cim_cod               | Si pas de donnée CépiDC, NULL.               |
| **location_id**   |        LOCATION                      |    location_id                       |                                               |

La table KI_CCI_R contient la cause initiale de décès, l'ensemble des causes de décès est disponible dans la table KI_ECD_R (une ligne par cause de décès par individu), les deux tables étant reliées par les clés dcd_idc_enc, ben_idt_ano ou ben_nir_ano.