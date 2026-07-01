# Remote Assistant

Небольшой batch-запускатель для быстрого подключения через Windows Remote Assistance (`msra.exe /offerra`).

## Использование

1. Скопируйте `RemoteAssistant.clients.example.csv` в `RemoteAssistant.clients.csv`.
2. Заполните `RemoteAssistant.clients.csv` своими клиентами.
3. Запустите `Remote Assistant.bat`.

Формат CSV:

```csv
number;computer;ip;person
1;PC-NAME;192.168.1.10;Иванов Иван
```

`RemoteAssistant.clients.csv` добавлен в `.gitignore`, чтобы реальные IP-адреса и ФИО не попадали в репозиторий.

## Команды

- `R` — повторить последнее подключение.
- `P` — проверить доступность клиента через `ping`.
- `E` — открыть CSV в Блокноте.
- `L` — перечитать CSV.
- `0` — выйти.
