# Utilisation des transformations standardisées sur le SNDS

## Prérequis et installation 

- Accès portail CNAM
- Lecture attentive du Wiki 
- Étudier le [schéma de dépendance](https://gitlab.com/snds_leda_isns/common-data-model-snds/ETL_SAS/-/wikis/Sommaire) 

## Tables fondamentales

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