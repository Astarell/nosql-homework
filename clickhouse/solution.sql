-- Решение заданий по ClickHouse

-- 1. Создание таблицы
-- TODO: скопируйте и доработайте CREATE TABLE из schema.sql
CREATE TABLE IF NOT EXISTS server_logs
(
  timestamp DateTime,
  user_id UInt32,
  endpoint String,
  response_time_ms UInt32,
  status_code UInt16
) ENGINE = MergeTree()
ORDER BY timestamp;

-- 2. Загрузка данных из CSV
-- Подсказка: можно использовать clickhouse-client с параметром --query
-- Пример команды (выполняется в терминале):
-- cat server_logs.csv | clickhouse-client --query="INSERT INTO server_logs FORMAT CSVWithNames"


-- 3. Запрос: Топ-5 самых медленных endpoint'ов (по среднему времени ответа)
-- TODO: напишите SELECT запрос
SELECT endpoint,
       ROUND(AVG(response_time_ms), 2) AS avg_response_time_ms
FROM server_logs
GROUP BY endpoint
ORDER BY avg_response_time_ms DESC
LIMIT 5;


-- 4. Запрос: Количество запросов по часам за весь период в логах
-- TODO: напишите SELECT запрос с использованием функции toHour() или formatDateTime()
SELECT toHour(timestamp) AS hour,
       COUNT(*) AS request_counter
FROM server_logs
GROUP BY hour
ORDER BY hour;

-- 5. Запрос: Процент ошибок (status_code >= 400) для каждого endpoint'а
-- TODO: напишите SELECT запрос с вычислением процента ошибок
SELECT endpoint,
       ROUND(countIf(status_code >= 400) * 100 / COUNT(*), 2) AS error_percentage
FROM server_logs
GROUP BY endpoint;
