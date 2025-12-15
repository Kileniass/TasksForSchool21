-- part4.sql

-- Создание тестовой базы данных
CREATE DATABASE IF NOT EXISTS info21_test;
\c info21_test;

-- Процедура для уничтожения всех таблиц в текущей базе данных
CREATE OR REPLACE PROCEDURE destroy_all_tables()
LANGUAGE plpgsql
AS $$
DECLARE
    r RECORD;
BEGIN
    FOR r IN SELECT tablename FROM pg_tables WHERE schemaname = 'public' LOOP
        EXECUTE 'DROP TABLE IF EXISTS ' || quote_ident(r.tablename) || ' CASCADE';
    END LOOP;
END;
$$;

-- Процедура для вывода списка имен и параметров всех скалярных пользовательских SQL-функций
CREATE OR REPLACE PROCEDURE list_scalar_functions()
LANGUAGE plpgsql
AS $$
DECLARE
    r RECORD;
BEGIN
    FOR r IN
        SELECT proname AS function_name,
               pg_get_function_identity_arguments(oid) AS parameters
        FROM pg_proc
        WHERE prokind = 'f'
          AND pronamespace = (SELECT oid FROM pg_namespace WHERE nspname = 'public')
    LOOP
        RAISE NOTICE 'Function: %, Parameters: %', r.function_name, r.parameters;
    END LOOP;
END;
$$;

-- Процедура для уничтожения всех триггеров DML в текущей базе данных
CREATE OR REPLACE PROCEDURE destroy_all_triggers()
LANGUAGE plpgsql
AS $$
DECLARE
    r RECORD;
BEGIN
    FOR r IN
        SELECT trigger_name, event_object_table
        FROM information_schema.triggers
        WHERE trigger_schema = 'public'
    LOOP
        EXECUTE 'DROP TRIGGER IF EXISTS ' || quote_ident(r.trigger_name) ||
                ' ON ' || quote_ident(r.event_object_table) || ' CASCADE';
    END LOOP;
END;
$$;

-- Процедура для вывода имен и описаний типов объектов, содержащих указанную строку
CREATE OR REPLACE PROCEDURE find_objects_with_string(p_search_string VARCHAR)
LANGUAGE plpgsql
AS $$
DECLARE
    r RECORD;
BEGIN
    RAISE NOTICE 'Searching for objects containing: %', p_search_string;

    -- Поиск таблиц
    FOR r IN
        SELECT 'TABLE' AS object_type, tablename AS object_name, '' AS description
        FROM pg_tables
        WHERE schemaname = 'public'
          AND tablename ILIKE '%' || p_search_string || '%'
    LOOP
        RAISE NOTICE 'Type: %, Name: %, Description: %', r.object_type, r.object_name, r.description;
    END LOOP;

    -- Поиск функций
    FOR r IN
        SELECT 'FUNCTION' AS object_type, proname AS object_name, pg_get_functiondef(oid) AS description
        FROM pg_proc
        WHERE prokind = 'f'
          AND pronamespace = (SELECT oid FROM pg_namespace WHERE nspname = 'public')
          AND proname ILIKE '%' || p_search_string || '%'
    LOOP
        RAISE NOTICE 'Type: %, Name: %, Description: %', r.object_type, r.object_name, r.description;
    END LOOP;

    -- Поиск триггеров
    FOR r IN
        SELECT 'TRIGGER' AS object_type, trigger_name AS object_name, action_statement AS description
        FROM information_schema.triggers
        WHERE trigger_schema = 'public'
          AND trigger_name ILIKE '%' || p_search_string || '%'
    LOOP
        RAISE NOTICE 'Type: %, Name: %, Description: %', r.object_type, r.object_name, r.description;
    END LOOP;
END;
$$;