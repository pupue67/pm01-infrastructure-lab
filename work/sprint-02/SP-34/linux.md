# S2-01 · Linux и Bash (SP-34)

ServicePro, сервисный участок №4, вариант 3.4. Среда: GitHub Codespaces.

## Ресурс и матрица доступа

Файл `/opt/pm01-s2/status.txt` содержит `unit=SP-34`. Владелец root, группа s2readers. Каталог 750, файл 640. Оператор входит в группу, гость — нет.

| Пользователь | Чтение | Запись | Проход в каталог |
| --- | --- | --- | --- |
| s2operator | да / да | нет / нет | да / да |
| s2guest | нет / нет | нет / нет | нет / нет |

В таблице указан ожидаемый и фактический доступ.

## Настройка и проверка

```bash
sudo groupadd s2readers
sudo useradd -m -s /bin/bash s2operator
sudo useradd -m -s /bin/bash s2guest
sudo usermod -aG s2readers s2operator
sudo install -d -o root -g s2readers -m 750 /opt/pm01-s2
sudo install -o root -g s2readers -m 640 /dev/null /opt/pm01-s2/status.txt
echo unit=SP-34 | sudo tee /opt/pm01-s2/status.txt
```

![Настройка пользователей и прав](s2-01-evidence/01-setup.png)

Я проверил доступ от имени оператора и гостя через `sudo runuser -u`. Код 0 означает разрешение, 1 — отказ.

![Проверка исходной матрицы](s2-01-evidence/02-matrix.png)

## ACL

После установки пакета `acl` в Codespace:

```bash
sudo getfacl /opt/pm01-s2 /opt/pm01-s2/status.txt
sudo runuser -u s2guest -- cat /opt/pm01-s2/status.txt
```

До выдачи доступа — Permission denied.

![Исходные права ACL](s2-01-evidence/08-codespace-acl-before.png)

```bash
sudo setfacl -m u:s2guest:--x /opt/pm01-s2
sudo setfacl -m u:s2guest:r-- /opt/pm01-s2/status.txt
sudo getfacl /opt/pm01-s2 /opt/pm01-s2/status.txt
sudo runuser -u s2guest -- cat /opt/pm01-s2/status.txt
```

Гость получил право прохода и чтения файла. Результат: `unit=SP-34`. Права записи не выданы.

![Временная выдача ACL](s2-01-evidence/09-codespace-acl-grant.png)

```bash
sudo setfacl -x u:s2guest /opt/pm01-s2/status.txt
sudo setfacl -x u:s2guest /opt/pm01-s2
sudo getfacl /opt/pm01-s2 /opt/pm01-s2/status.txt
sudo runuser -u s2guest -- cat /opt/pm01-s2/status.txt
sudo runuser -u s2operator -- cat /opt/pm01-s2/status.txt
```

После отзыва запись пользователя s2guest отсутствует. Гостю снова отказано в чтении, оператор по-прежнему читает файл.

![Отзыв ACL и проверка доступа](s2-01-evidence/10-codespace-acl-revoke.png)

## Bash-скрипт

`check-service.sh` проверяет HTTP-ответ, таймаут 5 секунд. Синтаксис проверен через `bash -n`. Результаты запуска копии скрипта в Codespace до установки ACL:

| Проверка | Результат | Код выхода |
| --- | --- | --- |
| /api/health | HTTP 200 | 0 |
| /does-not-exist | HTTP 404 | 1 |
| 127.0.0.1:1 | нет соединения | 2 |

![Код скрипта и результаты](s2-01-evidence/07-codespace-http.png)
