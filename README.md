# Projet SAS Base - CT2026

Analyse descriptive d'un essai clinique **fictif** sur l'hypertension : traitement A contre placebo B, 60 patients prévus par groupe, mesures à l'inclusion et à la semaine 12.

## Fichiers

| Fichier | Contenu |
|---|---|
| `evaluation_ct2026.sas` | Programme SAS, étapes 1 à 7 |
| `clinical_trial.csv` | Données : 120 lignes, 14 variables |
| `rapport.pdf`, `rapport.xlsx`, `rapport.html` | Rapports produits avec ODS |

## Exécution

1. Dans SAS OnDemand, créer un dossier `ProjetSAS` dans Fichiers (Accueil).
2. Y charger `clinical_trial.csv` et `evaluation_ct2026.sas`.
3. Adapter l'identifiant dans les chemins `/home/.../ProjetSAS`, puis exécuter avec F3.

## Résultats

| | Traitement A | Placebo B |
|---|---|---|
| Variation moyenne systolique | -14,53 mmHg | -5,25 mmHg |
| Variation moyenne diastolique | -7,75 mmHg | -2,78 mmHg |
| Événements indésirables | 14/60 (23,3 %) | 11/60 (18,3 %) |

La tension baisse plus en moyenne dans le groupe A, mais cette analyse descriptive ne prouve ni l'efficacité ni la sécurité du traitement.

## Anomalies (aucune observation supprimée)

- Identifiant 1119 présent deux fois, avec des données différentes.
- 5 valeurs manquantes : IMC (2), systolique à la semaine 12 (2), fréquence cardiaque (1).
- Patient 1057 : systolique de 156,2 à 218,0 mmHg, à vérifier.
