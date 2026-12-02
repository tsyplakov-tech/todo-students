# Независимая проверка через PostgreSQL

Откройте Adminer по отдельно отправленной ссылке со случайным адресом и войдите с выданными реквизитами PostgreSQL.
Выберите базу `todo_express`, схему `todo` и таблицу `tasks`. Adminer подключается к той же PostgreSQL 18, что и приложение.

Для проверки добавьте через Adminer строку с новым UUID, логином автора в `owner_login`, названием, `done=false` и отдельным `run_id`, например `review`.
Откройте эту группу в приложении и нажмите «Обновить». Затем измените название или `done` в Adminer и снова обновите список.
Удалите добавленную строку в Adminer и убедитесь, что она исчезла из приложения. Для проверки обратного направления создайте, измените и удалите тестовую запись в приложении, сверяя изменения в Adminer.

Проверяющему нужна отдельная роль с `CONNECT` к БД, `USAGE` на схему `todo` и `SELECT`, `INSERT`, `UPDATE`, `DELETE` на `todo.tasks`.
Если согласовано сетевое подключение напрямую или через ограниченный SSH-туннель, те же операции можно выполнить через `psql`.

```bash
# REVIEW_DATABASE_URL — приватная строка с ролью todo_reviewer.
psql "$REVIEW_DATABASE_URL"
```

В psql задайте собственный Moodle-логин (тот же, что у сервера):

```sql
\set owner 'YOUR_MOODLE_LOGIN'
SELECT id, owner_login, title, done, run_id, created_at FROM todo.tasks;
-- Сверьте дело, созданное через интерфейс, с БД.
INSERT INTO todo.tasks(id, owner_login, title, done, run_id)
VALUES (gen_random_uuid(), :'owner', 'Добавлено преподавателем через SQL', false, 'review')
RETURNING id;
-- В интерфейсе выберите runId review и нажмите «Обновить».
UPDATE todo.tasks SET title='Изменено в SQL', done=true
WHERE owner_login=:'owner' AND run_id='review';
-- Обновите интерфейс: заголовок и флажок изменятся.
DELETE FROM todo.tasks WHERE owner_login=:'owner' AND run_id='review';
-- Обновите интерфейс: дела исчезнут. Также проверьте CRUD API → SQL.
```

Персональное дело видно в группе `manual`. Для проверки изменений используйте отдельную тестовую группу.
