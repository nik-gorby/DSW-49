-- Создадим БД (схему)
CREATE DATABASE homework;

-- Создадим таблицу
CREATE TABLE homework.metrika
(
    `EventDate` Date,
    `CounterID` UInt64,
    `UserID` UInt64,
    `RegionID` UInt32
)
ENGINE = MergeTree()
PARTITION BY toYYYYMM(EventDate)
ORDER BY (CounterID, EventDate, intHash32(UserID));

-- Создадим таблицу с движком File
CREATE TABLE homework.metrika_file (
    `EventDate` Date,
    `CounterID` UInt64,
    `UserID` UInt64,
    `RegionID` UInt32
)
ENGINE = File(TSV, 'metrika_sample.tsv'); -- файл находится в директории \var\lib\clickhouse\user_files

--Загрузим данные в таблицу
INSERT INTO homework.metrika
SELECT
    EventDate,
    CounterID,
    UserID,
    RegionID
FROM homework.metrika_file;

-- Запрос для нахождения пользователя с максимальным количеством просмотров страниц
SELECT
    UserID,
    COUNT(*) AS page_views
FROM homework.metrika
GROUP BY UserID
ORDER BY page_views DESC
LIMIT 1;

-- создадим таблицу для суммирования
CREATE TABLE homework.metrika_summing (
    UserID UInt64,
    SumViews UInt32
)
ENGINE = SummingMergeTree()
ORDER BY UserID;

--Создадим материальное представление для нахождения пользователя с максимальным количеством просмотров страниц
CREATE MATERIALIZED VIEW homework.metrika_summing_mv TO homework.metrika_summing
AS
SELECT
    UserID,
    COUNT(*) AS SumViews
FROM homework.metrika
GROUP BY UserID;

TRUNCATE TABLE homework.metrika;
TRUNCATE TABLE homework.metrika_summing;

--Запрос к пердставлению для нахождения пользователя с максимальным количеством просмотров страниц
SELECT
    UserID,
    SumViews
FROM homework.metrika_summing_mv FINAL
ORDER BY SumViews DESC
LIMIT 1;

--Для проверки работы
INSERT INTO metrika (EventDate, CounterID, UserID, RegionID)
VALUES (toDate('2014-03-21'), 44552, 1313448155240738815, 55);
