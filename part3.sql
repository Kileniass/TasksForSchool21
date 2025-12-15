-- part3.sql

-- Функция для возврата таблицы transferredpoints в более читаемом виде
CREATE OR REPLACE FUNCTION get_transferred_points_readable()
RETURNS TABLE (
    checking_peer VARCHAR,
    checked_peer VARCHAR,
    points_amount INTEGER
)
LANGUAGE sql
AS $$
    SELECT checkingpeer, checkedpeer, pointsamount
    FROM transferredpoints;
$$;

-- Функция для возврата таблицы: username, название проверенной задачи, количество полученного XP
CREATE OR REPLACE FUNCTION get_peer_xp_info()
RETURNS TABLE (
    username VARCHAR,
    task_title VARCHAR,
    xp_received INTEGER
)
LANGUAGE sql
AS $$
    SELECT c.peer, c.task, x.xpamount
    FROM checks c
    JOIN xp x ON c.id = x."Check";
$$;

-- Функция для поиска пиров, которые не покидали кампус весь день
CREATE OR REPLACE FUNCTION get_peers_never_left_campus()
RETURNS TABLE (
    peer_nickname VARCHAR
)
LANGUAGE plpgsql
AS $$
BEGIN
    RETURN QUERY
    SELECT DISTINCT t.peer
    FROM timetracking t
    WHERE t."Date" = CURRENT_DATE
      AND t.state = 1 -- вход
      AND NOT EXISTS (
          SELECT 1
          FROM timetracking t2
          WHERE t2.peer = t.peer
            AND t2."Date" = t."Date"
            AND t2.state = 2 -- выход
      );
END;
$$;

-- Функция для расчета изменения количества баллов каждого пира с помощью таблицы transferredpoints
CREATE OR REPLACE FUNCTION calculate_peer_points_change()
RETURNS TABLE (
    peer_nickname VARCHAR,
    points_change INTEGER
)
LANGUAGE sql
AS $$
    SELECT p.nickname, COALESCE(SUM(tp.pointsamount), 0) AS points_change
    FROM peers p
    LEFT JOIN (
        SELECT checkingpeer AS peer, SUM(pointsamount) AS pointsamount
        FROM transferredpoints
        GROUP BY checkingpeer
        UNION ALL
        SELECT checkedpeer AS peer, -SUM(pointsamount) AS pointsamount
        FROM transferredpoints
        GROUP BY checkedpeer
    ) tp ON p.nickname = tp.peer
    GROUP BY p.nickname;
$$;

-- Дополнительные функции (по желанию)

-- Функция для получения списка друзей пира
CREATE OR REPLACE FUNCTION get_friends_of_peer(p_peer VARCHAR)
RETURNS TABLE (
    friend_nickname VARCHAR
)
LANGUAGE sql
AS $$
    SELECT CASE
               WHEN peer1 = p_peer THEN peer2
               ELSE peer1
           END AS friend_nickname
    FROM friends
    WHERE peer1 = p_peer OR peer2 = p_peer;
$$;

-- Функция для получения рекомендаций пира
CREATE OR REPLACE FUNCTION get_recommendations_by_peer(p_peer VARCHAR)
RETURNS TABLE (
    recommended_peer VARCHAR
)
LANGUAGE sql
AS $$
    SELECT recommendedpeer
    FROM recommendations
    WHERE peer = p_peer;
$$;