/* ------------------------------------ Étape 1 : création de la bibliothèque ------------------------------ */

LIBNAME bib1 '/home/u64658451/ProjetSAS';

DATA bib1.clinical_trial;
    INFILE '/home/u64658451/ProjetSAS/clinical_trial.csv'
        DLM=',' DSD FIRSTOBS=2 TRUNCOVER;
    INPUT PATIENT_ID TREATMENT $ SEX $ AGE BMI SMOKING $
          SBP_BASE SBP_W12 DBP_BASE DBP_W12 HEART_RATE
          ADVERSE_EVENT $ SEVERITY $ STUDY_COMPLETED $;
RUN;

PROC CONTENTS DATA=bib1.clinical_trial VARNUM;
   TITLE "Structure de la table";
RUN;

PROC PRINT DATA=bib1.clinical_trial(OBS=10) NOOBS;
   TITLE "Les 10 premiers patients";
RUN;


/* ------------------------------------ Étape 2 : contrôle et préparation ---------------------------------- */

PROC SORT DATA=bib1.clinical_trial OUT=uniques DUPOUT=doublons NODUPKEY;
   BY PATIENT_ID;
RUN;

/* Table des doublons */
PROC PRINT DATA=doublons NOOBS;
   TITLE "Identifiants en double";
RUN;

PROC PRINT DATA=bib1.clinical_trial NOOBS;
   WHERE PATIENT_ID = 1119;
   TITLE "Les deux lignes du patient 1119";
RUN;

/* Valeurs manquantes */
PROC MEANS DATA=bib1.clinical_trial N NMISS MIN MAX;
   VAR AGE BMI SBP_BASE SBP_W12 DBP_BASE DBP_W12 HEART_RATE;
   TITLE "Valeurs manquantes";
RUN;

/* Valeurs extrêmes */
PROC UNIVARIATE DATA=bib1.clinical_trial;
   ID PATIENT_ID;
   VAR AGE BMI SBP_BASE SBP_W12 DBP_BASE DBP_W12 HEART_RATE;
   HISTOGRAM;
   TITLE "Distributions et valeurs extrêmes";
RUN;

DATA bib1.clinical_prep;
    SET bib1.clinical_trial;
    DELTA_SBP = SBP_W12 - SBP_BASE;
    DELTA_DBP = DBP_W12 - DBP_BASE;

    /* Décisions : aucune observation n'est supprimée
       - 1119 en double, données différentes : lignes gardées, à vérifier
       - 5 valeurs manquantes : gardées, ignorées dans les calculs
       - 1057, systolique de 218 mmHg : gardé, à vérifier */
RUN;

/* ------------------------------------ Étape 3 : PROC MEANS ----------------------------------------------- */

/* Globalement */
PROC MEANS DATA=bib1.clinical_prep N MEAN STD MEDIAN MIN MAX MAXDEC=2;
   VAR AGE BMI SBP_BASE SBP_W12 DBP_BASE DBP_W12 HEART_RATE;
   TITLE "Statistiques globales";
RUN;

/* Par traitement */
PROC MEANS DATA=bib1.clinical_prep N MEAN STD MEDIAN MIN MAX MAXDEC=2;
   CLASS TREATMENT;
   VAR AGE BMI SBP_BASE SBP_W12 DBP_BASE DBP_W12 HEART_RATE;
   TITLE "Statistiques par traitement";
RUN;

/* Variations */
PROC MEANS DATA=bib1.clinical_prep N MEAN STD MEDIAN MIN MAX MAXDEC=2;
   CLASS TREATMENT;
   VAR DELTA_SBP DELTA_DBP;
   TITLE "Variations par traitement (mmHg)";
RUN;

/* ------------------------------------ Étape 4 : PROC FREQ ----------------------------------------------- */

/* Fréquences */
PROC FREQ DATA=bib1.clinical_prep;
   TABLES TREATMENT SEX SMOKING ADVERSE_EVENT SEVERITY STUDY_COMPLETED;
   TITLE "Fréquences";
RUN;

/* Tableaux croisés */
PROC FREQ DATA=bib1.clinical_prep;
   TABLES TREATMENT*SEX
          TREATMENT*ADVERSE_EVENT
          TREATMENT*SEVERITY
          TREATMENT*STUDY_COMPLETED;
   TITLE "Tableaux croisés";
RUN;

/* ------------------------------------ Étape 5 : PROC UNIVARIATE ----------------------------------------- */

/* Distribution des variations */
PROC UNIVARIATE DATA=bib1.clinical_prep NORMAL;
   CLASS TREATMENT;
   ID PATIENT_ID;
   VAR DELTA_SBP DELTA_DBP;
   HISTOGRAM DELTA_SBP DELTA_DBP / NORMAL;
   TITLE "Distribution des variations par groupe";
RUN;

/* Boîtes à moustaches */
PROC SGPLOT DATA=bib1.clinical_prep;
   VBOX DELTA_SBP / CATEGORY=TREATMENT;
   TITLE "Variation systolique par groupe (mmHg)";
RUN;

PROC SGPLOT DATA=bib1.clinical_prep;
   VBOX DELTA_DBP / CATEGORY=TREATMENT;
   TITLE "Variation diastolique par groupe (mmHg)";
RUN;

/* ---------------------------------- Étape 6&7 : tableaux et rapports ------------------------------------- */
ODS PDF   FILE='/home/u64658451/ProjetSAS/rapport.pdf';
ODS EXCEL FILE='/home/u64658451/ProjetSAS/rapport.xlsx'
          OPTIONS(EMBEDDED_TITLES='YES');
ODS HTML5 (ID=rapport) FILE='/home/u64658451/ProjetSAS/rapport.html';

PROC TABULATE DATA=bib1.clinical_prep;
   CLASS TREATMENT SEX SMOKING;
   VAR AGE BMI;
   TABLE (AGE BMI)*(N MEAN STD) (SEX SMOKING)*(N COLPCTN), TREATMENT;
   TITLE "Caractéristiques démographiques : âge (ans), IMC (kg/m²)";
RUN;

PROC TABULATE DATA=bib1.clinical_prep;
   CLASS TREATMENT;
   VAR SBP_BASE SBP_W12 DELTA_SBP DBP_BASE DBP_W12 DELTA_DBP;
   TABLE SBP_BASE SBP_W12 DELTA_SBP DBP_BASE DBP_W12 DELTA_DBP,
         TREATMENT*(N MEAN STD);
   TITLE "Efficacité (mmHg)";
RUN;

PROC TABULATE DATA=bib1.clinical_prep;
   CLASS TREATMENT ADVERSE_EVENT SEVERITY;
   TABLE ADVERSE_EVENT SEVERITY, TREATMENT*(N COLPCTN);
   TITLE "Tolérance";
RUN;

PROC ODSTEXT;
   P "1) Groupes globalement comparables : âge moyen 54,2 ans (A) et 53,6 ans (B), systolique 155,8 et 153,7 mmHg. La diastolique est plus basse dans A (92,2 contre 95,3 mmHg).";
   P "2) Variation moyenne : systolique -14,53 mmHg (A) et -5,25 mmHg (B) ; diastolique -7,75 mmHg (A) et -2,78 mmHg (B).";
   P "3) Le taux d'événements indésirables est plus élevé dans A : 14/60 (23,3 %) contre 11/60 (18,3 %).";
   P "4) Le patient 1057 a une valeur extrême (218 mmHg) qui rend la distribution de A asymétrique.";
   P "5) Limites : un identifiant en double, 5 valeurs manquantes, une valeur extrême non vérifiée, petit effectif, analyse descriptive.";
   P "Conclusion : la tension baisse plus en moyenne dans A que sous placebo, mais cette analyse ne prouve ni l'efficacité ni la sécurité du traitement.";
   TITLE "Synthèse et conclusion";
RUN;

ODS PDF CLOSE;
ODS EXCEL CLOSE;
ODS HTML5 (ID=rapport) CLOSE;
TITLE;
