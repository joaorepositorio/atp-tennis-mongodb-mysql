USE atp;
SET NAMES utf8mb4;

-- Trabalho ATP - MySQL

-- ============================================================
-- 4.1. Importação de dados
-- ============================================================
-- Importar o CSV exportado do MongoDB
-- CREATE TABLE rawdata (
--   PlayerName VARCHAR(500), Born VARCHAR(500), Height INT, Hand VARCHAR(500),
--   LinkPlayer VARCHAR(500), Tournament VARCHAR(500), Location VARCHAR(500),
--   Date VARCHAR(500), Ground VARCHAR(500), Prize VARCHAR(500),
--   GameRound VARCHAR(500), GameRank INT, Oponent VARCHAR(500),
--   WL VARCHAR(500), Score VARCHAR(500)
-- );
--
-- LOAD DATA INFILE '/var/lib/mysql-files/trabalho/atpplayers.csv'
-- INTO TABLE rawdata
-- FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
-- LINES TERMINATED BY '\n'
-- IGNORE 1 LINES
-- (PlayerName, Born, @Height, Hand, LinkPlayer, Tournament, Location, Date,
--  Ground, Prize, GameRound, @GameRank, Oponent, WL, Score)
-- SET Height   = NULLIF(@Height, ''),
--     GameRank = NULLIF(@GameRank, '');

SELECT COUNT(*) AS linhas FROM rawdata;

-- ============================================================
-- 4.2. Duplicados
-- ============================================================
-- Ver os duplicados e criar a tabela sem duplicados
SELECT PlayerName, Born, Height, Hand, LinkPlayer, Tournament, Location, Date, Ground, Prize, GameRound, GameRank, Oponent, WL, Score
FROM rawdata
GROUP BY PlayerName, Born, Height, Hand, LinkPlayer, Tournament, Location, Date, Ground, Prize, GameRound, GameRank, Oponent, WL, Score
HAVING COUNT(*) > 1;

CREATE TABLE rawdata_sem_duplicados
SELECT DISTINCT *
FROM rawdata;

SELECT COUNT(*) AS linhas FROM rawdata_sem_duplicados;

-- ============================================================
-- 4.3. Nomes dos torneios
-- ============================================================
-- Limpar os nomes dos torneios
UPDATE rawdata_sem_duplicados
SET Tournament = TRIM(REPLACE(REPLACE(Tournament, '&amp;', '&'), '  ', ' '))
WHERE Tournament LIKE '%&amp;%' OR Tournament LIKE '%  %';

-- Nomes antigos dos Grand Slams passam ao nome atual
UPDATE rawdata_sem_duplicados
SET Tournament = 'Australian Open'
WHERE Tournament IN ('Australian Championships', 'Australian Open-1', 'Australian Open-2');

UPDATE rawdata_sem_duplicados
SET Tournament = 'Roland Garros'
WHERE Tournament = 'French Championships';

UPDATE rawdata_sem_duplicados
SET Tournament = 'US Open'
WHERE Tournament = 'US Championships';

-- Mexico F10 de 2009: dois torneios diferentes com o mesmo nome e a mesma data
UPDATE rawdata_sem_duplicados
SET Tournament = 'Mexico F10 ($15,000)'
WHERE Tournament = 'Mexico F10'
  AND Date = '2009.09.28'
  AND Prize = '$15,000';

-- ============================================================
-- 4.4. Separar a cidade e o país
-- ============================================================
-- Separar a Location em cidade e país
ALTER TABLE rawdata_sem_duplicados ADD cidade_torneio VARCHAR(100), ADD pais_torneio VARCHAR(100);

UPDATE rawdata_sem_duplicados
SET cidade_torneio = TRIM(SUBSTRING_INDEX(Location, ',', 1)),
    pais_torneio   = TRIM(SUBSTRING_INDEX(Location, ',', -1));

UPDATE rawdata_sem_duplicados
SET cidade_torneio = NULL
WHERE Location NOT LIKE '%,%';

-- ============================================================
-- 4.5. Tabela Country
-- ============================================================
-- Criar a tabela Country com a lista de países do datahub (ISO 3166)
CREATE TABLE Country (
  Country_id  VARCHAR(2)   NOT NULL PRIMARY KEY,
  CountryName VARCHAR(100) NOT NULL UNIQUE
);

INSERT INTO Country (Country_id, CountryName)
SELECT Code, Name
FROM data;

SELECT COUNT(*) AS paises FROM Country;

-- ============================================================
-- 4.6. Uniformizar os países
-- ============================================================
-- Uniformizar os países com os nomes da tabela Country
SELECT COUNT(DISTINCT pais_torneio) AS paises_antes FROM rawdata_sem_duplicados;

UPDATE rawdata_sem_duplicados
SET pais_torneio = CASE
  WHEN pais_torneio IN ('U.S.A.', 'U.S.A', 'USA', 'United S', 'Delray Beach', 'Texas', 'OK') THEN 'United States'
  WHEN pais_torneio IN ('Great Britain', 'GBR', 'UK', 'Britain', 'England', 'Scotland', 'Wales', 'London', 'Devon') THEN 'United Kingdom'
  WHEN pais_torneio IN ('Turkey', 'Antalya') THEN 'Türkiye'
  WHEN pais_torneio IN ('Czech Republic', 'Czech Rep.', 'Czech Repub', 'CZE') THEN 'Czechia'
  WHEN pais_torneio IN ('Russia', 'Moscow', 'Korolev') THEN 'Russian Federation'
  WHEN pais_torneio IN ('South Korea', 'Korea') THEN 'Korea, Republic of'
  WHEN pais_torneio IN ('Iran', 'Tehran') THEN 'Iran, Islamic Republic of'
  WHEN pais_torneio IN ('Venezuela', 'Venezeuela', 'Lara') THEN 'Venezuela, Bolivarian Republic of'
  WHEN pais_torneio IN ('Bolivia', 'Santa Cruz de la Sie') THEN 'Bolivia, Plurinational State of'
  WHEN pais_torneio IN ('Vietnam') THEN 'Viet Nam'
  WHEN pais_torneio IN ('Moldova', 'Moldovia') THEN 'Moldova, Republic of'
  WHEN pais_torneio IN ('Macedonia', 'Macedona') THEN 'North Macedonia'
  WHEN pais_torneio IN ('Syria') THEN 'Syrian Arab Republic'
  WHEN pais_torneio IN ('Laos') THEN 'Lao People''s Democratic Republic'
  WHEN pais_torneio IN ('Brunei') THEN 'Brunei Darussalam'
  WHEN pais_torneio IN ('Ivory Coast', 'CIV', 'Abidjan') THEN 'Côte d''Ivoire'
  WHEN pais_torneio IN ('Reunion Island') THEN 'Réunion'
  WHEN pais_torneio IN ('Curacao', 'Willemstad') THEN 'Curaçao'
  WHEN pais_torneio IN ('U.A.E.') THEN 'United Arab Emirates'
  WHEN pais_torneio IN ('Fiji Island') THEN 'Fiji'
  WHEN pais_torneio IN ('TRI') THEN 'Trinidad and Tobago'
  WHEN pais_torneio IN ('Chinese Taipei', 'Chinese Taip', 'Chinese Ta', 'Taiwan', 'Taipei', 'TPE', 'Kaohsiung') THEN 'Taiwan, Province of China'
  WHEN pais_torneio IN ('Bosnia &amp; Herzegovina', 'Bosnia') THEN 'Bosnia and Herzegovina'
  WHEN pais_torneio IN ('Slovak Republic', 'Slovak', 'Slovak R', 'Slovkia', 'Bratislava', 'Presov') THEN 'Slovakia'
  WHEN pais_torneio IN ('The Netherlands', 'The Nethe', 'NED', 'The Hague', 'Elndhoven', '''s-Hertogenbosch') THEN 'Netherlands'
  WHEN pais_torneio IN ('Domincan Republic', 'D.R.', 'Santo Domingo') THEN 'Dominican Republic'
  WHEN pais_torneio IN ('Canda', 'Ontaria', 'Alberta', 'Calgary') THEN 'Canada'
  WHEN pais_torneio IN ('Eygpt', 'Egpyt', 'Sharm El Sheikh') THEN 'Egypt'
  WHEN pais_torneio IN ('Crotia') THEN 'Croatia'
  WHEN pais_torneio IN ('Hunary', 'Hu') THEN 'Hungary'
  WHEN pais_torneio IN ('Meixco', 'Mexica', 'Mexico City', 'Toluca') THEN 'Mexico'
  WHEN pais_torneio IN ('Botwana') THEN 'Botswana'
  WHEN pais_torneio IN ('Columbia', 'Col', 'Villavicencio') THEN 'Colombia'
  WHEN pais_torneio IN ('South  Africa', 'Pretoria', 'Johannesburg', 'Polokwane', 'Nelspruit') THEN 'South Africa'
  WHEN pais_torneio IN ('New Zealan', 'NZ', 'NZL', 'Wellington') THEN 'New Zealand'
  WHEN pais_torneio IN ('Phillipines', 'PHI', 'Manila', 'Manilla') THEN 'Philippines'
  WHEN pais_torneio IN ('Solvenia', 'Portoroz') THEN 'Slovenia'
  WHEN pais_torneio IN ('Urugay', 'Uraguay', 'URU', 'Montevideo') THEN 'Uruguay'
  WHEN pais_torneio IN ('Wrocklaw') THEN 'Poland'
  WHEN pais_torneio IN ('ARG', 'Arg.', 'Argent', 'Buenos Aires') THEN 'Argentina'
  WHEN pais_torneio IN ('Aut.', 'Portschach') THEN 'Austria'
  WHEN pais_torneio IN ('BRA', 'Braz', 'Brazi', 'Bahia', 'Brasilia', 'Guarulhos', 'Rio de Janeiro', 'Florianapolis') THEN 'Brazil'
  WHEN pais_torneio IN ('DEN.') THEN 'Denmark'
  WHEN pais_torneio IN ('GUA', 'Guatemala City') THEN 'Guatemala'
  WHEN pais_torneio IN ('HKG') THEN 'Hong Kong'
  WHEN pais_torneio IN ('INA', 'Jakarta', 'Surabaya') THEN 'Indonesia'
  WHEN pais_torneio IN ('ISR', 'Isra', 'Hasharon', 'Ramat Hasharon') THEN 'Israel'
  WHEN pais_torneio IN ('Ita', 'Reggio Calabria', 'Sardinia') THEN 'Italy'
  WHEN pais_torneio IN ('MAS', 'Kuala Lampur') THEN 'Malaysia'
  WHEN pais_torneio IN ('Switz.', 'Neuchatel') THEN 'Switzerland'
  WHEN pais_torneio IN ('THA', 'Bangkok') THEN 'Thailand'
  WHEN pais_torneio IN ('Uzb.', 'Tashkent') THEN 'Uzbekistan'
  WHEN pais_torneio IN ('New Caledoni') THEN 'New Caledonia'
  WHEN pais_torneio IN ('Doha') THEN 'Qatar'
  WHEN pais_torneio IN ('Guayaquil') THEN 'Ecuador'
  WHEN pais_torneio IN ('Barcelona', 'Bakio', 'Valldoreix', 'Melilla', 'Palma de Mallorca') THEN 'Spain'
  WHEN pais_torneio IN ('Faro', 'Estoril') THEN 'Portugal'
  WHEN pais_torneio IN ('Monastir', 'Tunis') THEN 'Tunisia'
  WHEN pais_torneio IN ('Belgrade') THEN 'Serbia'
  WHEN pais_torneio IN ('Uriage', 'Forbach', 'Bourg-en-Bresse', 'Pau', 'Toulouse') THEN 'France'
  WHEN pais_torneio IN ('Wetzlar', 'Braunschweig') THEN 'Germany'
  WHEN pais_torneio IN ('Esch-sur-Alzette', 'Esch/Alzette', 'Mondorf-Les-Bains') THEN 'Luxembourg'
  WHEN pais_torneio IN ('Angleur - Liege', 'Liege') THEN 'Belgium'
  WHEN pais_torneio IN ('Tasmania', 'West Perth') THEN 'Australia'
  WHEN pais_torneio IN ('San Salvador') THEN 'El Salvador'
  WHEN pais_torneio IN ('Bucharest', 'Constanta') THEN 'Romania'
  WHEN pais_torneio IN ('Casablanca') THEN 'Morocco'
  WHEN pais_torneio IN ('Dublin') THEN 'Ireland'
  WHEN pais_torneio IN ('Harare') THEN 'Zimbabwe'
  WHEN pais_torneio IN ('Havana', 'Ciudad de Habana') THEN 'Cuba'
  WHEN pais_torneio IN ('Kolkata') THEN 'India'
  WHEN pais_torneio IN ('Minsk') THEN 'Belarus'
  WHEN pais_torneio IN ('Nanjing', 'Wuhan') THEN 'China'
  WHEN pais_torneio IN ('Lahore') THEN 'Pakistan'
  WHEN pais_torneio IN ('Novaya Kakhovka') THEN 'Ukraine'
  WHEN pais_torneio IN ('Yug.') THEN 'Yugoslavia'
  WHEN pais_torneio IN ('Serbia &amp; Montenegro', 'SErgia &amp; M', 'SCG') THEN 'Serbia and Montenegro'
  WHEN pais_torneio IN ('Dutch Anti', 'Dutch Antil') THEN 'Netherlands Antilles'
  WHEN pais_torneio IN ('TBA', 'TBC', 'TBD') THEN NULL
  ELSE pais_torneio
END;

UPDATE rawdata_sem_duplicados
SET pais_torneio = CASE
  WHEN pais_torneio IN ('Victoria', 'Devonport') THEN 'Australia'
  WHEN pais_torneio IN ('Santiago') THEN 'Chile'
  WHEN pais_torneio IN ('Korea (South)') THEN 'Korea, Republic of'
  WHEN pais_torneio IN ('Salvador') THEN 'El Salvador'
  ELSE pais_torneio
END;

UPDATE rawdata_sem_duplicados
SET pais_torneio = CASE
  WHEN pais_torneio IN ('Salinas') THEN 'Ecuador'
  WHEN pais_torneio IN ('South', 'SA') THEN 'South Africa'
  WHEN pais_torneio IN ('Pacific Oceania') THEN 'Guam'
  WHEN pais_torneio IN ('Lesser Antilles') THEN 'Martinique'
  ELSE pais_torneio
END;

-- AR é o estado do Arkansas (Fayetteville)
UPDATE rawdata_sem_duplicados
SET pais_torneio = 'United States'
WHERE pais_torneio = 'AR';

-- South Africa escrito com dois espaços
-- Locais com o pais antes da cidade: o pais ja foi corrigido pelos CASE, falta a cidade
UPDATE rawdata_sem_duplicados
SET cidade_torneio = TRIM(SUBSTRING_INDEX(Location, ',', -1))
WHERE Location IN ('El Salvador, Salvador', 'El Salvador, San Salvador',
                   'Chile, Santiago', 'Taiwan, Taipei');

-- ============================================================
-- 4.7. Países que já não existem
-- ============================================================
-- Países que já não existem passam ao país atual
UPDATE rawdata_sem_duplicados
SET pais_torneio = 'Slovenia'
WHERE pais_torneio = 'Yugoslavia' AND cidade_torneio = 'Ljubljana';

UPDATE rawdata_sem_duplicados
SET pais_torneio = 'Croatia'
WHERE pais_torneio = 'Yugoslavia' AND cidade_torneio IN ('Umag', 'Zagreb');

UPDATE rawdata_sem_duplicados
SET pais_torneio = 'Montenegro'
WHERE pais_torneio = 'Yugoslavia' AND cidade_torneio = 'Budva';

UPDATE rawdata_sem_duplicados
SET pais_torneio = 'Poland'
WHERE pais_torneio = 'Yugoslavia' AND cidade_torneio = 'Belchatow';

UPDATE rawdata_sem_duplicados
SET pais_torneio = 'Curaçao'
WHERE pais_torneio = 'Netherlands Antilles';

UPDATE rawdata_sem_duplicados
SET pais_torneio = 'Russian Federation'
WHERE pais_torneio = 'Soviet Union';

UPDATE rawdata_sem_duplicados
SET pais_torneio = 'Czechia'
WHERE pais_torneio = 'Czechoslovakia';

UPDATE rawdata_sem_duplicados
SET pais_torneio = 'Serbia'
WHERE pais_torneio IN ('Yugoslavia', 'Serbia and Montenegro');

-- ============================================================
-- 4.8. Torneios Futures
-- ============================================================
-- Nos torneios Futures o país passa a ser o do nome do torneio
UPDATE rawdata_sem_duplicados
SET pais_torneio = CASE
    WHEN Tournament LIKE 'Botswana F%'       THEN 'Botswana'
    WHEN Tournament LIKE 'Canada F%'         THEN 'Canada'
    WHEN Tournament LIKE 'Colombia F%'       THEN 'Colombia'
    WHEN Tournament LIKE 'Czech Republic F%' THEN 'Czechia'
    WHEN Tournament LIKE 'Egypt F%'          THEN 'Egypt'
    WHEN Tournament LIKE 'France F%'         THEN 'France'
    WHEN Tournament LIKE 'Germany F%'        THEN 'Germany'
    WHEN Tournament LIKE 'Great Britain F%'  THEN 'United Kingdom'
    WHEN Tournament LIKE 'Hungary F%'        THEN 'Hungary'
    WHEN Tournament LIKE 'India F%'          THEN 'India'
    WHEN Tournament LIKE 'Italy F%'          THEN 'Italy'
    WHEN Tournament LIKE 'New Zealand F%'    THEN 'New Zealand'
    WHEN Tournament LIKE 'Poland F%'         THEN 'Poland'
    WHEN Tournament LIKE 'Portugal F%'       THEN 'Portugal'
    WHEN Tournament LIKE 'Spain F%'          THEN 'Spain'
    WHEN Tournament LIKE 'Sweden F%'         THEN 'Sweden'
    WHEN Tournament LIKE 'Switzerland F%'    THEN 'Switzerland'
    WHEN Tournament LIKE 'U.S.A. F%'         THEN 'United States'
    WHEN Tournament LIKE 'Zimbabwe F%'       THEN 'Zimbabwe'
    ELSE pais_torneio
END
WHERE Tournament REGEXP ' F[0-9]'
  AND pais_torneio IS NOT NULL;

-- ============================================================
-- 4.9. Cidade num país errado
-- ============================================================
-- Corrigir cidades que estavam num país errado
UPDATE rawdata_sem_duplicados
SET pais_torneio = CASE
    WHEN cidade_torneio = 'Auckland' AND pais_torneio = 'Australia' THEN 'New Zealand'
    WHEN cidade_torneio = 'Ostend' AND pais_torneio = 'Germany' THEN 'Belgium'
    WHEN cidade_torneio = 'Scheveningen' AND pais_torneio = 'Belgium' THEN 'Netherlands'
    WHEN cidade_torneio = 'Medellin' AND pais_torneio = 'Spain' THEN 'Colombia'
    WHEN cidade_torneio = 'Hong Kong' AND pais_torneio = 'China' THEN 'Hong Kong'
    WHEN cidade_torneio = 'Melbourne' AND pais_torneio = 'Italy' THEN 'Australia'
    WHEN cidade_torneio = 'Nonthaburi' AND pais_torneio = 'Pakistan' THEN 'Thailand'
    WHEN cidade_torneio = 'Jakarta' AND pais_torneio = 'Uzbekistan' THEN 'Indonesia'
    WHEN cidade_torneio = 'Jurmala' AND pais_torneio = 'Croatia' THEN 'Latvia'
    WHEN cidade_torneio = 'Curacao' THEN 'Curaçao'
    WHEN cidade_torneio = 'Guadeloupe' AND pais_torneio = 'France' THEN 'Guadeloupe'
    WHEN cidade_torneio = 'Mauritius Island' THEN 'Mauritius'
    WHEN cidade_torneio = 'Jersey' THEN 'Jersey'
    ELSE pais_torneio
END
WHERE cidade_torneio IN ('Auckland', 'Ostend', 'Scheveningen', 'Medellin', 'Hong Kong',
                         'Melbourne', 'Nonthaburi', 'Jakarta', 'Jurmala', 'Curacao',
                         'Guadeloupe', 'Mauritius Island', 'Jersey');

-- Torneio Netherlands Antillies (a Location só tem 'Netherlands')
UPDATE rawdata_sem_duplicados
SET pais_torneio = 'Curaçao'
WHERE Tournament = 'Netherlands Antillies';

-- Clay é um piso, não uma cidade
UPDATE rawdata_sem_duplicados
SET cidade_torneio = NULL
WHERE cidade_torneio = 'Clay';

-- ============================================================
-- 4.10. Eliminatórias da Taça Davis
-- ============================================================
-- Corrigir o país de eliminatórias da Taça Davis
UPDATE rawdata_sem_duplicados
SET pais_torneio = 'Bolivia, Plurinational State of'
WHERE Tournament = 'BOL vs. DOM AGII 1st RD';

UPDATE rawdata_sem_duplicados
SET pais_torneio = 'Saint Lucia', cidade_torneio = 'Gros Islet'
WHERE Tournament = 'BAH V ECAR AMZ2';

UPDATE rawdata_sem_duplicados
SET pais_torneio = 'Jamaica', cidade_torneio = 'Kingston'
WHERE Tournament = 'BRA V ECAR AZQF';

UPDATE rawdata_sem_duplicados
SET cidade_torneio = 'Tumon'
WHERE Tournament = 'POC vs. THA AOGII 1st RD';

UPDATE rawdata_sem_duplicados
SET pais_torneio = 'Uruguay'
WHERE Tournament = 'COL V URU AZ2' AND Date LIKE '1997.09.15%';

UPDATE rawdata_sem_duplicados
SET pais_torneio = 'Bahamas'
WHERE Tournament = 'BAH vs. GUA AG II 1st RD';

-- ============================================================
-- 4.11. Verificação dos países
-- ============================================================
-- Verificar os países (só podem sobrar os NULL dos locais por anunciar)
SELECT pais_torneio, COUNT(*) AS linhas
FROM rawdata_sem_duplicados
WHERE pais_torneio IS NULL
   OR pais_torneio NOT IN (SELECT CountryName FROM Country)
GROUP BY pais_torneio;

SELECT COUNT(DISTINCT pais_torneio) AS paises_depois FROM rawdata_sem_duplicados;

-- Colunas com o código do país e a data de início
ALTER TABLE rawdata_sem_duplicados
  ADD pais_id     VARCHAR(2),
  ADD data_inicio DATE;

UPDATE rawdata_sem_duplicados AS r
INNER JOIN Country AS c ON c.CountryName = r.pais_torneio
SET r.pais_id = c.Country_id;

UPDATE rawdata_sem_duplicados
SET data_inicio = STR_TO_DATE(LEFT(Date, 10), '%Y.%m.%d');

-- ============================================================
-- 4.12. Tabela Player
-- ============================================================
-- Criar e preencher a tabela Player
CREATE TABLE Player (
  Player_id  INT          NOT NULL AUTO_INCREMENT PRIMARY KEY,
  PlayerName VARCHAR(100) NOT NULL,
  Hand       VARCHAR(100) NULL,
  Backhand   VARCHAR(100) NULL,
  Born       VARCHAR(150) NULL,
  Height     INT          NULL,
  Link       VARCHAR(300) NOT NULL UNIQUE,
  CHECK (Hand IN ('Right-Handed', 'Left-Handed', 'Ambidextrous')),
  CHECK (Backhand IN ('Two-Handed Backhand', 'One-Handed Backhand')),
  CHECK (Height BETWEEN 150 AND 230)
);

INSERT INTO Player (PlayerName, Hand, Backhand, Born, Height, Link)
SELECT PlayerName,
       NULLIF(TRIM(SUBSTRING_INDEX(MAX(Hand), ',', 1)), ''),
       NULLIF(NULLIF(TRIM(SUBSTRING_INDEX(MAX(Hand), ',', -1)), ''), 'Unknown Backhand'),
       NULLIF(MAX(Born), ''),
       CASE WHEN MAX(Height) BETWEEN 150 AND 230 THEN MAX(Height) END,
       LinkPlayer
FROM rawdata_sem_duplicados
GROUP BY PlayerName, LinkPlayer
ORDER BY PlayerName;

SELECT COUNT(*) AS jogadores, SUM(Hand IS NULL) AS sem_mao, SUM(Backhand IS NULL) AS sem_backhand,
       SUM(Born IS NULL) AS sem_local, SUM(Height IS NULL) AS sem_altura,
       MIN(Height) AS altura_min, MAX(Height) AS altura_max
FROM Player;

-- ============================================================
-- 4.13. Tabela Tournament
-- ============================================================
-- Criar e preencher a tabela Tournament
CREATE TABLE Tournament (
  Tournament_id  INT          NOT NULL AUTO_INCREMENT PRIMARY KEY,
  TournamentName VARCHAR(150) NOT NULL,
  Start_date     DATE         NOT NULL,
  City           VARCHAR(100) NULL,
  Ground         VARCHAR(50)  NULL,
  Prize          INT          NULL,
  Country_id     VARCHAR(2)   NULL,
  UNIQUE (TournamentName, Start_date, Country_id),
  CHECK (Ground IN ('Hard', 'Clay', 'Grass', 'Carpet')),
  CHECK (Prize > 0),
  FOREIGN KEY (Country_id) REFERENCES Country (Country_id)
    ON DELETE RESTRICT ON UPDATE CASCADE
);

INSERT INTO Tournament (TournamentName, Start_date, City, Ground, Prize, Country_id)
SELECT Tournament,
       data_inicio,
       MAX(cidade_torneio),
       NULLIF(MAX(Ground), ''),
       MAX(CASE WHEN Prize <> '' THEN CAST(REGEXP_REPLACE(Prize, '[^0-9]', '') AS UNSIGNED) END),
       pais_id
FROM rawdata_sem_duplicados
GROUP BY Tournament, data_inicio, pais_id;

-- AUT V RSA 1RD (fevereiro de 1996) foi jogada em relva
UPDATE Tournament
SET Ground = 'Grass'
WHERE TournamentName = 'AUT V RSA 1RD'
  AND Start_date = '1996-02-05';

SELECT COUNT(*) AS torneios, SUM(Country_id IS NULL) AS sem_pais, SUM(Ground IS NULL) AS sem_piso,
       SUM(Prize IS NULL) AS sem_premio, SUM(City IS NULL) AS sem_cidade
FROM Tournament;

-- ============================================================
-- 4.14. Tabela Game
-- ============================================================
-- Criar e preencher a tabela Game
CREATE TABLE Game (
  Game_id       INT          NOT NULL AUTO_INCREMENT PRIMARY KEY,
  Player_id     INT          NOT NULL,
  Tournament_id INT          NOT NULL,
  Oponent       VARCHAR(150) NULL,
  Result        CHAR(1)      NOT NULL,
  Score         VARCHAR(100) NULL,
  Round         VARCHAR(50)  NOT NULL,
  GameRank      INT          NULL,
  CHECK (Result IN ('W', 'L')),
  CHECK (GameRank >= 1),
  FOREIGN KEY (Player_id)     REFERENCES Player (Player_id)
    ON DELETE RESTRICT ON UPDATE CASCADE,
  FOREIGN KEY (Tournament_id) REFERENCES Tournament (Tournament_id)
    ON DELETE RESTRICT ON UPDATE CASCADE
);

SELECT SUM(WL NOT IN ('W', 'L'))                                         AS sem_resultado,
       SUM(WL IN ('W', 'L') AND Oponent IN ('bye', 'NA') AND Score = '') AS bye_com_resultado
FROM rawdata_sem_duplicados;

INSERT INTO Game (Player_id, Tournament_id, Oponent, Result, Score, Round, GameRank)
SELECT p.Player_id, t.Tournament_id, NULLIF(r.Oponent, ''), r.WL, NULLIF(r.Score, ''), r.GameRound, r.GameRank
FROM rawdata_sem_duplicados AS r
INNER JOIN Player     AS p ON p.Link = r.LinkPlayer
INNER JOIN Tournament AS t ON t.TournamentName = r.Tournament
                          AND t.Start_date     = r.data_inicio
                          AND t.Country_id    <=> r.pais_id
WHERE r.WL IN ('W', 'L')
  AND NOT (r.Oponent IN ('bye', 'NA') AND r.Score = '');

-- ============================================================
-- Contagem das linhas das tabelas
-- ============================================================
-- Contar as linhas de cada tabela
SELECT (SELECT COUNT(*) FROM Country)    AS paises,
       (SELECT COUNT(*) FROM Player)     AS jogadores,
       (SELECT COUNT(*) FROM Tournament) AS torneios,
       (SELECT COUNT(*) FROM Game)       AS jogos;

SELECT SUM(Oponent IS NULL) AS jogos_sem_adversario, SUM(Score IS NULL) AS jogos_sem_score,
       SUM(Score LIKE '%W/O%') AS walkovers
FROM Game;

-- ============================================================
-- 5. Perguntas do enunciado
-- ============================================================
-- Perguntas do enunciado

-- Pergunta 1a: número de jogadores por país
CREATE VIEW q1a_jogadores_por_pais AS
SELECT c.CountryName                AS pais,
       COUNT(DISTINCT g.Player_id)  AS jogadores
FROM Country AS c
INNER JOIN Tournament AS t ON t.Country_id    = c.Country_id
INNER JOIN Game       AS g ON g.Tournament_id = t.Tournament_id
GROUP BY c.CountryName
ORDER BY jogadores DESC;

-- Pergunta 1b: número de torneios por país
CREATE VIEW q1b_torneios_por_pais AS
SELECT c.CountryName AS pais,
       COUNT(*)      AS torneios
FROM Country AS c
INNER JOIN Tournament AS t ON t.Country_id = c.Country_id
GROUP BY c.CountryName
ORDER BY torneios DESC;

-- Pergunta 1c: número de rondas por país
CREATE VIEW q1c_rondas_por_pais AS
SELECT c.CountryName                            AS pais,
       COUNT(DISTINCT g.Tournament_id, g.Round) AS rondas
FROM Country AS c
INNER JOIN Tournament AS t ON t.Country_id    = c.Country_id
INNER JOIN Game       AS g ON g.Tournament_id = t.Tournament_id
GROUP BY c.CountryName
ORDER BY rondas DESC;

-- Pergunta 1: as três alíneas numa só tabela
SELECT a.pais,
       a.jogadores,
       b.torneios,
       c.rondas
FROM q1a_jogadores_por_pais AS a
INNER JOIN q1b_torneios_por_pais AS b ON b.pais = a.pais
INNER JOIN q1c_rondas_por_pais   AS c ON c.pais = a.pais
ORDER BY b.torneios DESC;

-- Pergunta 2: top 10 jogadores com maior % de vitórias (mínimo 100 jogos)
CREATE VIEW q2_top10_vitorias AS
SELECT p.PlayerName                                   AS jogador,
       COUNT(*)                                       AS jogos,
       SUM(g.Result = 'W')                            AS vitorias,
       ROUND(100 * SUM(g.Result = 'W') / COUNT(*), 2) AS pct_vitorias
FROM Game AS g
INNER JOIN Player AS p ON p.Player_id = g.Player_id
WHERE g.Score IS NULL OR g.Score NOT LIKE '%W/O%'
GROUP BY p.Player_id, p.PlayerName
HAVING COUNT(*) >= 100
ORDER BY pct_vitorias DESC, vitorias DESC, jogador
LIMIT 10;

-- Pergunta 3: top 10 esquerdinos com maior % de vitórias em Grand Slams (mínimo 20 jogos)
CREATE VIEW q3_top10_esquerdinos_gs AS
SELECT p.PlayerName                                   AS jogador,
       COUNT(*)                                       AS jogos_grand_slam,
       SUM(g.Result = 'W')                            AS vitorias,
       ROUND(100 * SUM(g.Result = 'W') / COUNT(*), 2) AS pct_vitorias
FROM Game AS g
INNER JOIN Player     AS p ON p.Player_id     = g.Player_id
INNER JOIN Tournament AS t ON t.Tournament_id = g.Tournament_id
WHERE p.Hand = 'Left-Handed'
  AND t.TournamentName IN ('Australian Open', 'Roland Garros', 'Wimbledon', 'US Open')
  AND (g.Score IS NULL OR g.Score NOT LIKE '%W/O%')
GROUP BY p.Player_id, p.PlayerName
HAVING COUNT(*) >= 20
ORDER BY pct_vitorias DESC, vitorias DESC, jogador
LIMIT 10;

-- Pergunta 4: top 5 jogadores com mais vitórias em piso Hard
CREATE VIEW q4_top5_vitorias_hard AS
SELECT p.PlayerName AS jogador,
       COUNT(*)     AS vitorias_hard
FROM Game AS g
INNER JOIN Player     AS p ON p.Player_id     = g.Player_id
INNER JOIN Tournament AS t ON t.Tournament_id = g.Tournament_id
WHERE t.Ground = 'Hard'
  AND g.Result = 'W'
  AND (g.Score IS NULL OR g.Score NOT LIKE '%W/O%')
GROUP BY p.Player_id, p.PlayerName
ORDER BY vitorias_hard DESC, jogador
LIMIT 5;

-- Ver os resultados
SELECT * FROM q1a_jogadores_por_pais;
SELECT * FROM q1b_torneios_por_pais;
SELECT * FROM q1c_rondas_por_pais;
SELECT * FROM q2_top10_vitorias;
SELECT * FROM q3_top10_esquerdinos_gs;
SELECT * FROM q4_top5_vitorias_hard;

