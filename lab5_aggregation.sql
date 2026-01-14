-- lab5_aggregation.sql
-- Connexion à la base
USE bibliotheque;

-- 1. Fonctions d'agrégation simples
-- Nombre total d'abonnés
SELECT COUNT(*) AS total_abonnes FROM abonne;

-- Nombre moyen d'emprunts par abonné
SELECT AVG(nb) AS moyenne_emprunts
FROM (
    SELECT COUNT(*) AS nb
    FROM emprunt
    GROUP BY abonne_id
) AS sous;

-- Prix moyen des ouvrages (si colonne prix_unitaire existe)
SELECT AVG(prix_unitaire) AS prix_moyen FROM ouvrage;

-- 2. GROUP BY
-- Nombre d'emprunts par abonné
SELECT abonne_id, COUNT(*) AS nbre
FROM emprunt
GROUP BY abonne_id;

-- Nombre d'ouvrages par auteur
SELECT auteur_id, COUNT(*) AS total_ouvrages
FROM ouvrage
GROUP BY auteur_id;

-- 3. HAVING
-- Abonnés avec au moins 3 emprunts
SELECT abonne_id, COUNT(*) AS nbre
FROM emprunt
GROUP BY abonne_id
HAVING COUNT(*) >= 3;

-- Auteurs avec plus de 5 ouvrages
SELECT auteur_id, COUNT(*) AS total_ouvrages
FROM ouvrage
GROUP BY auteur_id
HAVING total_ouvrages > 5;

-- 4. Jointures et agrégats combinés
-- Nombre d'emprunts par abonné avec nom
SELECT a.nom, COUNT(e.id) AS emprunts
FROM abonne a
LEFT JOIN emprunt e ON e.abonne_id = a.id
GROUP BY a.id, a.nom;

-- Nombre total d'emprunts par auteur
SELECT au.nom, COUNT(e.id) AS total_emprunts
FROM auteur au
JOIN ouvrage o ON o.auteur_id = au.id
LEFT JOIN emprunt e ON e.ouvrage_id = o.id
GROUP BY au.id, au.nom;

-- 5. Analyses plus complexes
-- Pourcentage d'ouvrages empruntés
SELECT 
  ROUND(
    COUNT(CASE WHEN e.id IS NOT NULL THEN 1 END) * 100 / COUNT(DISTINCT o.id), 2
  ) AS pct_empruntes
FROM ouvrage o
LEFT JOIN emprunt e ON e.ouvrage_id = o.id;

-- 3 abonnés les plus actifs
SELECT a.nom, COUNT(*) AS nbre_emprunts
FROM abonne a
JOIN emprunt e ON e.abonne_id = a.id
GROUP BY a.id, a.nom
ORDER BY nbre_emprunts DESC
LIMIT 3;

-- 6. CTE : moyenne d'emprunts par ouvrage pour chaque auteur
WITH stats AS (
  SELECT o.auteur_id, COUNT(e.id) AS emprunts, COUNT(DISTINCT o.id) AS ouvrages
  FROM ouvrage o
  LEFT JOIN emprunt e ON e.ouvrage_id = o.id
  GROUP BY o.auteur_id
)
SELECT s.auteur_id, s.emprunts / s.ouvrages AS moyenne
FROM stats s
WHERE s.emprunts / s.ouvrages > 2;
