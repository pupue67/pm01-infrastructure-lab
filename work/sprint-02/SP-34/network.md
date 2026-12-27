# S2-03 — Сетевой стенд

Вариант 3.4, ServicePro, SP-34.
Проект: `network.pkt`. Среда: Cisco Packet Tracer 8.2.2 (локально).

## Схема и адресный план

R1 (1941), SW1 (2960), два ПК инженеров, сервер и гостевой ПК.

| Устройство / интерфейс | IP / маска | Шлюз | VLAN / порт |
|---|---|---|---|
| PC-ENG1 | 10.34.50.10/24 | 10.34.50.1 | VLAN 50, SW1 Fa0/3 |
| PC-ENG2 | 10.34.50.11/24 | 10.34.50.1 | VLAN 50, SW1 Fa0/5 |
| SRV | 10.34.60.10/24 | 10.34.60.1 | VLAN 60, SW1 Fa0/7 |
| PC-GUEST | 10.34.70.10/24 | 10.34.70.1 | R1 Gi0/1, отдельный L3 |
| R1 Gi0/0.50 | 10.34.50.1/24 | — | VLAN 50 |
| R1 Gi0/0.60 | 10.34.60.1/24 | — | VLAN 60 |
| R1 Gi0/1 | 10.34.70.1/24 | — | Отдельный L3 |

Маска всех трёх сетей: 255.255.255.0.

## Настройка

На SW1 созданы VLAN 50 ENGINEERS и VLAN 60 SERVER, назначены access-порты. SW1 Gi0/1 соединён с R1 Gi0/0 trunk 802.1Q с VLAN 50,60.

R1 маршрутизирует три непосредственно подключённые сети. Гость подключён к физическому Gi0/1 напрямую, не через VLAN. На SRV HTTP включён.

ACL 150 на Gi0/0.50 inbound разрешает TCP 80 из VLAN 50 к SRV, запрещает остальной IP-трафик в VLAN 60. ACL 170 на Gi0/1 inbound запрещает гостям IP-трафик в VLAN 50 и 60. В конце обоих ACL — `permit ip any any`, поэтому другие направления не блокируются.

Конфигурации R1 и SW1 сохранены командой `copy running-config startup-config`.

## Проверки

HTTP проверен в Web Browser по адресу `http://10.34.60.10`. Ping выполнен в Command Prompt; числа в таблице — полученные ответы из четырёх.

| Источник | Назначение | Проверка | До ACL | После ACL |
|---|---|---|---|---|
| ENG1 → ENG2 | 10.34.50.11 | ping | 4/4 | 4/4 |
| ENG2 → ENG1 | 10.34.50.10 | ping | 4/4 | 4/4 |
| ENG1 → SRV | 10.34.60.10 | HTTP | Страница открылась | Страница открылась |
| ENG2 → SRV | 10.34.60.10 | HTTP | Страница открылась | Страница открылась |
| ENG1 → SRV | 10.34.60.10 | ping | 4/4 при повторе | 0/4 |
| ENG2 → SRV | 10.34.60.10 | ping | 4/4 | 0/4 |
| GUEST → шлюз | 10.34.70.1 | ping | 4/4 | 4/4 |
| GUEST → SRV | 10.34.60.10 | ping | 4/4 | 0/4 |
| GUEST → ENG1 | 10.34.50.10 | ping | 4/4 | 0/4 |
| GUEST → ENG2 | 10.34.50.11 | ping | 4/4 | 0/4 |
| GUEST → SRV | 10.34.60.10 | HTTP | Страница открылась | Request Timeout |

Первый ping ENG1 → SRV до ACL дал 3/4, повторный — 4/4. После ACL заблокированные ping вернули Destination host unreachable.

## Скриншоты по порядку

### До ACL

![Trunk](evidence/02-trunk.png)

![VLAN](evidence/03-vlan.png)

![Топология](evidence/04-topology.png)

![ENG1: ping до ACL](evidence/05-before-eng1-ping.png)

![ENG1: HTTP до ACL](evidence/06-before-eng1-http.png)

![ENG2: ping до ACL](evidence/07-before-eng2-ping.png)

![ENG2: HTTP до ACL](evidence/08-before-eng2-http.png)

![GUEST: ping шлюза и SRV до ACL](evidence/09-before-guest-ping-srv-gateway.png)

![GUEST: ping инженеров до ACL](evidence/10-before-guest-ping-eng.png)

![GUEST: HTTP до ACL](evidence/11-before-guest-http.png)

### Настройка ACL

![Интерфейсы R1](evidence/12-acl-ip-interface-brief.png)

![Маршруты R1](evidence/13-ip-route.png)

![ACL инженеров](evidence/14-acl-interface-eng.png)

![ACL гостя](evidence/15-acl-interface-guest.png)

![Правила ACL и сохранение](evidence/16-acl-rules-saved.png)

### После ACL

![ENG1: ping после ACL](evidence/17-after-eng1-ping.png)

![ENG1: HTTP после ACL](evidence/18-after-eng1-http.png)

![ENG2: ping после ACL](evidence/19-after-eng2-ping.png)

![ENG2: HTTP после ACL](evidence/20-after-eng2-http.png)

![GUEST: ping шлюза и SRV после ACL](evidence/21-after-guest-ping-srv-gateway.png)

![GUEST: ping инженеров после ACL](evidence/22-after-guest-ping-eng.png)

![GUEST: HTTP после ACL](evidence/23-after-guest-http.png)

![Счётчики ACL после проверок](evidence/24-after-acl-counters.png)

## Вывод

После настройки ACL я повторил проверки.
ENG1 и ENG2 открывают страницу SRV, ping до SRV не проходит.

Ping между ENG1 и ENG2 проходит.

GUEST пингует свой шлюз. HTTP и ping до SRV, ping до обоих инженеров заблокированы.
