
# 0 Задание
# Общий перенос таблиц в scylladb
CREATE KEYSPACE scylla_task WITH replication = {'class':'SimpleStrategy', 'replication_factor':1};

CREATE TABLE scylla_task.users
(
    user_id  INT PRIMARY KEY,
    username TEXT,
    email    TEXT
);

CREATE TABLE scylla_task.posts
(
    post_id    INT PRIMARY KEY,
    user_id    INT,
    topic_id   INT,
    content    TEXT,
    created_at TIMESTAMP
);


# 1 Задание
CREATE TABLE scylla_task.posts_by_user (
    user_id      INT,
    created_at   TIMESTAMP,
    post_id      INT,
    topic_id     INT,
    content      TEXT,
    username     TEXT,
    PRIMARY KEY (user_id, created_at, post_id)
) WITH CLUSTERING ORDER BY (created_at DESC, post_id DESC);

SELECT post_id,
       content,
       created_at
FROM scylla_task.posts_by_user
WHERE user_id = 1;

# 2 Задание
SELECT post_id,
       content,
       created_at,
       username
FROM scylla_task.posts_by_user
WHERE user_id = 1
LIMIT 1;

# 3 Задание
SELECT post_id,
       content,
       created_at
FROM scylla_task.posts_by_user
WHERE created_at > '2026-03-22 15:00:00+0000' AND user_id = 1
ALLOW FILTERING;

# 4 Задание
CREATE TABLE scylla_task.posts_by_topic_and_day (
    topic_id   INT,
    post_day   DATE,
    created_at TIMESTAMP,
    post_id    INT,
    user_id    INT,
    username   TEXT,
    content    TEXT,
    PRIMARY KEY ((topic_id, post_day), created_at)
) WITH CLUSTERING ORDER BY (created_at DESC);

SELECT user_id,
       username,
       post_id,
       created_at
FROM scylla_task.posts_by_topic_and_day
WHERE post_day = '2026-04-22' AND topic_id = 2;
