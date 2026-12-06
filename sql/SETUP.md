# SETUP — як підняти середовище

## 1. Підняти базу
​```bash
docker compose up -d
​```

## 2. Перевірити, що база піднялась
​```bash
docker compose exec db psql -U postgres -d mfa_booking -c "SELECT count(*) FROM booking;"
​```

## 3. Запустити решту сценаріїв вручну
Ці файли не накочуються автоматично:
​```bash
docker compose exec db psql -U postgres -d mfa_booking -f /sql/05_transaction.sql
docker compose exec db psql -U postgres -d mfa_booking -f /sql/06_concurrency.sql
docker compose exec db psql -U postgres -d mfa_booking -f /sql/09_demo_integrity.sql
​```

## 4. Зупинити
​```bash
docker compose down
​```
Свіжа база з нуля: `docker compose down -v && docker compose up -d`

## Підключення (SQLTools)
host `localhost`, port `5432`, db `mfa_booking`, user `postgres`, pass `postgres`