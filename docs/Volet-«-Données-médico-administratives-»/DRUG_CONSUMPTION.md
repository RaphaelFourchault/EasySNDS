# Description de la table

Tables des passages en pharmacie avec achat de médicament prescrit par
un professionnel de santé. Il s'agit des médicaments retirés en
pharmacie de ville ou rétrocédés à la pharmacie de l'hôpital.

| **Nom variable** | **Description** | **Type**       | **Obligatoire** | **Exemple** |
|-------------------|-----------------|----------------|------------------|-------------|
| **visit_id**      | Identifiant unique de la visite à la pharmacie. | INTEGER     | Oui          |             |
| **ben_nir_psa**   | Pseudo NIR de l'individu. | VARCHAR(20) | Oui          | YYYYYYY     |
| **ben_rng_gem**   | Rang gémellaire de l'individu. | VARCHAR(1)  | Oui          | 1           |
| **prescription_date** | Date de la prescription. | DATE        | Non          |             |
| **collection_date**   | Date de la collecte en pharmacie. | DATE        | Oui          |             |
| **pharmacist_id** | Pharmacien de ville ayant dispensé le médicament, si applicable. | INTEGER     | Non          |             |
| **prescriptor_id** | Professionnel de santé ayant prescrit le médicament, si applicable. | INTEGER     | Non          |             |
| **hospital_id**   | Clé étrangère vers la table CARE_SITE. Hôpital où le médicament a été rétrocédé, si applicable. | INTEGER     | Non          |             |
| **drug_id**       | Clé étrangère vers la table DRUG. Identifiant du médicament. | INTEGER     | Oui          |             |
| **quantity**      | Quantité de médicament délivrée. | NUMERIC     | Non          |             |

# Description des transformations à partir du SNDS

 | **Nom variable**   | **Tables sources utilisées** | **Variables utilisées** | **Règles de la transformation** |
|---------------------|------------------------------|--------------------------|----------------------------------|
| **visit_id**        |                              |                          |Hachage des clés qui identifient le passage en pharmacie de ville ou hospitalière|
| **ben_nir_psa**     | IR_BEN_R                     |                          |Correspondance directe            |
| **ben_rng_gem**     | IR_BEN_R                     |                          |Correspondance directe            |
| **prescription_date** | ER_PRS_F                   |pre_pre_dtd               |On se restreint aux lignes jointes avec ER_PHA_F et ER_UCD_F|
| **collection_date** | ER_PRS_F                     |exe_soi_dtd               |On se restreint aux lignes jointes avec ER_PHA_F et ER_UCD_F|
| **pharmacist_id**   | ER_PRS_F                     |pfs_exe_num               |Correspondance directe            |
| **prescriptor_id**  | ER_PRS_F                     |pfs_pre_num               |Correspondance directe            |
| **hospital_id**     | CARE_SITE                    |care_site_id              |Clé de jointure vers location_id de l’officine de dispensation. On prend le location_id pour lequel collection_date est entre validity_start_date et validity_end_date. La jointure se fait avec etb_pre_fin, lorsque la ligne est dans ER_UCD_F. etb_pre_fin est un finess géographique sur 8 caractère : pour effectuer la jointure avec CARE_SITE, il faudra prendre les 8 premiers caractères de care_site_registration_number|
| **drug_id**         | DRUG                         |                          |<ul><li>Pour ER_PHA_F : jointure sur pha_prs_c13 = cip13_code</li><li>ER_UCD_F : jointure sur ucd_ucd_cod = ucd7_code</li></ul> |
| **quantity**        | <ul><li><b>ER_PHA_F</b> </li> <li><b>ER_UCD_F</b> </li> <li><b>ER_PRS_F</b> </li></ul>  | <ul><li><b>ER_PHA_F</b> : <code>pha_act_qsn</code></li> <li><b>ER_UCD_F</b> : <code>ucd_dlv_nbr</code></li> <li><b>ER_PRS_F</b> : <code>prs_act_qte</code></li></ul> |<ul><li>Pour les médicaments délivrés en officine, les quantités <code>pha_act_qsn</code> présentes dans <b>ER_PHA_F</b> représentent un nombre de boîtes délivrées lors de la prestation. Cette quantité est signée, car il peut y avoir des régularisations, on cherche donc à regrouper les quantités d’un médicament liées à un même passage en pharmacie. On peut ainsi sommer toutes les quantités pour éviter de compter deux fois un passage à tort. Par exemple, si une vente de 2 boîtes du médicament A a lieu, mais que <code>pha_act_qsn</code> est noté à 1, on aura trois lignes : <ul><li>A, 1</li><li>A, -1</li><li>A, 2</li></ul></li> <li>Pour les médicaments rétrocédés de l’hôpital, c’est le même principe, sauf que la quantité <code>ucd_dlv_nbr</code> présente dans <b>ER_UCD_F</b> n’est pas signée. Pour l’exemple précédent, on aura donc les trois lignes suivantes dans <b>ER_UCD_F</b> : <ul><li>A, 1</li><li>A, 1</li><li>A, 2</li></ul></li> <li>On doit donc ajouter le signe de la quantité renseignée dans la table des prestations <b>ER_PRS_F</b>, <code>prs_act_qte</code>. Dans le cas précédent, <code>prs_act_qte</code> est : <ul><li>Positif</li><li>Négatif</li><li>Positif</li></ul></li></ul>|
