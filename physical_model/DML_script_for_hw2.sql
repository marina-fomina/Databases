-- DML script

-- Создаём клиента
insert into customers (full_name, email, phone, is_active, created_at)
values ('Семёнов Павел Андреевич', 'semenov@example.ru', '89112223344', true, '2026-12-01 12:00:00+05');

-- Создаём адрес
insert into addresses (label, city, street, house, apartment, postal_code, location, is_default, is_active, created_at)
values ('метка адреса', 'Москва', 'Сиреневая', '55', '147', '123654', '(54.382068, 38.786272)', false, true, '2026-12-01 12:15:00+05');

-- Связываем клиента и адрес
insert into customer_addresses (customer_id, address_id)
values (1, 1);

-- Создаём магазин
insert into stores (store_code, name, address_text, location, time_zone, opened_at, closed_at, is_active, created_at)
values ('msk5639', 'Ромашка', 'г. Москва, ул. Рижская, д. 12/2', '(56.036412, 35.501366)', 'UTC+3', '09:00:00', '19:00:00', true, '2026-12-01 12:15:00+05');

-- Создаём категорию товаров
insert into product_categories (parent_category_id, name, is_active)
values (1, 'Электроника', default);

-- Создаём товар
insert into products (category_id, sku, name, attributes_json, is_active, created_at)
values (1, 'MW-SAM-23L-BLK-GRL', 'Микроволновая печь Samsung', '{"brand": "Samsung", "volume": "23 L", "colour": "black", "type": "with grill"}', 
default, now());

-- Записываем товар в каталог магазина
-- Запрос вернёт ошибку из-за отрицательной цены
insert into store_products (store_id, product_id, current_price, is_available, updated_at)
values (1, 1, -8200.00, true, now());
-- Корректный запрос
insert into store_products (store_id, product_id, current_price, is_available, updated_at)
values (1, 1, 8200.00, true, now());

-- Создаём заказ. Получим ошибку, т.к. при создании таблиц было неверно указано направление связи "один к одному" между таблицами orders и payments 
-- и между таблицами orders и deliveries
insert into orders (order_number, customer_id, store_id, delivery_address_id, delivery_address_text, delivery_location, current_status, subtotal_amount, 
discount_amount, delivery_fee, total_amount, created_at, updated_at)
values ('msk1', 1, 1, 1, 'ул. Сиреневая, д. 55, кв. 147', '(54.382068, 38.786272)', default, 8200.00, 0, 100.00, 8300.00, now(), now());

-- Исправляем ошибку со связью между таблицами orders и payments 
ALTER TABLE "payments" ADD FOREIGN KEY ("order_id") REFERENCES "orders" ("order_id") ON DELETE RESTRICT ON UPDATE NO ACTION DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "orders" DROP CONSTRAINT orders_order_id_fkey;

-- Исправляем ошибку со связью между таблицами orders и deliveries
ALTER TABLE "deliveries" ADD FOREIGN KEY ("order_id") REFERENCES "orders" ("order_id") ON DELETE RESTRICT ON UPDATE NO ACTION DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "orders" DROP CONSTRAINT orders_order_id_fkey1;

-- Повторяем запрос по созданию заказа: строки 38-40. Теперь успешно.

-- Создаём платёж. Запрос вернёт ошибку из-за указания значения current_status не из списка разрешённых
insert into payments (order_id, amount, payment_method, current_status, created_at, paid_at)
values (6, 8300.00, 'card', 'mistake', now() - interval '3 minutes', now());

-- Создаём платёж без ошибок
insert into payments (order_id, amount, payment_method, current_status, created_at, paid_at)
values (6, 8300.00, 'card', 'pending', now() - interval '3 minutes', now());

-- Создаём доставку. Запрос вернёт ошибку, т.к. current_courier_id не может быть NULL
insert into deliveries (order_id, current_courier_id, current_status, assigned_at, picked_up_at, delivered_at, created_at)
values (6, null, 'pending', now(), now(), now(), now());

-- Создаём курьера
insert into couriers (courier_code, full_name, phone, current_status, is_active, created_at)
values ('cm852', 'Петров Иван', '89216665544', 'available', default, now());

-- Создаём доставку без ошибок
insert into deliveries (order_id, current_courier_id, current_status, assigned_at, picked_up_at, delivered_at, created_at)
values (6, 1, 'pending', now() + interval '5 minutes', now() + interval '10 minutes', now() + interval '45 minutes', now());
