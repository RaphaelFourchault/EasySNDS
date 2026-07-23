---
title: PERSON_IDENTIFIERS
---
## Description de la table

Il s'agit de la table de correspondance entre le ben_idt_ano et le
couple (ben_nir_psa, ben_rng_gem).

| Nom variable | Description                                   | Type        | Champ requis | Exemple  |
|--------------|-----------------------------------------------|-------------|--------------|----------|
| ben_idt_ano  | Identifiant qui vaut : - ben_nir_ano s'il est connu - ben_nir_psa \|\| b en_rng_gem, sinon | VARCHAR(20) | Oui          | XXXXXXX  |
| ben_nir_psa  | Pseudo NIR de l'individu                     | VARCHAR(20) | Oui          | YYYYYYY  |
| ben_rng_gem  | Rang gémellaire de l'individu                | VARCHAR(1)  | Oui          | 1        |

# Transformations à partir du SNDS 

| Nom variable    | Tables sources | Variables      | Règles de la transformation                             |
|------------------|----------------|----------------|-------------------------------------------------------|
| BEN_IDT_ANO     | IR_BEN_R       | ben_idt_ano    | Correspondance directe, ben_idt_ano trouvé dans la table PERSON_DATA |
| BEN_NIR_PSA     | IR_BEN_R       | ben_nir_psa    | Correspondance directe                                 |
| BEN_RNG_GEM     | IR_BEN_R       | ben_rng_gem    | Correspondance directe                                 |


