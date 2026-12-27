# S2-02 — Права PostgreSQL

Вариант 3.4, ServicePro, SP-34. БД `labdb`, таблица `s2_sp.work_orders`.
Среда: GitHub Codespaces.

## Настройка

`python3 sprint-02/scripts/prepare-db.py` — 2 учебные строки SP-34.
Созданы роли `s2_reader` и `s2_editor` без LOGIN и административных привилегий. Обеим выдан USAGE на схему. Права по `\dp`: reader=r, editor=arw.

## Матрица прав

| Операция | s2_reader (ожидание / факт) | s2_editor (ожидание / факт) |
|---|---|---|
| SELECT | да / 2 строки | да / 2 строки |
| INSERT | нет / отказ | да / INSERT 0 1 |
| UPDATE | нет / отказ | да / UPDATE 1 |
| DELETE | нет / отказ | нет / отказ |

Я выполнял запросы отдельно под `SET LOCAL ROLE` в транзакциях с `ROLLBACK`. Активную роль я проверял через `current_user`. Отказы: `permission denied for table work_orders`.
После отката обе строки SP-34 сохранены, в `public.tickets` по-прежнему 3 строки. Права labuser не менялись.
`/api/health` — 200 OK, database=connected.

## Скриншоты

![Подготовка таблицы и ролей](s2-02-evidence/cs-01-setup.png)

![Права и исходные строки](s2-02-evidence/cs-02a-roles.png)

![Проверка читателя](s2-02-evidence/cs-02-reader.png)

![Проверка редактора и откат](s2-02-evidence/cs-03-editor.png)

![Проверка API](s2-02-evidence/cs-04-health.png)
