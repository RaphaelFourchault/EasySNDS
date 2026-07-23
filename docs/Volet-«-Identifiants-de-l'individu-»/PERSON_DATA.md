---
title: PERSON_DATA
---



## Description de la table 

On stocke dans cette table toutes les données liées à un individu qui ne
changent pas au cours du temps. Cette table permet également de stocker
l'identifiant unique d'un individu identifié comme tel.

| Nom             | Description                                       | Type        | Champ requis | Exemple      |
|------------------|---------------------------------------------------|-------------|--------------|--------------|
| ben_idt_ano     | Identifiant qui vaut : - ben_nir_ano s'il est connu - ben_nir_psa \|\| ben_rng_gem, sinon | VARCHAR(20) | Oui          | XXXXXXX      |
| ben_idt_top     | Top indiquant si BEN_IDT_ANO est identique au BEN_NIR_ANO ou non. - 1 si oui - 0 sinon | BOOLEAN     | Oui          | 1            |
| month_of_birth | Mois de naissance                                | INTEGER     | Oui          | 3            |
| year_of_birth  | Année de naissance                               | INTEGER     | Oui          | 1968         |
| gender          | Sexe                                              | INTEGER     | Oui          | 2 (femme)    |

## Transformations à partir du SNDS

| Nom variable    | Tables sources | Variables     | Règles de la transformation |
|-----------------|----------------|---------------|-----------------------------|
| BEN_IDT_ANO     | IR_BEN_R       | ben_idt_ano   | Correspondance directe      |
| BEN_IDT_TOP     | IR_BEN_R       | ben_idt_top   | Correspondance directe      |
| month_of_birth  | IR_BEN_R       | ben_nai_moi   | Correspondance directe      |
| year_of_birth   | IR_BEN_R       | ben_nai_ann   | Correspondance directe      |
| gender          | IR_BEN_R       | ben_sex_cod   | Correspondance directe, ben_sex_cod <> 9 |

