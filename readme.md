# Utilisation des transformations standardisées sur le SNDS

## Prérequis et installation 

- Accès portail CNAM
- Lecture attentive du Wiki 
- Étudier le schéma de dépendance 

## Tables fondamentales

Dans ce schéma relationnel, trois tables ne sont pas créées à partir des données du SNDS, mais à partir de sources de données externes :
- LOCATION : contient les communes INSEE et les adresses des établissements de santé  
- CARE_SITE : contient la liste des établissements géographiques avec leur localisation (clé qui pointe vcers une ligne de la table LOCATION) 
- DRUG : contient la liste des médicaments à plusieurs niveaux de granularité (UCD et CIP)

Le calcul de ces tables se fait donc **hors du portail de la CNAM**, à l'aide des notebooks et des fichiers mis à disposition. Il n'est pas nécessaire de faire tourner ces codes à chaque utilisation, le résultat se trouvant dans un fichier *COMMON_DATA/TABLE/table.txt* pouvant être importé directement sur le portail de la CNAM. Si on a besoin d'une mise à jour, il faut télécharger les nouveaux fichiers : 
- des communes (lien)
- des établissement (lien)
- des médicaments (lien)

**ATTENTION** : Il ne faut ajouter que les nouveaux fichiers et ne remplacer que ceux qui ont été mis à jour. En pratique :

- Pour les communes : tous les fichiers doivent être changé chaque nouvelle année
- Pour les établissements : il faut remplacer le fichier de l'année n-1 par celui de l'année n, et ajouter le fichier n-1 téléchargé dans l'historique. **Il ne faut surtout pas modifier les autres fichiers d'historique car des corrections d'erreurs ont été apportées.**
- Pour les médicament *TO COMPLETE* 