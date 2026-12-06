# SETUP — як підняти середовище

Потрібен лише **Docker**.

1. Підняти базу:
```bash
docker compose up -d
```
Усе накотиться само: схема, правила, дані.

2. Перевірити:
```bash
docker compose exec db psql -U postgres -d mfa_booking -c 
```

3. Зупинити:
```bash
docker compose down
```

Свіжа база з нуля: `docker compose down && docker compose up -d`.

Підключення (SQLTools / pgAdmin): host `localhost`, port `5432`, db `mfa_booking`, user `postgres`, pass `postgres`.