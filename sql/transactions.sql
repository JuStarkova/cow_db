BEGIN;
SET TRANSACTION ISOLATION LEVEL REPEATABLE READ;
SELECT COUNT(*) FROM Cow;
-- тут выполнение второй транзакции
SELECT COUNT(*) FROM Cow;
--COMMIT;

-- вторая транзакция
Begin;
SET TRANSACTION ISOLATION REPEATABLE READ;
delete from Cow where id_Cow = 2067;
commit;