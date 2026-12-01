-- ФУНКЦИЯ

CREATE OR REPLACE FUNCTION return_surname_initials(Surname VARCHAR(80), First_name VARCHAR(70), Patronymic VARCHAR(80))
RETURNS VARCHAR(85) AS $$
BEGIN
    IF Patronymic IS NULL THEN
        RETURN CONCAT(Surname, ' ', UPPER(SUBSTRING(First_name, 1, 1)), '.');
    ELSE
        RETURN CONCAT(Surname, ' ',
            UPPER(SUBSTRING(First_name, 1, 1)), '.', UPPER(SUBSTRING(Patronymic, 1, 1)), '.');
    END IF;
END;
$$ LANGUAGE plpgsql;

-- проверка
SELECT
    id_Livestock_specialist,
    Surname,
    First_name,
    Patronymic,
    return_surname_initials(Surname, First_name, Patronymic) as full_name
FROM Livestock_specialist;


-- ПРОЦЕДУРА
-- используются таблицы корова питание лактация
-- проверка существования породы, фазы лактации, плана питания
-- алгоритм есть ли такая корова
-- проверка есть ли такая лактация 
-- проверка есть ли такое питание

-- ПРОЦЕДУРА

CREATE OR REPLACE PROCEDURE add_cow_related_data(p_weight INTEGER, p_age INTEGER, p_id_breed INTEGER, p_ear_tag_number VARCHAR(30),
    p_number INTEGER, p_start DATE, p_end DATE, p_id_lactation_phase INTEGER,
    p_id_feeding_plan INTEGER)
LANGUAGE plpgsql
AS $$
DECLARE
    v_id_cow INTEGER;
    v_id_lactation INTEGER;
    v_id_nutrition INTEGER;

    v_weight_db INTEGER;
    v_age_db INTEGER;
    v_id_breed_db INTEGER;

    v_number_db INTEGER;
    v_id_lactation_phase_db INTEGER;

    v_cow_action TEXT;
    v_lactation_action TEXT;
    v_nutrition_action TEXT;

BEGIN
    -- Проверка и добавление коровы
    SELECT id_cow, weight, age, id_breed
    INTO v_id_cow, v_weight_db, v_age_db, v_id_breed_db
    FROM Cow WHERE ear_tag_number = p_ear_tag_number; -- поиск коровы по переданному номеру ушной бирки

    IF v_id_cow IS NULL THEN -- если коровы с такой биркой нет, то создаем корову 
        INSERT INTO Cow (ear_tag_number, weight, age, id_breed)
        VALUES (p_ear_tag_number, p_weight, p_age, p_id_breed) 
        RETURNING id_cow INTO v_id_cow;
        v_cow_action := 'Создана новая корова';

    ELSE 
        IF v_weight_db IS DISTINCT FROM p_weight -- если корова с такой биркой есть, то проверяем что все переданные атрибуты коровы совпадают с найденной коровой 
           OR v_age_db IS DISTINCT FROM p_age
           OR v_id_breed_db IS DISTINCT FROM p_id_breed THEN
            RAISE EXCEPTION 'Атрибуты коровы с номером бирки % не совпадают с переданными данными', p_ear_tag_number; -- если атрибуты не совпадают ошибка 
        END IF;
        v_cow_action := 'Найдена существующая корова'; -- атрибуты совпадают корова найдена 
    END IF;

    -- Проверка и добавление лактации
    SELECT id_lactation, number, id_lactation_phase
    INTO v_id_lactation, v_number_db, v_id_lactation_phase_db
    FROM Lactation WHERE id_cow = v_id_cow AND start_date = p_start AND end_date = p_end;

    IF v_id_lactation IS NULL THEN
        INSERT INTO Lactation (number, start_date, end_date, id_cow, id_lactation_phase)
        VALUES (p_number, p_start, p_end, v_id_cow, p_id_lactation_phase)
        RETURNING id_lactation INTO v_id_lactation;
        v_lactation_action := 'Добавлена новая лактация';

    ELSE
        IF v_number_db IS DISTINCT FROM p_number
        OR v_id_lactation_phase_db IS DISTINCT FROM p_id_lactation_phase THEN
            RAISE EXCEPTION 'Лактация с указанными датами уже существует, но её атрибуты отличаются';
        END IF;
        v_lactation_action := 'Лактация уже существует';
    END IF;

    -- Проверка и добавление питания
    SELECT id_nutrition INTO v_id_nutrition
    FROM Nutrition WHERE id_cow = v_id_cow AND id_feeding_plan = p_id_feeding_plan;

    IF v_id_nutrition IS NULL THEN
        INSERT INTO Nutrition (id_cow, id_feeding_plan)
        VALUES (v_id_cow, p_id_feeding_plan)
        RETURNING id_nutrition INTO v_id_nutrition;
        v_nutrition_action := 'Добавлена новая запись питания';

    ELSE
        v_nutrition_action := 'Запись питания уже существует';

    END IF;
    -- Вывод результатов
    RAISE NOTICE 'Процедура успешно выполнена!';
    RAISE NOTICE 'ID коровы: %. %', v_id_cow, v_cow_action;
    RAISE NOTICE 'ID лактации: %. %', v_id_lactation, v_lactation_action;
    RAISE NOTICE 'ID питания: %. %', v_id_nutrition, v_nutrition_action;
END;
$$;

--
-- добавление всех записей 
--
BEGIN;
-- Проверка исходного состояния
SELECT * FROM Cow_lactation_diet_count
WHERE id_cow = (
    SELECT id_cow FROM Cow
    WHERE ear_tag_number = 'TAGTEST20261124'
);
-- Создание коровы, лактации и питания
CALL add_cow_related_data(
    999, 99, 1, 'TAGTEST20261124',
    1, '2025-01-10', '2025-02-10', 1, 1
);
-- Проверка обновления счётчиков
SELECT * FROM Cow_lactation_diet_count
WHERE id_cow = (
    SELECT id_cow FROM Cow
    WHERE ear_tag_number = 'TAGTEST20261124'
);
ROLLBACK;

--
-- 1. добавление 3 записей
-- 2. 3 существующие записи
--
BEGIN;
-- Проверка исходного состояния
SELECT * FROM Cow_lactation_diet_count
WHERE id_cow = (
    SELECT id_cow FROM Cow
    WHERE ear_tag_number = 'TAGTEST20261124'
);
CALL add_cow_related_data(
    999, 99, 1, 'TAGTEST20261124',
    1, '2025-01-10', '2025-02-10', 1, 1
);
CALL add_cow_related_data(
    999, 99, 1, 'TAGTEST20261124',
    1, '2025-01-10', '2025-02-10', 1, 1
);
-- Проверка счётчиков
SELECT * FROM Cow_lactation_diet_count
WHERE id_cow = (
    SELECT id_cow FROM Cow
    WHERE ear_tag_number = 'TAGTEST20261124'
);
ROLLBACK;

--
-- 1. добавление 3 записей
-- 2. добавление числа лактаций
--
BEGIN;
-- Проверка счётчиков
SELECT * FROM Cow_lactation_diet_count
WHERE id_cow = (
    SELECT id_cow FROM Cow
    WHERE ear_tag_number = 'TAGTEST20261124'
);
-- Создаём исходные записи
CALL add_cow_related_data(
    999, 99, 1, 'TAGTEST20261124',
    1, '2025-01-10', '2025-02-10', 1, 1
);
-- Повторный вызов с новыми датами лактации
CALL add_cow_related_data(
    999, 99, 1, 'TAGTEST20261124',
    2, '2025-03-10', '2025-04-10', 2, 1
);
-- Проверка счётчиков
SELECT * FROM Cow_lactation_diet_count
WHERE id_cow = (
    SELECT id_cow FROM Cow
    WHERE ear_tag_number = 'TAGTEST20261124'
);
ROLLBACK;


--
-- увеличение числа рационов
--
BEGIN;
SELECT id_feeding_plan, id_diet
FROM Feeding_plan
WHERE id_diet <> (
    SELECT id_diet
    FROM Feeding_plan
    WHERE id_feeding_plan = 1
)
ORDER BY id_feeding_plan
LIMIT 1;

-- Проверка счётчиков
SELECT * FROM Cow_lactation_diet_count
WHERE id_cow = (
    SELECT id_cow FROM Cow
    WHERE ear_tag_number = 'TAGTEST20261124'
);
-- Создаём исходные записи
CALL add_cow_related_data(
    999, 99, 1, 'TAGTEST20261124',
    1, '2025-01-10', '2025-02-10', 1, 1
);
-- Добавляем питание по другому плану кормления
CALL add_cow_related_data(
    999, 99, 1, 'TAGTEST20261124',
    1, '2025-01-10', '2025-02-10', 1, 15
);
-- Проверка счётчиков
SELECT * FROM Cow_lactation_diet_count
WHERE id_cow = (
    SELECT id_cow FROM Cow
    WHERE ear_tag_number = 'TAGTEST20261124'
);
ROLLBACK;

--
-- новая лактация и новое питание
--
BEGIN;
-- Проверка счётчиков
SELECT * FROM Cow_lactation_diet_count
WHERE id_cow = (
    SELECT id_cow FROM Cow
    WHERE ear_tag_number = 'TAGTEST20261124'
);
-- Создаём исходные записи
CALL add_cow_related_data(
    999, 99, 1, 'TAGTEST20261124',
    1, '2025-01-10', '2025-02-10', 1, 1
);
-- Добавляем новую лактацию и новое питание
CALL add_cow_related_data(
    999, 99, 1, 'TAGTEST20261124',
    2, '2025-03-10', '2025-04-10', 2, 15
);
-- Проверка счётчиков
SELECT * FROM Cow_lactation_diet_count
WHERE id_cow = (
    SELECT id_cow FROM Cow
    WHERE ear_tag_number = 'TAGTEST20261124'
);
ROLLBACK;