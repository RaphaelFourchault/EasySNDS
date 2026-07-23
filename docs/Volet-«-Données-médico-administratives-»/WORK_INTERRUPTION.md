# Description de la table

Tables des interruptions de travail pour raison de santé ou naissance
d'un enfant. Il s'agit des arrêts maladie ouvrant droit à des indemnités
journalières, des congés paternité et maternité et des invalidités
professionnelles permanentes donnant lieu à une rente de l'assurance
maladie.

| **Nom variable**                   | **Description**                                | **Type**      | **Exemple**   |
|-------------------------------------|------------------------------------------------|---------------|---------------|
| **interruption_id**                 | Identifiant unique de la visite chez le médecin | INTEGER      | Oui           |               |
| **ben_nir_psa**                     | Pseudo NIR de l'individu                       | VARCHAR(20)   | Oui           | YYYYYYY       |
| **ben_rng_gem**                     | Rang gémellaire de l'individu                  | VARCHAR(1)    | Oui           | 1             |
| **interruption_start_date**         | Date de début de l'interruption de travail     | DATE          | Oui           | 1             |
| **interruption_end_date**           | Date de fin de l'interruption de travail       | DATE          | Oui           |               |
| **daily_allowance_amount**          | Montant journalier de l'indemnité perçue, si applicable | NUMERIC      | Non           |               |
| **total_allowance_amount**          | Montant total perçu au cours de la période     | NUMERIC      | Non           |               |
| **cause_of_work_interruption**      | Cause de l'interruption de travail (arrêt de travail, maladie professionnelle, maternité...) | VARCHAR(50)   | Non           |               |
| **type_of_allowance**               | Type d'indemnité (indemnité journalière, rente d'invalidité, capital...) | VARCHAR(50)   | Non           |               |
| **professional_incapacity_rate**    | Taux d'invalidité professionnelle, si applicable | INTEGER      | Non           |               |

# Description des transformations à partir du SNDS

| **Nom variable**                   | **Tables sources utilisées** | **Variables utilisées**  | **Règles de la transformation** |
|-------------------------------------|------------------------------|--------------------------|----------------------------------|
| **interruption_id**                 |                              |                          |                                  |
| **ben_nir_psa**                     |                              |                          |                                  |
| **ben_rng_gem**                     |                              |                          |                                  |
| **interruption_start_date**         |                              |                          |                                  |
| **interruption_end_date**           |                              |                          |                                  |
| **daily_allowance_amount**          |                              |                          |                                  |
| **total_allowance_amount**          |                              |                          |                                  |
| **cause_of_work_interruption**      |                              |                          |                                  |
| **type_of_allowance**               |                              |                          |                                  |
| **professional_incapacity_rate**    |                              |                          |                                  |
