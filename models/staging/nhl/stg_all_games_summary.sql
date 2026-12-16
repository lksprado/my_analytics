{{
  config(
    tags = ['nhl','staging', 'game_id'],
    post_hook = [
        "create index if not exists idx_games_summary on {{ this }} (game_id)"
    ]
    )
}}

-- A agenda (api-web) vem uma vez por time (mandante e visitante): um registro por jogo.
-- Ela só traz as temporadas baixadas pela ingestão; o histórico vem da tabela antiga da
-- API de stats (congelada), só para os jogos que não estão na agenda.
WITH
source AS (
    SELECT DISTINCT ON (payload ->> 'id') payload
    FROM {{ source('nhl', 'nhl_raw_all_games_schedule') }}
    WHERE payload ->> 'gameScheduleState' = 'OK'
    ORDER BY payload ->> 'id'
),

renamed AS (
    SELECT
        (payload ->> 'id')::INT                       AS game_id,
        (payload ->> 'season')::INT                   AS season_id,
        (payload ->> 'gameDate')::DATE                AS game_date,
        (payload ->> 'gameType')::INT                 AS game_type_id,
        (payload -> 'homeTeam' ->> 'score')::INT      AS home_score,
        (payload -> 'homeTeam' ->> 'id')::INT         AS home_team_id,
        CASE payload ->> 'gameState'
            WHEN 'FUT' THEN 1
            WHEN 'PRE' THEN 2
            WHEN 'LIVE' THEN 3
            WHEN 'CRIT' THEN 4
            WHEN 'FINAL' THEN 6
            WHEN 'OFF' THEN 7
        END                                           AS game_state_id,
        (payload -> 'awayTeam' ->> 'score')::INT      AS visiting_score,
        (payload -> 'awayTeam' ->> 'id')::INT         AS visiting_team_id,
        (
            (payload ->> 'startTimeUTC')::TIMESTAMPTZ
            AT TIME ZONE 'America/New_York'
        )                                             AS game_start_timestamp_et,
        1                                             AS game_schedule_state_id,
        ((payload ->> 'id')::BIGINT % 10000)::TEXT    AS game_number,
        (payload -> 'periodDescriptor' ->> 'number')  AS period,
        CASE
            WHEN payload ->> 'gameType' LIKE '1' THEN 'preseason'
            WHEN payload ->> 'gameType' LIKE '2' THEN 'regular'
            WHEN payload ->> 'gameType' LIKE '3' THEN 'playoffs'
        END                                           AS game_type_name,
        (payload ->> 'gameDate')::DATE < CURRENT_DATE AS has_happened_by_time,
        payload ->> 'gameState' = 'OFF'               AS has_happened_by_status,
        '{{ run_started_at }}'::TIMESTAMPTZ           AS model_run_at
    FROM source
),

historico AS (
    SELECT DISTINCT ON (payload ->> 'id') payload
    FROM {{ source('nhl', 'nhl_raw_all_games_summary') }}
    WHERE (payload ->> 'gameScheduleStateId')::INT = 1
    ORDER BY payload ->> 'id', loaded_at_utc DESC
),

renamed_historico AS (
    SELECT
        (payload ->> 'id')::INT                       AS game_id,
        (payload ->> 'season')::INT                   AS season_id,
        (payload ->> 'gameDate')::DATE                AS game_date,
        (payload ->> 'gameType')::INT                 AS game_type_id,
        (payload ->> 'homeScore')::INT                AS home_score,
        (payload ->> 'homeTeamId')::INT               AS home_team_id,
        (payload ->> 'gameStateId')::INT              AS game_state_id,
        (payload ->> 'visitingScore')::INT            AS visiting_score,
        (payload ->> 'visitingTeamId')::INT           AS visiting_team_id,
        (payload ->> 'easternStartTime')::TIMESTAMP   AS game_start_timestamp_et,
        (payload ->> 'gameScheduleStateId')::INT      AS game_schedule_state_id,
        (payload ->> 'gameNumber')                    AS game_number,
        (payload ->> 'period')                        AS period,
        CASE
            WHEN payload ->> 'gameType' LIKE '1' THEN 'preseason'
            WHEN payload ->> 'gameType' LIKE '2' THEN 'regular'
            WHEN payload ->> 'gameType' LIKE '3' THEN 'playoffs'
        END                                           AS game_type_name,
        (payload ->> 'gameDate')::DATE < CURRENT_DATE AS has_happened_by_time,
        (payload ->> 'gameStateId')::INT = 7          AS has_happened_by_status,
        '{{ run_started_at }}'::TIMESTAMPTZ           AS model_run_at
    FROM historico
)

SELECT * FROM renamed
UNION ALL
SELECT h.*
FROM renamed_historico AS h
WHERE NOT EXISTS (SELECT 1 FROM renamed AS r WHERE r.game_id = h.game_id)
