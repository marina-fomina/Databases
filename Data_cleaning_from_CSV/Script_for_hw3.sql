create table "store_catalog_import_raw" (
"source_row_id" varchar(100),
"store_id" varchar(20),
"product_id" varchar(20),
"price" varchar(20),
"availability_status" varchar(20),
"quantity_on_hand" varchar(20),
"quantity_reserved" varchar(20),
"effective_from" varchar(20),
"source_updated_at" varchar(50)
);


-- Общее количество строк
select COUNT (*) from store_catalog_import_raw;

-- количество пустых значений в store_id
select COUNT (*) from store_catalog_import_raw
where store_id is null
				or TRIM(store_id) = '';

-- количество пустых значений в product_id
select COUNT (*) from store_catalog_import_raw
where product_id is null
				or TRIM(product_id) = '';

-- количество пустых значений в price
select COUNT (*) from store_catalog_import_raw
where price is null
				or TRIM(price) = '';

-- количество пустых значений в availability_status
select COUNT (*) from store_catalog_import_raw
where availability_status is null
				or TRIM(availability_status) = '';

-- количество пустых значений в effective_from
select COUNT (*) from store_catalog_import_raw
where effective_from is null
				or TRIM(effective_from) = '';

-- количество пустых значений в source_updated_at
select COUNT (*) from store_catalog_import_raw
where source_updated_at is null
				or TRIM(source_updated_at) = '';

-- все варианты availability_status и количество строк каждого варианта
select availability_status, count(*) as rows_number from store_catalog_import_raw 
group by availability_status;

-- строки, где значение меняется после удаления крайних пробелов
select * from store_catalog_import_raw
where source_row_id <> TRIM(source_row_id) 
		or store_id <> TRIM(store_id) 
		or product_id <> TRIM(product_id) 
		or price <> TRIM(price)
		or availability_status <> TRIM(availability_status)
		or quantity_on_hand <> TRIM(quantity_on_hand)
		or quantity_reserved <> TRIM(quantity_reserved)
		or effective_from <> TRIM(effective_from)
		or source_updated_at <> TRIM(source_updated_at);

-- цены с запятой как десятичным разделителем
select replace(price, '.', ',') as updated_price 
from store_catalog_import_raw;

-- пустые, нулевые и отрицательные цены после преобразования в число
with cleaned_data as (
select nullif(
				replace (replace(trim(price), '"', ''), ',', '.'),
				'')
				::decimal(16, 2) as cleaned_price 
from store_catalog_import_raw)
select * from cleaned_data
where cleaned_price <= 0
	or cleaned_price is null;

-- Удаление крайних пробелов во всех строках
UPDATE store_catalog_import_raw 
SET source_row_id = TRIM(source_row_id),
	store_id = TRIM(store_id),
	product_id = TRIM(product_id),
	price = TRIM(price),
	availability_status = TRIM(availability_status),
	quantity_on_hand = TRIM(quantity_on_hand),
	quantity_reserved = TRIM(quantity_reserved),
	effective_from = TRIM(effective_from),
	source_updated_at = TRIM(source_updated_at)
WHERE source_row_id <> TRIM(source_row_id)
	OR store_id <> TRIM(store_id)
	OR product_id <> TRIM(product_id)
	OR price <> TRIM(price)
	OR availability_status <> TRIM(availability_status)
	OR quantity_on_hand <> TRIM(quantity_on_hand)
	OR quantity_reserved <> TRIM(quantity_reserved)
	OR effective_from <> TRIM(effective_from)
	OR source_updated_at <> TRIM(source_updated_at);

-- Проверочный запрос, чтобы убедиться, что пробелов по краям не осталось
SELECT * FROM store_catalog_import_raw 
WHERE source_row_id <> TRIM(source_row_id)
	OR store_id <> TRIM(store_id)
	OR product_id <> TRIM(product_id)
	OR price <> TRIM(price)
	OR availability_status <> TRIM(availability_status)
	OR quantity_on_hand <> TRIM(quantity_on_hand)
	OR quantity_reserved <> TRIM(quantity_reserved)
	OR effective_from <> TRIM(effective_from)
	OR source_updated_at <> TRIM(source_updated_at);

-- Приведение availability_status к верхнему регистру
UPDATE store_catalog_import_raw 
SET availability_status = UPPER(availability_status)
WHERE availability_status <> UPPER(availability_status);

-- Выборка существующих статусов для проверки
SELECT DISTINCT availability_status
FROM store_catalog_import_raw 
ORDER BY availability_status;

-- Преобразование пустых строк в NULL
UPDATE store_catalog_import_raw
SET store_id = nullif(store_id, ''),
	product_id = nullif(product_id, ''),
	price = nullif(price, ''),
	availability_status = nullif(availability_status, ''),
	quantity_on_hand = nullif(quantity_on_hand, ''),
	quantity_reserved = nullif(quantity_reserved, ''),
	effective_from = nullif(effective_from, ''),
	source_updated_at = nullif(source_updated_at, '')
WHERE store_id = ''
	OR product_id = ''
	OR price = ''
	OR availability_status = ''
	OR quantity_on_hand = ''
	OR quantity_reserved = ''
	OR effective_from = ''
	OR source_updated_at = '';

-- Проверка, что пустых значений не осталось
SELECT * FROM store_catalog_import_raw
WHERE store_id = ''
	OR product_id = ''
	OR price = ''
	OR availability_status = ''
	OR quantity_on_hand = ''
	OR quantity_reserved = ''
	OR effective_from = ''
	OR source_updated_at = '';

-- Преобразование store_id и product_id в типы идентификаторов рабочей таблицы
ALTER TABLE store_catalog_import_raw 
ALTER COLUMN store_id TYPE bigint USING store_id::bigint,
ALTER COLUMN product_id TYPE bigint USING product_id::bigint;

-- Установить десятичный разделитель в price и преобразовать цену в точный числовой тип
ALTER TABLE store_catalog_import_raw 
ALTER COLUMN price TYPE decimal(16, 2)
USING nullif(
		replace (replace(trim(price), '"', ''), ',', '.'),
				'')
				::decimal(16, 2);

-- Преобразовать effective_from и source_updated_at к типам даты и времени
ALTER TABLE store_catalog_import_raw 
ALTER COLUMN effective_from TYPE date USING effective_from::date,
ALTER COLUMN source_updated_at TYPE timestamptz USING source_updated_at::timestamptz;

-- Создаём ENUM для хранения вариантов проблем таблицы store_catalog_import_raw
CREATE TYPE "problem_type_enum" AS ENUM(
				'empty_price',
				'not_positive_price',
				'not_active_status',
				'invalid_date_order',
				'wrong_quantity'
);

-- Добавляем столбец problem_type в таблицу store_catalog_import_raw
ALTER TABLE store_catalog_import_raw 
ADD COLUMN problem_type problem_type_enum;

-- Приведём quantity_on_hand и quantity_reserved к типу integer
ALTER TABLE store_catalog_import_raw 
ALTER COLUMN quantity_on_hand TYPE integer USING quantity_on_hand::integer,
ALTER COLUMN quantity_reserved TYPE integer USING quantity_reserved::integer;


-- Делаем разметку проблем в таблице store_catalog_import_raw
UPDATE store_catalog_import_raw
SET problem_type = CASE
    WHEN price IS NULL 
        THEN 'empty_price'::problem_type_enum
    WHEN price <= 0 
        THEN 'not_positive_price'::problem_type_enum
    WHEN availability_status IS NULL OR availability_status <> 'ACTIVE' 
        THEN 'not_active_status'::problem_type_enum
    WHEN effective_from > source_updated_at OR effective_from IS NULL OR source_updated_at IS NULL 
        THEN 'invalid_date_order'::problem_type_enum
    WHEN quantity_on_hand IS NULL OR quantity_on_hand < 0 
      OR quantity_reserved IS NULL OR quantity_reserved < 0 
      OR quantity_reserved > quantity_on_hand 
        THEN 'wrong_quantity'::problem_type_enum
END
WHERE price IS NULL
   OR price <= 0
   OR availability_status IS NULL OR availability_status <> 'ACTIVE'
   OR effective_from > source_updated_at OR effective_from IS NULL OR source_updated_at IS NULL
   OR quantity_on_hand IS NULL OR quantity_on_hand < 0 
   OR quantity_reserved IS NULL OR quantity_reserved < 0 
   OR quantity_reserved > quantity_on_hand;

SELECT 
    problem_type, 
    COUNT(*) AS rows_count
FROM store_catalog_import_raw
GROUP BY problem_type
ORDER BY rows_count DESC;



--------------------------------------------------------------------------------------------------------------------------------
-- Перед переносом данных в таблицу store_products нужно проверить, что в исходной таблице нет дублей пар (store_id, product_id), 
-- которые являются составным РК в таблице store_products
SELECT store_id, product_id, COUNT(*)
FROM store_catalog_import_raw
WHERE problem_type IS NULL
GROUP BY store_id, product_id
HAVING COUNT(*) > 1;


-- Проверем store_id и product_id на NULL
SELECT *
FROM store_catalog_import_raw
WHERE problem_type IS NULL
  AND (store_id IS NULL OR product_id IS NULL);

-- Среди store_id и product_id есть NULL, поэтому нужно изменить статус этих строк (столбец problem_type)
-- Добавляем новый тип ошибки в ENUM
ALTER TYPE problem_type_enum ADD VALUE IF NOT EXISTS 'nulled_id';

-- Помечаем строки, где store_id или product_id равно NULL
UPDATE store_catalog_import_raw
SET problem_type = 'nulled_id'::problem_type_enum
WHERE problem_type IS NULL
  AND (store_id IS NULL OR product_id IS NULL);


-- Проверяем наличие в таблице store_catalog_import_raw не существующих в таблице stores магазинов
SELECT DISTINCT r.store_id
FROM store_catalog_import_raw r
LEFT JOIN stores s ON s.store_id = r.store_id
WHERE r.problem_type IS NULL AND s.store_id IS NULL;

-- Проверяем наличие в таблице store_catalog_import_raw не существующих в таблице products товаров
SELECT DISTINCT r.product_id
FROM store_catalog_import_raw r
LEFT JOIN products p ON p.product_id = r.product_id
WHERE r.problem_type IS NULL AND p.product_id IS NULL;


-- Перенос данных из таблицы store_catalog_import_raw в таблицу store_products
INSERT INTO store_products (
    store_id,
    product_id,
    current_price,
    is_available,
    updated_at
)
SELECT 
    store_id,
    product_id,
    price AS current_price,
    (availability_status = 'ACTIVE') AS is_available,
    source_updated_at::TIMESTAMPTZ(0) AS updated_at
FROM store_catalog_import_raw
WHERE problem_type IS NULL;

--------------------------------------------------------------------------------------------------
-- Проверка
-- Количество строк, подходящих для переноса (222). Все были успешно импортированы
SELECT count (*) FROM store_catalog_import_raw WHERE problem_type IS NULL;

-- В целевой таблице до переноса было 5160 строк. После переноса их стало 5382 = 5160 + 222
SELECT count (*) FROM store_products;

-- Количество строк, пропущенных при переносе 
SELECT count (*) FROM store_catalog_import_raw WHERE problem_type IS NOT NULL;

-- Список отклонённых строк с problem_type
SELECT * FROM store_catalog_import_raw WHERE problem_type IS NOT NULL;

-- Количество позиций по каждой store_id среди успешно подготовленных строк,
-- минимальная, максимальная и средняя цена по каждой store_id
SELECT  store_id, 
		count (*) AS count,
		MIN(price) AS min_price,
		MAX(price) AS max_price,
		ROUND(AVG(price), 2) AS avg_price
		FROM store_catalog_import_raw 
WHERE problem_type IS NULL 
GROUP BY store_id
ORDER BY store_id ASC;


