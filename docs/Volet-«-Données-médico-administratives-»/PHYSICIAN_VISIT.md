# Description de la table

Table qui permet de suivre les consultations, visites et actes médicaux en ville, en clinique, en centre de santé et en hôpital (activité et consultations externes des hôpitaux publics). Les tables sources sont nombreuses : ER_PRS_F, ER_ETE_F, T_xxxaa_CSTC, T_xxxaa_FCSTC (xxx le champ hospitalier concerné, aa l'année) et le périmètre des actes et consultations en ville retenus peut ne pas être rigoureusement identique aux sources hospitalières. 


Pour l'activité libérale en ville - issue de ER_PRS_F et sans correspondance (9 clés de jointure moins REM_TYP_AFF) dans ER_ETE_F, les filtres suivants sont retenus : 
- pse_spe_cod not in (0,99, 34) : le PS est un médecin généraliste ou spécialiste 
- pfs_exe_num <> '00000000' and pfs_exe_num is not null : le PS est identifiable dans la table des professionnels DA_PRA_R
- prs_dpn_qlp <> '71' and dpn_qlf <> '71' : la prestation a donné lieu à un remboursement 
- prs_nat_ref=bse_prs_nat : si plusieurs lignes apparaissent pour une même consultation (compléments d'actes), ce filtre permet de ne conserver que la ligne associée à la prestation qui déclenche le remboursement donc la prestation principale


Pour l'activité en centre de santé ou clinique privée, issue de ER_ETE_F joint à ER_PRS_F, les filtres suivants sont retenus :
- (etb_cat_rg1 > 1203 AND ete_cat_cod <> 114) OR ete.ete_cat_cod BETWEEN 362 AND 422 (filtre Cécile): filtre excluant les hôpitaux publics et les hôpitaux militaires
- ETE_IND_TAA ne 1 or ETE_IND_TAA is missing (filtre HDH) : filtre excluant la tarification à l'activité des établissement publics
- mdt_cod in (0, 7, 19) : filtre conservant 0 = l'activité des centres de santé, 7 = les actes et consultations externes, 19 = traitements et cures ambulatoires
- pse_spe_cod not in (0,99, 34) : le PS est un médecin généraliste ou spécialiste 

Sont donc conservées les lignes qui ne sont pas issues d'un hôpital public, qui correspondent à une activité externe et non une hospitalisation, et pour lesquelles un médecin généraliste ou spécialiste est intervenu.

Pour les ACE des hôpitaux publics, issus des tables T_xxxaa_CSTC et T_xxxaa_FCSTC, les filtres suivants ont été utilisés :
- exe_spe is not null : on doit connaitre la spécialité du PS effectuant la prestation
- exe_spe not in (0, 19, 21, 24, 25, 26, 27, 28, 29, 30, 39, 40, 50, 51, 52, 53, 54, 55, 56, 57, 60, 61, 62, 53, 64, 65, 66, 67, 68, 99, 86, 87, 88, 89) : le PS est un médecin généraliste ou spécialiste 

| **Nom variable**                    | **Description**            | **Type**      | **Obligatoire** | **Exemple**   |
|--------------------------------------|----------------------------|---------------|-----------------|---------------|
| **ben_nir_psa**                      | Pseudo NIR de l'individu   | VARCHAR(20)   | Oui             | YYYYYYY       |
| **ben_rng_gem**                      | Rang gémellaire de l'individu | VARCHAR(1)    | Oui             | 1             |
| **visit_date**                       | Date de la visite          | DATE          | Oui             | 1             |
| **care_site_id**                     | Clé étrangère vers la table CARE_SITE, établissement où a lieu la visite | INTEGER      | Non             | 22/03/2024    |
| **is_responsible_practitionner**     | Indiquant si le professionnel de santé est le médecin traitant de la personne au moment de la visite | BOOLEAN      | Non             |               |
| **provider_practice**              | Identifiant du médecin et de son cabinet, clé vers la table PROVIDER | VARCHAR(20)   | Oui             |               |
| **physician_specialty**              | Spécialité médicale du praticien | VARCHAR(20)   | Oui             |               |
| **hospital_outpatient_services**              | Actes et consultations externes | VARCHAR(20)   | Oui             |               |


# Description des transformations à partir du SNDS

| **Nom variable**                   | **Tables sources utilisées** | **Variables utilisées** | **Règles de la transformation** |
|-------------------------------------|-----------------------------|--------------------------|---------------------------------|
| **ben_nir_psa**                     |        ER_PRS_F & ER_ETE_F                     |         ben_nir_psa                 |           Correspondance directe                      |
| **ben_rng_gem**                     |        ER_PRS_F & ER_ETE_F                      |         ben_rng_gem                 |            Correspondance directe                      |
| **visit_date**                      |           ER_PRS_F & ER_ETE_F                  |    exe_soi_dtd                      |       Correspondance directe                            |
| **care_site_id**                    |       ER_ETE_F    ou T_xxxaa_fcstc                  |  etb_exe_fin ou eta_num                        |     etb_exe_fin si ligne issue de ER_ETE_F, eta_num_geo si ligne issue d'une table T_xxxaa_fcstc, manquant si dans ER_PRS_F sans correspondance dans ER_ETE_F                         |
| **is_responsible_practitionner**                     |        ER_PRS_F                      |         pfs_exe_num et prs_mtt_num                 |            si pfs_exe_num = prs_mtt_num -> est le médecin traitant, jamais le cas si issu de  T_xxxaa_FCSTC                   |
| **provider_practice**             |        ER_PRS_F       |     pfs_exe_num                     |         Correspondance directe                        |
| **physician_specialty**             |       ER_PRS_F ou T_xxxaa_FCSTC                      |              pfs_spe_cod ou exe_spe            |    Correspondance directe et omenclature                             |
| **hospital_outpatient_services**             |    ER_ETE_F    ou T_xxxaa_fcstc                            |   mdt_cod                        |   si MDT_COD = 7 dans ER_ETE_F, alors c'est un ACE, si la ligne provient de    T_xxxaa_FCSTC c'est également un ACE                           |
