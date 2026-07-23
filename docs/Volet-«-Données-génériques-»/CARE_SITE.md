# Description de la table 

On répertorie ici les sites de soin présents dans la base de données. Il
s'agit, entre autres, des pharmacies, hôpitaux, et centres de santé.

| **Nom variable**                 | **Description**                                            | **Type**       | **Champ requis** | **Exemple** |
|----------------------------------|-----------------------------------------------------------|----------------|------------------|-------------|
| **care_site_id**                 | Identifiant unique du site de soin                        | INTEGER        | Oui              |             |
| **care_site_name**               | Adresse postale du site de soin                           | VARCHAR(200)   | Non              |             |
| **care_site_registration_number**| Numéro FINESS géographique du site de soin                | VARCHAR(9)     | Non              |             |
| **location_id**                  | Clé étrangère vers la table LOCATION.<br>Identifiant de la localisation du site de soin. | INTEGER        | Non              |             |
| **libcategagretab**                  | Libellé de la catégorie d'agrégat de l'établissement | VARCHAR(200)        | Non              |             |
|**validity_start_date**           | Date de début de validité des informations pour l'établissement ayant un certain numéro FINESS géographique  | DATE           |Oui               |               |
|**validity_end_date**             | Date de fin de validité des informations pour l'établissement ayant un certain numéro FINESS géographique  | DATE           |Oui               |               |

# Description des transformations à partir du SNDS 

Pour cette version, on s'appuie sur les fichiers :

-   D'Etalab, etalab-cs1100507-stock-20240517-0342.csv (fichier de
    l'année 2024, on le désignera par « etalab_2024 » par la suite).

-   D'Etalab, dans les fichiers historiques etalab_stock_et_nnnn1231.csv
    (on le désignera par « etalab_historique » par la suite.

-   On choisit ici de retenir le FINESS géographique de l'établissement.

| **Nom variable**            | **Tables sources utilisées** | **Variables utilisées**                                  | **Règles de la transformation**                                                                                                                                                                 |
|-----------------------------|-----------------------------|---------------------------------------------------------|-----------------------------------------------------------------------------------------------------------------------------------------------------------|
| **care_site_id**            | - etalab_2024<br>- etalab_historique | Rs<br>nofinesset<br>nofinessj                        | Hachage des trois variables concaténées.                                                                                                                  |
| **care_site_name**          | - etalab_2024<br>- etalab_historique | Pour les deux tables : rs                             | Correspondance directe.                                                                                                                                  |
| **care_site_registration_number** | - etalab_2024<br>- etalab_historique | nofinesset                                            | Correspondance directe.                                                                                                                                  |
| **location_id**             |                             |                                                         | Clé étrangère de la table LOCATION, calculée sans jointure.<br>On reprend le calcul des variables `address`, `zip_code`, `city` puis on hache la concaténation de ces trois variables.<br>On garde la dernière localisation connue. |
| **libcategagretab**     |  - etalab_2024<br>- etalab_historique |  libcategagretab                                 | Correspondance directe dans les tables etalab |
| **validity_start_date**     | - etalab_historique<br>- etalab_2024 | - etalab_historique :<br>dateouvert<br>date_maj<br>- etalab_2024 :<br>dateouvert<br>date_maj | Pour la première occurrence des numéros FINESS géographique et juridique :<br>- `dateouvert`.<br>Pour les suivantes : `datemaj`. |
| **validity_end_date**       | - etalab_historique<br>- etalab_2024 | - etalab_historique :<br>date_maj<br>- etalab_2024 :<br>date_maj | Pour les établissements :<br>- Pour un établissement donné et une date de mise à jour donnée, on détermine la date de mise à jour suivante.<br>- La date de fin est un jour avant la date de mise à jour ainsi obtenue. |
