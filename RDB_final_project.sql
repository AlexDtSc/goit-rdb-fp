/*
Опис фінального проєкту
1. Завантажте дані:

Створіть схему pandemic у базі даних за допомогою SQL-команди.
Оберіть її як схему за замовчуванням за допомогою SQL-команди.
*/
CREATE SCHEMA pandemic;
USE pandemic;

/*
Імпортуйте дані за допомогою Import wizard так, як ви вже робили це у темі 3.
Продивіться дані, щоб бути у контексті.
*/

SELECT * FROM infectious_cases;

-- 💡 Як бачите, атрибути Entity та Code постійно повторюються. 
-- Позбудьтеся цього за допомогою нормалізації даних.

/*
2. Нормалізуйте таблицю infectious_cases до 3ї нормальної форми. 
Збережіть у цій же схемі дві таблиці з нормалізованими даними.

Виконайте запит SELECT COUNT(*) FROM infectious_cases , 
щоб ментор міг зрозуміти, скільки записів ви завантажили у базу даних із файла.
*/

SELECT COUNT(*) FROM infectious_cases;

-- створюємо таблицю-довідник 'entity_code'  для унікальних комбінацій Entity та Code 
-- з таблиці 'infectious_cases'

CREATE TABLE entity_code (
	id INT PRIMARY KEY AUTO_INCREMENT NOT NULL,
    Entity VARCHAR(50),
    Code   VARCHAR(50)
);

INSERT INTO entity_code (Entity, Code)
SELECT distinct Entity, Code FROM infectious_cases;

-- нормалізуємо таблицю 'infectious_cases',створивши на її основі таблицю 'normalized_infectious_cases'

CREATE TABLE normalized_infectious_cases (
    id INT AUTO_INCREMENT PRIMARY KEY,
    entity_id INT NOT NULL,
    Year INT,
    Number_yaws DOUBLE,
    polio_cases DOUBLE,
    cases_guinea_worm DOUBLE,
    Number_rabies DOUBLE,
    Number_malaria DOUBLE,
    Number_hiv DOUBLE,
    Number_tuberculosis DOUBLE,
    Number_smallpox DOUBLE,
    Number_cholera_cases DOUBLE,
       -- Створюємо зв'язок (Foreign Key) з Нашим довідником 
    FOREIGN KEY (entity_id) REFERENCES entity_code(id)
);

-- переносимо дані з таблиці 'infectious_cases' в таблицю 'normalized_infectious_cases'

/*Примітка:
У нашій оригінальній таблиці infectious_cases (яку ми імпортували з файлу) є порожні клітинки. 
Під час імпорту Workbench зберіг їх не як справжній SQL NULL (відсутність даних), 
а як порожній текстовий рядок ''.
Коли ми зараз намагаємося записати цей порожній текст '' у нашу нову таблицю 
в колонку Number_yaws (яка має тип DOUBLE або FLOAT), 
MySQL не розуміє, як перетворити текст на число, 
і видає помилку "Data truncated" (дані обрізано/спотворено).

Як це виправити:
Нам потрібно сказати MySQL: "Якщо бачиш порожній рядок '', 
перетворюй його на справжній NULL". Для цього ідеально підходить функція NULLIF().

Нам потрібно обгорнути кожну колонку з хворобою у функцію NULLIF(назва_колонки, '').
*/

INSERT INTO normalized_infectious_cases(
    entity_id,
    Year,
    Number_yaws,
    polio_cases ,
    cases_guinea_worm ,
    Number_rabies ,
    Number_malaria ,
    Number_hiv ,
    Number_tuberculosis ,
    Number_smallpox ,
    Number_cholera_cases)
SELECT 
	e.id, -- беремо ID з нашого нового довідника
    NULLIF(ic.Year, ''),
    NULLIF(ic.Number_yaws,''),
    NULLIF(ic.polio_cases, ''),
    NULLIF(ic.cases_guinea_worm,''),
    NULLIF(ic.Number_rabies, ''),
    NULLIF(ic.Number_malaria, ''),
    NULLIF(ic.Number_hiv, ''),
    NULLIF(ic.Number_tuberculosis, ''),
    NULLIF(ic.Number_smallpox, ''),
    NULLIF(ic.Number_cholera_cases, '')
FROM infectious_cases as ic
JOIN entity_code as e
ON ic.Entity = e.Entity AND ic.Code = e.Code; -- з'єднуємо стару таблицю з довідником

-- перевіримо як дані перенеслися з таблиці 'infectious_cases' в 'normalized_infectious_cases',
-- порівнявши значення таблиць між собою

SELECT * FROM infectious_cases;
SELECT * FROM normalized_infectious_cases;

SELECT COUNT(*) FROM infectious_cases;
SELECT COUNT(*) FROM normalized_infectious_cases;

/*
3. Проаналізуйте дані:

Для кожної унікальної комбінації Entity та Code або їх id 
порахуйте середнє, мінімальне, максимальне значення та суму для атрибута Number_rabies.

💡 Врахуйте, що атрибут Number_rabies може містити порожні значення ‘’ — 
вам попередньо необхідно їх відфільтрувати.

Результат відсортуйте за порахованим середнім значенням у порядку спадання.
Оберіть тільки 10 рядків для виведення на екран.
*/
SELECT 
	nic.entity_id, e.Entity, e.Code,
	AVG(Number_rabies), MIN(Number_rabies), MAX(Number_rabies), SUM(Number_rabies)
FROM normalized_infectious_cases as nic
JOIN entity_code e
ON nic.entity_id = e.id 
WHERE Number_rabies IS NOT NULL
GROUP BY nic.entity_id, e.Entity, e.Code
ORDER BY AVG(Number_rabies) DESC
LIMIT 10;

/*
4. Побудуйте колонку різниці в роках.
Для оригінальної або нормованої таблиці для колонки Year 
побудуйте з використанням вбудованих SQL-функцій:
4.1. атрибут, що створює дату першого січня відповідного року,
💡 Наприклад, якщо атрибут містить значення ’1996’, то значення нового атрибута має бути ‘1996-01-01’.
4.2. атрибут, що дорівнює поточній даті,
4.3. атрибут, що дорівнює різниці в роках двох вищезгаданих колонок.
💡 Перераховувати всі інші атрибути, такі як Number_malaria, не потрібно.
👉🏼 Для пошуку необхідних вбудованих функцій вам може знадобитися матеріал до теми 7.
*/

SELECT 
	MAKEDATE(nic.Year, 1) as jan_1st_date, 
    CURDATE() as current_date_now, 
    TIMESTAMPDIFF(YEAR, MAKEDATE(nic.Year, 1), CURDATE() ) AS year_diff
FROM normalized_infectious_cases as nic;

/*
5. Побудуйте власну функцію.

Створіть і використайте функцію, що будує такий же атрибут, 
як і в попередньому завданні: функція має приймати на вхід значення року, 
а повертати різницю в роках між поточною датою та датою, 
створеною з атрибута року (1996 рік → ‘1996-01-01’).

*/

DROP FUNCTION IF EXISTS Diff_Year;

DELIMITER //

CREATE FUNCTION Diff_Year(input_year INT)
RETURNS INT
DETERMINISTIC
NO SQL
BEGIN
	DECLARE result INT;
    SET result = TIMESTAMPDIFF(YEAR, MAKEDATE(input_year, 1), CURDATE() );
    RETURN result;
END //

DELIMITER ;

SELECT nic.YEAR as year_date, CURDATE() as cur_date, Diff_Year(nic.YEAR) as year_diff
FROM normalized_infectious_cases nic;

/*
💡 Якщо ви не виконали попереднє завдання, 
то можете побудувати іншу функцію — функцію, що рахує кількість захворювань за певний період. 
Для цього треба поділити кількість захворювань на рік на певне число: 
12 — для отримання середньої кількості захворювань на місяць, 4 — на квартал або 2 — на півріччя. 
Таким чином, функція буде приймати два параметри: кількість захворювань на рік та довільний дільник. 
Ви також маєте використати її — запустити на даних. 

Оскільки не всі рядки містять число захворювань, вам необхідно буде відсіяти ті, 
що не мають чисельного значення (≠ ‘’).
*/

DROP FUNCTION IF EXISTS QuantityPerPeriod;

DELIMITER //

CREATE FUNCTION QuantityPerPeriod (quantity double, divisor INT)
RETURNS double
DETERMINISTIC
NO SQL
BEGIN
	DECLARE result double;
    SET result = quantity / divisor;
    RETURN result;
END //

DELIMITER ;

SELECT 
	nic.id, nic.entity_id, nic.Year, 
    nic.Number_rabies, 
    QuantityPerPeriod(nic.Number_rabies, 12) as quantity_per_month,
    QuantityPerPeriod(nic.Number_rabies, 4) as quantity_per_quarter,
    QuantityPerPeriod(nic.Number_rabies, 2) as quantity_per_half_year
FROM normalized_infectious_cases nic
WHERE nic.Number_rabies IS NOT NULL;

