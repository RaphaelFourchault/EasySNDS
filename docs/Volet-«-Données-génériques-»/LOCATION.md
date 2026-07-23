# Description de la table 

Cette table contient toutes les localisations utilisées dans la base de
données, auxquelles on associe, si on en dispose, les indices de
défavorisation géographique calculés pour les années 2013 et 2020 (les indices des années 2009 et 2015) sont également disponible dans la bibliothèque rfcommun. La
granularité minimale requise est le département, et la maximale est
l'adresse postale.

  | **Nom variable**      | **Description**                                                                                   | **Type**        | **Champ requis** | **Exemple**                     |
|------------------------|---------------------------------------------------------------------------------------------------|-----------------|------------------|----------------------------------|
| **location_id**        | Identifiant unique de la localisation géographique                                               | INTEGER         | Oui              | XXXXXXX                          |
| **address**            | Adresse postale de la localisation géographique                                                  | VARCHAR(200)    | Non              | 2-10 rue d’Oradour sur Glane     |
| **zip_code**           | Code INSEE historique de la localisation géographique                                            | VARCHAR(5)      | Non              | 75115                            |
| **city**               | Nom historique de la commune                                                                     | VARCHAR(50)     | Non              | Paris 15ème arrondissement       |
| **department_code**    | Code département de la localisation                                                              | VARCHAR(3)      | Oui              | 75                               |
| **county_code**        | Code région le plus récent de la localisation                                                    | VARCHAR(2)      | Non              | 11                               |
| **validity_start_date**| Date de création de la localisation, si applicable                                               | DATE            | Non              |    1955-03-31                              |
| **validity_end_date**  | Date de suppression de la localisation, si applicable                                            | DATE            | Non              |    2099-12-31                              |
| **deprive_index2013**  | Indice de défavorisation géographique calculé en 2013 pour la commune de la localisation          | NUMERIC         | Non              |     0.3782224019                             |
| **deprive_index2013_quintile**  | Quintile de défavorisation géographique calculé en 2020 pour la commune de la localisation          | NUMERIC         | Non              |         0.474874779                         |
| **deprive_index2013**  | Indice de défavorisation géographique calculé en 2013 pour la commune de la localisation          | NUMERIC         | Non              |     0.3782224019                             |
| **deprive_index2020_quintile**  | Quintile de défavorisation géographique calculé en 2020 pour la commune de la localisation          | NUMERIC         | Non              |         0.474874779                         |
| **P20_POP**  | Population calculéd en 2020 pour la commune de la localisation          | NUMERIC         | Non              |         14288                        |


# Description des transformations à partir du SNDS 

Pour cette version, on s'appuie sur les fichiers :

-   De l'INSEE, v_commune_depuis_1943.csv

-   De l'INSEE, v_commune_2023.csv

-   De l'INSEE, v_departement_2023.csv

-   D'Etalab, etalab-cs1100507-stock-20240517-0342.csv (fichier de
    l'année 2024, on le désignera par « etalab_2024 » par la suite).

-   D'Etalab, dans les fichiers historiques etalab_stock_et_nnnn1231.csv
    (on désignera leur concaténation par « etalab_historique » par la
    suite).

| **Nom variable**       | **Tables sources utilisées**                                                                                           | **Variables utilisées**                                                                                                                                     | **Règles de la transformation**                                                                                                                                                                                                 |
|-------------------------|-----------------------------------------------------------------------------------------------------------------------|------------------------------------------------------------------------------------------------------------------------------------------------------------|---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| **location_id**         |                                                                                                                       |                                                                                                                                                            | Pour les communes : hash(zip_code, city)<br>Pour les établissements : hash(address, zip_code, city)                                                                                 |
| **address**             | • etalab_2024<br>• etalab_historique                                                                             | Pour les deux tables :<br>• numvoie<br>• typvoie<br>• voie                                                                                          | Concaténation de numvoie, typvoie, voie                                                                                                                                                                                 |
| **zip_code**            | • v_commune_depuis_1943<br>• v_commune_2023<br>• etalab_2024<br>• etalab_historique                          | Pour etalab_2024 :<br>• departement<br>• Commune<br>Pour etalab_historique : cog<br>Pour v_commune_depuis_1943 :<br>• COM<br>• DATE_FIN    | Voir règles spécifiques par source : concaténation et correspondance pour les communes métropolitaines et d’Outremer                                                                                                            |
| **city**                | • v_commune_depuis_1943<br>• v_commune_2023                                                                      | Pour les deux tables : LIBELLE                                                                                                                            | Correspondance directe                                                                                                                                                                                                         |
| **department_code**     | • v_commune_depuis_1943<br>• v_commune_2023<br>• etalab_2024<br>• etalab_historique                           | Pour les tables etalab : departement<br>Pour v_commune_2023 : DEP<br>Pour v_commune_depuis_1943 : règles spécifiques pour les codes Outremer      | Extraction de substrings (SUBSTR) pour les départements et correspondance directe avec les fichiers etalab                                                                                                                 |
| **county_code**         | • v_commune_2023<br>• v_departement_2023                                                                         | Dans les deux tables INSEE : REG                                                                                                                          | Pour les fichiers etalab, récupération du code région via jointure sur le code commune, sinon correspondance directe                                                                                                         |
| **validity_start_date** | • v_commune_depuis_1943<br>• etalab_historique<br>• etalab_2024                                                | • v_commune_depuis_1943 : DATE_DEBUT<br>• etalab_historique : date_maj<br>• etalab_2024 : date_maj                                              | Dates par défaut ou spécifiques selon les types de communes ou établissements                                                                                                                                                  |
| **validity_end_date**   | • v_commune_depuis_1943<br>• etalab_historique<br>• etalab_2024                                                | • v_commune_depuis_1943 : DATE_FIN<br>• etalab_historique : date_maj, année du fichier<br>• etalab_2024 : date_maj                           | Dates calculées selon les mises à jour ou valeurs par défaut                                                                                                                                                                   |
| **deprive_index2013**   | DEFA_UU2013 (dans rfcommun)                                                                                                      |    FDEP13                                                                                                                                                     |         correspondance directe avec la table   |
| **deprive_index2013_quintile**   | DEFA_UU2013 (dans rfcommun)                                                                                                      |    quintile_pop                                                                                                                                                  |       correspondance directe avec la table     |
| **deprive_index2020**   | DEFA_UU2020        (dans rfcommun)                                                                                                 |         FDEP20                                                                                                                                                     |  correspondance directe avec la table  |
| **deprive_index2020_quintile**   | DEFA_UU2013 (dans rfcommun)                                                                                                      |     FDEP20_QUINT_POP                                                                                                                                                   |     correspondance directe avec la table       |
| **P20_POP**   | DEFA_UU2020 (dans rfcommun)                                                                                                      |      P20_POP                                                                                                                                              |      correspondance directe avec la table      |
