# Description de la table 

On répertorie ici les médicaments historiquement présents dans la base
de données. Les médicaments déremboursés ou retirés du marché sont donc
répertoriés. On veut a minima disposer du code UCD qui désigne le
comprimé.

 | **Nom variable** | **Description**                                                  | **Type**       | **Champ requis** | **Exemple**        |
|-------------------|------------------------------------------------------------------|----------------|-------------------|--------------------|
| **drug_id**       | Identifiant unique du médicament                                | INTEGER        | Oui               |                    |
| **drug_name**     | Nom du médicament correspondant à la granularité la plus fine renseignée. | VARCHAR(50)   | Non               | METHOTREXATE BLN 2,5MG CPR |
| **CIP13_code**    | Code CIP à 13 caractères du médicament                          | VARCHAR(13)    | Non               | 3400930670682      |
| **CIP7_code**     | Code CIP à 7 caractères du médicament                           | VARCHAR(7)     | Non               | 3067068           |
| **UCD13_code**    | Code UCD à 13 caractères du médicament                          | VARCHAR(13)    | Non               | 3400890585446      |
| **UCD7_code**     | Code UCD à 7 caractères du médicament                           | VARCHAR(7)     | Non               | 9058544           |
| **ATC2_class**    | Classe ATC 2 à laquelle appartient le médicament                | VARCHAR(3)     | Oui               | L01               |
| **ATC_code**      | Code ATC5 du médicament                                         | VARCHAR(7)     | Oui               | L01BA01           |

# Description des transformations à partir du SNDS

Pour cette version, on s'appuie sur les fichiers :

-   terminologie-cip-ucd-aaaa-mm.zip, téléchargeable après création d'un
    compte sur le [serveur multi-terminologie de
    l'ANS](https://smt.esante.gouv.fr/terminologie-cip_ucd/). Dans le
    dossier zippé, il s'agit du fichier « CIP_UCD_jj_mm_aaaa.csv ». On
    fera référence à ce fichier comme « CIP_UCD » pour la suite.

-   Le fichier « Année AAAA » de
    [Medic'AM](https://www.assurance-maladie.ameli.fr/etudes-et-donnees/medicaments-classe-atc-medicam)
    (sur ameli). Dans l'excel, il s'agit de la feuille
    « AAAA_cip_total ». Attention, chaque fichier contient la liste des
    médicaments délivrés et remboursés sur l'année AAAA, si on travaille
    sur plusieurs années, on récupère tous les fichiers correspondants
    et on procède au nettoyage des doublons. On n'y trouve pas les
    médicaments délivrés à l'hôpital. Dans ce qui suit, on fera
    référence à ce fichier par « MedicAM ».

> Pour cette table, on pourrait également utiliser le référentiel
> IR_PHA_R disponible sur le portail CNAM pour la plupart des champs. En
> revanche, les correspondance CIP/UCD ne sont pas disponibles dans ce
> référentiel, et la liste des médicaments semble incomplète.

| **Nom variable** | **Tables sources utilisées** | **Variables utilisées** | **Règles de la transformation**                                           |
|-------------------|-----------------------------|--------------------------|---------------------------------------------------------------------------|
| **drug_id**       |                             |                          |                                                                           |
| **drug_name**     | CIP_UCD                     | LibelleCIP               | Correspondance directe                                                   |
| **CIP13_code**    | CIP_UCD                     | CodeCIP13                | Correspondance directe                                                   |
| **CIP7_code**     | CIP_UCD                     | CodeCIP                  | Correspondance directe                                                   |
| **UCD13_code**    | CIP_UCD                     | CodeUCD13                | Correspondance directe                                                   |
| **UCD7_code**     | CIP_UCD                     | CodeUCD                  | Correspondance directe                                                   |
| **ATC2_class**    | MedicAM<br>CIP_UCD          | cip13<br>'Code ATC2'     | Correspondance directe<br>Jointure avec CIP_UCD avec :<br>cip13 = CodeCIP13 |
| **ATC_code**      | MedicAM<br>CIP_UCD          | cip13<br>'Code ATC5'     | Correspondance directe<br>Jointure avec CIP_UCD avec :<br>cip13 = CodeCIP13 |