-- part1.sql

-- Создание базы данных
CREATE DATABASE IF NOT EXISTS info21;
\c info21;

-- Создание типа перечисления для состояния проверки
CREATE TYPE check_status AS ENUM ('Start', 'Success', 'Failure');

-- Создание таблицы peers
CREATE TABLE IF NOT EXISTS peers (
    nickname VARCHAR(32) PRIMARY KEY,
    birthday DATE NOT NULL
);

-- Создание таблицы tasks
CREATE TABLE IF NOT EXISTS tasks (
    title VARCHAR(64) PRIMARY KEY,
    parenttask VARCHAR(64),
    maxxp INTEGER NOT NULL CHECK (maxxp > 0)
);

-- Создание таблицы checks
CREATE TABLE IF NOT EXISTS checks (
    id BIGSERIAL PRIMARY KEY,
    peer VARCHAR(32) NOT NULL REFERENCES peers(nickname) ON DELETE CASCADE,
    task VARCHAR(64) NOT NULL REFERENCES tasks(title) ON DELETE CASCADE,
    "Date" DATE NOT NULL
);

-- Создание таблицы p2p
CREATE TABLE IF NOT EXISTS p2p (
    id BIGSERIAL PRIMARY KEY,
    "Check" BIGINT NOT NULL REFERENCES checks(id) ON DELETE CASCADE,
    checkingpeer VARCHAR(32) NOT NULL REFERENCES peers(nickname) ON DELETE CASCADE,
    state check_status NOT NULL,
    "Time" TIME NOT NULL
);

-- Создание таблицы verter
CREATE TABLE IF NOT EXISTS verter (
    id BIGSERIAL PRIMARY KEY,
    "Check" BIGINT NOT NULL REFERENCES checks(id) ON DELETE CASCADE,
    state check_status NOT NULL,
    "Time" TIME NOT NULL
);

-- Создание таблицы transferredpoints
CREATE TABLE IF NOT EXISTS transferredpoints (
    id BIGSERIAL PRIMARY KEY,
    checkingpeer VARCHAR(32) NOT NULL REFERENCES peers(nickname) ON DELETE CASCADE,
    checkedpeer VARCHAR(32) NOT NULL REFERENCES peers(nickname) ON DELETE CASCADE,
    pointsamount INTEGER NOT NULL CHECK (pointsamount >= 0)
);

-- Создание таблицы friends
CREATE TABLE IF NOT EXISTS friends (
    id BIGSERIAL PRIMARY KEY,
    peer1 VARCHAR(32) NOT NULL REFERENCES peers(nickname) ON DELETE CASCADE,
    peer2 VARCHAR(32) NOT NULL REFERENCES peers(nickname) ON DELETE CASCADE
);

-- Создание таблицы recommendations
CREATE TABLE IF NOT EXISTS recommendations (
    id BIGSERIAL PRIMARY KEY,
    peer VARCHAR(32) NOT NULL REFERENCES peers(nickname) ON DELETE CASCADE,
    recommendedpeer VARCHAR(32) NOT NULL REFERENCES peers(nickname) ON DELETE CASCADE
);

-- Создание таблицы xp
CREATE TABLE IF NOT EXISTS xp (
    id BIGSERIAL PRIMARY KEY,
    "Check" BIGINT NOT NULL REFERENCES checks(id) ON DELETE CASCADE,
    xpamount INTEGER NOT NULL CHECK (xpamount > 0)
);

-- Создание таблицы timetracking
CREATE TABLE IF NOT EXISTS timetracking (
    id BIGSERIAL PRIMARY KEY,
    peer VARCHAR(32) NOT NULL REFERENCES peers(nickname) ON DELETE CASCADE,
    "Date" DATE NOT NULL,
    "Time" TIME NOT NULL,
    state INTEGER NOT NULL CHECK (state IN (1, 2)) -- 1 = вход, 2 = выход
);