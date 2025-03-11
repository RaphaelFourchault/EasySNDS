# Utilisation des transformations standardisées sur le SNDS

## Objectif du projet

Ce dépôt contient les scripts SAS nécessaires à la transformation des données issues du SNDS pour les structurer selon un **schéma relationnel standardisé**. L’objectif est de faciliter leur exploitation pour des analyses de santé publique et des études épidémiologiques.

## ⚠️ Avertissement  

Ce travail est en cours de réalisation. Les scripts, le schéma relationnel et la documentation sont susceptibles de changer régulièrement.  
Des erreurs ou des angles morts peuvent être présents. N’hésitez pas à les signaler via une **issue**.  
Actuellement, les scripts fonctionnent uniquement sur une extraction du SNDS générée par **snds-sample**. Le passage à l’échelle nécessitera des développements supplémentaires.  

Le script `main.sas` n'est pour le moment pas développé, les tables doivent donc être générées une à une selon la procédure décrite ci-dessous. 

## 💬 Retours et suggestions  

Nous sommes preneurs de vos retours sur :  
- **Le schéma relationnel** : cohérence, organisation des tables  
- **Les besoins en nouvelles tables ou variables**  
- **L’utilisation du schéma dans une étude spécifique** 

## 📌 Prérequis et installation  

- Accès portail CNAM  
- Lecture attentive du [Wiki](https://gitlab.com/snds_leda_isns/common-data-model-snds/ETL_SAS/-/wikis/Sommaire)  
- Étudier le [schéma de dépendance](https://gitlab.com/snds_leda_isns/common-data-model-snds/ETL_SAS/-/wikis/Sommaire)  

## Tables fondamentales : tables utilisant des sources de données externes

Dans ce schéma relationnel, trois tables ne sont pas créées à partir des données du SNDS, mais à partir de sources de données externes :
- LOCATION : contient les communes INSEE et les adresses des établissements de santé  
- CARE_SITE : contient la liste des établissements géographiques avec leur localisation (clé qui pointe vers une ligne de la table LOCATION) 
- DRUG : contient la liste des médicaments à plusieurs niveaux de granularité (UCD et CIP)

Le calcul de ces tables se fait donc **hors du portail de la CNAM**, à l'aide des notebooks et des fichiers mis à disposition. Il n'est pas nécessaire de faire tourner ces codes à chaque utilisation, le résultat se trouvant dans un fichier *COMMON_DATA/TABLE/table.txt* pouvant être importé directement sur le portail de la CNAM. Si on a besoin d'une mise à jour, il faut télécharger les nouveaux fichiers : 
- des communes ([lien](https://www.insee.fr/fr/information/2560452) vers la page de téléchargement des millésimes annuels)
- des établissement ([lien](https://www.data.gouv.fr/fr/datasets/finess-extraction-du-fichier-des-etablissements/) vers la page de téléchargement de la liste des établissements géolocalisés de data.gouv avec)
- des médicaments (lien ver [MEDIC'AM](https://www.assurance-maladie.ameli.fr/etudes-et-donnees/medicaments-type-prescripteur-medicam), vers le référentiel [CIP-UCD](https://smt.esante.gouv.fr/terminologie-cip_ucd/) de l'ANS ainsi que les médicaments rétrocédé de la base [BDM-IT](http://www.codage.ext.cnamts.fr/codif/bdm_it/index_tele_ucd.php?p_site=AMELI))

**ATTENTION** : Il ne faut ajouter que les nouveaux fichiers et ne remplacer que ceux qui ont été mis à jour. En pratique :

- Pour les communes : tous les fichiers doivent être changés chaque nouvelle année
- Pour les établissements : avant mise à jour pour l'année n, on dispose d'un fichier partiel de l'année n-1 dans *input_files/etablissements* qu'il faudra remplacer et des fichiers d'historique de 2004 à n-2 dans le dossier *input_files/etablissements/etablissements_historique*. Il faut remplacer le fichier partiel de l'année n-1 par celui de l'année n, et télécharger le fichier n-1 consolidé et l'ajouter dans l'historique (*input_files/etablissements/etablissements_historique*). **Il ne faut surtout pas modifier les autres fichiers d'historique car des corrections d'erreurs ont été apportées.**
- Pour les médicament : Il faut télécharger le dernier fichier de MEDIC'AM et l'ajouter au dossier *input files/medicaments/medicam-ville*, et il faut remplacer le fichier du dossier *input files/medicaments/BdM_IT_retrocession* par le nouveau téléchargement de BDM IT, faire de même pour le fichier cip_ucd de l'ANS, il faut remplacer le fichier CIP_UCD_aaaamm par le dernier fichier téléchargé dans *input files/medicaments*   

## Utilisation des scripts : tables utilisant les données SNDS

Les scripts sont organisés en plusieurs dossiers correspondant à différentes catégories de données. Chaque dossier contient un script `table.sas` permettant de générer la table correspondante.

**Vous pouvez exécuter un script indépendamment**, à condition que toutes ses dépendances aient été créées au préalable. **Le respect du schéma de dépendance est essentiel.**

## Retours et suggestions

Nous encourageons fortement les utilisateurs à :
- **Donner leur avis** sur le schéma relationnel actuel.
- **Suggérer des modifications** : ajout d’une nouvelle table ou d’une variable, correction d’une incohérence, etc.
- **Partager leurs besoins spécifiques** : utilisation du schéma pour une étude particulière, contraintes rencontrées, questions méthodologiques, etc.

Merci de nous faire part de vos retours via les issues du dépôt !

---

## Arborescence du dépôt

```
ETL_SAS/
│-- COMMON_DATA/
│   ├── CARE_SITE/
│   │   ├── care_site.ipynb
│   │   ├── care_site.txt
│   │   ├── care_site_test.txt
│   │   ├── finess_test.csv
│   ├── DRUG/
│   │   ├── drug.ipynb
│   │   ├── drug.txt
│   ├── LOCATION/
│   │   ├── location.ipynb
│   │   ├── location.txt
│   │   ├── location_to_test.txt
│-- Input_files/
│-- MEDICO-ADMIN/
│   ├── drug_consumption.sas
│   ├── physician_visit.sas
│-- PERSON/
│   ├── person_data.sas
│   ├── person_identifiers.sas
│-- SOCIO-ADMIN/
│   ├── death.sas
│   ├── location_era.sas
│-- schema_graph/
│-- .gitignore
│-- main.sas
│-- readme.md
```

## Documentation

La documentation détaillée de chaque table est disponible sur le [Wiki du projet](https://gitlab.com/snds_leda_isns/common-data-model-snds/ETL_SAS/-/wikis/Sommaire).

Par exemple, pour `DRUG_CONSUMPTION`, vous trouverez les informations nécessaires à l’adresse suivante :
[Documentation DRUG_CONSUMPTION](https://gitlab.com/snds_leda_isns/common-data-model-snds/ETL_SAS/-/wikis/Volet-%C2%AB-Donn%C3%A9es-m%C3%A9dico-administratives-%C2%BB/DRUG_CONSUMPTION).
