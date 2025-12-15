-- part2.sql

-- Процедура для добавления P2P-проверки
CREATE OR REPLACE PROCEDURE add_p2p_check(
    p_checkingpeer VARCHAR,
    p_checkedpeer VARCHAR,
    p_task VARCHAR,
    p_state check_status,
    p_time TIME
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_check_id BIGINT;
    v_p2p_id BIGINT;
BEGIN
    -- Проверка существования пиров
    IF NOT EXISTS (SELECT 1 FROM peers WHERE nickname = p_checkingpeer) THEN
        RAISE EXCEPTION 'Peer % does not exist', p_checkingpeer;
    END IF;
    IF NOT EXISTS (SELECT 1 FROM peers WHERE nickname = p_checkedpeer) THEN
        RAISE EXCEPTION 'Peer % does not exist', p_checkedpeer;
    END IF;
    IF NOT EXISTS (SELECT 1 FROM tasks WHERE title = p_task) THEN
        RAISE EXCEPTION 'Task % does not exist', p_task;
    END IF;

    -- Вставка записи в checks
    INSERT INTO checks (peer, task, "Date")
    VALUES (p_checkedpeer, p_task, CURRENT_DATE)
    RETURNING id INTO v_check_id;

    -- Вставка записи в p2p
    INSERT INTO p2p ("Check", checkingpeer, state, "Time")
    VALUES (v_check_id, p_checkingpeer, p_state, p_time)
    RETURNING id INTO v_p2p_id;

    -- Если состояние "Start", то не нужно ничего делать дальше
    -- Если состояние "Success" или "Failure", то добавляем запись в transferredpoints
    IF p_state IN ('Success', 'Failure') THEN
        -- Предположим, что количество передаваемых баллов фиксировано (например, 10)
        -- В реальном проекте это может зависеть от задачи или других факторов
        INSERT INTO transferredpoints (checkingpeer, checkedpeer, pointsamount)
        VALUES (p_checkingpeer, p_checkedpeer, 10);
    END IF;
END;
$$;

-- Процедура для добавления проверки Verter
CREATE OR REPLACE PROCEDURE add_verter_check(
    p_check_id BIGINT,
    p_state check_status,
    p_time TIME
)
LANGUAGE plpgsql
AS $$
BEGIN
    -- Проверка существования записи в checks
    IF NOT EXISTS (SELECT 1 FROM checks WHERE id = p_check_id) THEN
        RAISE EXCEPTION 'Check with ID % does not exist', p_check_id;
    END IF;

    -- Вставка записи в verter
    INSERT INTO verter ("Check", state, "Time")
    VALUES (p_check_id, p_state, p_time);

    -- Если состояние "Success", то добавляем XP
    IF p_state = 'Success' THEN
        -- Получаем максимальное количество XP за задачу
        DECLARE
            v_maxxp INTEGER;
            v_task VARCHAR;
        BEGIN
            SELECT task INTO v_task FROM checks WHERE id = p_check_id;
            SELECT maxxp INTO v_maxxp FROM tasks WHERE title = v_task;

            -- Вставляем XP
            INSERT INTO xp ("Check", xpamount)
            VALUES (p_check_id, v_maxxp);
        END;
    END IF;
END;
$$;

-- Триггер для обновления таблицы p2p при изменении состояния
-- (В данном случае, триггер не нужен, так как состояние устанавливается при вставке.
-- Но если требуется логика при обновлении, можно добавить.)

-- Триггер для обновления таблицы xp при успешной проверке Verter
-- (Также реализовано в процедуре add_verter_check, поэтому отдельный триггер не нужен.)