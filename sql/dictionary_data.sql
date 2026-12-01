INSERT INTO Breed (Name)
VALUES
('Голштинская'),
('Айрширская'),
('Джерсейская'),
('Герефордская'),
--('Швицкая'),
('Красная степная'),
('Симментальская'),
('Костромская'),
--('Лебединская'),
('Рязанская'),
--('Тагильская'),
('Уральская'),
('Черно-пестрая');

INSERT INTO Day_Times (Day_time)
VALUES
('Утро'),
('Первая половина дня'),
('Вторая половина дня'),
('Вечер'),
('поздний вечер');

INSERT INTO Season (Time_of_year)
VALUES
('Зима'),
('Весна'),
('Лето'),
('Осень');

INSERT INTO Lactation_Phase (Name)
VALUES
('Новотельный период'),
('Середина лактации'),
('Заключительная фаза'),
('Ранний сухостой'),
('Поздний сухостой');

INSERT INTO Feed_Type (Name) VALUES
('Сено'),
('Сенаж'),
('Солома'),
('Силос'),
('Корнеплоды'),
('Зерно'),
('Комбикорм'),
('Отруби'),
('Жмых'),
('Шрот'),
('Патока'),
('Премикс'),
('Соль'),
('Мел'),
('Мясокостная мука'),
('Зеленая масса'),
('ОАК');

INSERT INTO Livestock_specialist (Surname, First_name, Patronymic, Service_length, Phone_number, Email)
VALUES
('Иванов', 'Алексей', 'Петрович', 12.5, '+79031234567', 'ivanov@example.com'),
('Смирнова', 'Екатерина', 'Андреевна', 7.3, '+79169876543', 'smirnova@example.com'),
('Кузнецов', 'Дмитрий', 'Николаевич', 4.5, '+79251112233', 'kuznetsov@example.com'),
('Попова', 'Ольга', 'Сергеевна', 15.0, '+79054445566', 'popova@example.com'),
('Васильев', 'Михаил', 'Игоревич', 2.1, '+79117778899', 'vasiliev@example.com'),
('Соколова', 'Мария', 'Владимировна', 9.8, '+79852223344', 'sokolova@example.com'),
('Новиков', 'Артем', 'Александрович', 5.0, '+79635556677', 'novikov@example.com'),
('Федорова', 'Елена', 'Михайловна', 11.2, '+79098889900', 'fedorova@example.com');

INSERT INTO Cow_lactation_diet_count (id_Cow, Lactation_count, Diet_count)
SELECT Cow.id_Cow, 
    COUNT(DISTINCT Lactation.id_Lactation), 
    COUNT(DISTINCT Diet.id_Diet)
FROM Cow 
LEFT JOIN Lactation ON Lactation.id_Cow = Cow.id_Cow
LEFT JOIN Nutrition ON Nutrition.id_Cow = Cow.id_Cow
LEFT JOIN Feeding_plan ON Feeding_plan.id_Feeding_plan = Nutrition.id_Feeding_plan
LEFT JOIN Diet ON Diet.id_Diet = Feeding_plan.id_Diet
GROUP BY Cow.id_Cow;
