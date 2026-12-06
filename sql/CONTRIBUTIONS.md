# Внесок учасників — MFA-booking

## Остап Якименко — цілісність даних, seed, reschedule, збірка
- Правила цілісності (тригери): `03_rules.sql` — `trg_capacity`, `trg_limit`, `trg_11daysrule`.
- Демо: `90_demo_integrity.sql`.
- Синтетичні дані: `02_seed.sql` (довідники + дані).
- Reschedule: `08_reschedule.sql` (транзакція, звʼязок старе↔нове).
- Збірка: `docker-compose.yml`, `README.md`, `SETUP.md`.
- AI-disclosure

## Ігор Кучер — реляційна модель / схема
- Схема БД: `01_schema.sql` — таблиці, обмеження (CHECK/UNIQUE/FK), DBML.

## Любомир Ферій — запити та індекси
- Бізнес-запити: `04_queries.sql`.
- Індекси (before/after): `07_indexes.sql`.

## Давід Тепаніан — транзакції та конкурентність
- Транзакція: `05_transaction.sql`.
- Конкурентний доступ: `06_concurrency.sql`.