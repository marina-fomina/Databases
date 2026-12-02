-     - one TO one
-<    - one TO many
>-    - many TO one
>-<   - many TO many
-0    - one TO zero or one
0-    - zero or one TO one
0-0   - zero or one TO zero or one
-0<   - one TO zero or many
>0-   - zero or many TO one

// 16.11.2026

Store
---
store_id PK int
store_name varchar
store_address varchar

Store_catalog
---
catalog_id PK int
store_id int UNIQUE FK - Store.store_id

Product
---
product_id PK int
product_name varchar
category_id int FK >- Category.category_id

Category
---
category_id PK int
category_name varchar

Customer
---
customer_id PK int
first_name varchar
last_name varchar
customer_address_id int

Customer_Address
---
id PK int
customer_id int FK >- Customer.customer_id
address_id int FK >- Address.address_id

Address
---
address_id PK int
city varchar
street varchar
house_number int
flat_number int

Order
---
order_id PK int
customer_id int FK >- Customer.customer_id
store_id int FK >- Store.store_id
order_date date

Order_items
---
id PK int
order_id int FK >- Order.order_id
product_id int FK >- Product.product_id
quantity int
price numeric

Catalog_items
---
id PK int
catalog_id int FK >- Store_catalog.catalog_id
product_id int FK >- Product.product_id
quantity int
price numeric

// 17.11.2026

Store
---
store_id PK int
store_name varchar
store_address varchar

Store_catalog
---
catalog_id PK int
store_id int UNIQUE FK - Store.store_id

Product
---
product_id PK int
product_name varchar
category_id int FK >- Category.category_id

Category
---
category_id PK int
category_name varchar

Customer
---
customer_id PK int
first_name varchar
last_name varchar

Customer_Address
---
id PK int
customer_id int FK >- Customer.customer_id
address_id int FK >- Address.address_id

Address
---
address_id PK int
city varchar
street varchar
house_number int
flat_number int

Orders
---
order_id PK int
customer_id int FK >- Customer.customer_id
store_id int FK >- Store.store_id
order_date date

Order_items
---
id PK int
order_id int FK >- Orders.order_id
product_id int FK >- Product.product_id
quantity int
price numeric

Catalog_items
---
id PK int
catalog_id int FK >- Store_catalog.catalog_id
product_id int FK >- Product.product_id
quantity int
price numeric

Payment
---
payment_id PK int
order_id int UNIQUE FK - Orders.order_id
payment_amount int
payment_date date
payment_status int FK >- Payment_status.id

Payment_status
---
id PK int
status_description varchar

Delivery
---
delivery_id PK int
order_id int UNIQUE FK - Orders.order_id
address_id int FK >- Address.address_id
courier_id int FK >- Courier.courier_id

Courier
---
courier_id PK int
first_name varchar
last_name varchar
phone_number varchar

// 25.11.2026
Таблица соответствия таблиц из моего ДЗ1 и dz02_level1

1. Store -         Stores
2. Store_catalog - нет
3. Catalog_items - Store_products
4. Product -       Products
5. Category -      Product_categories
6. Orders -        Orders
7. Order_items -   Order_items
8. Customer -      Customers
9. Customer_Address - Customer_Addresses
10. Address -      Addresses
11. Payment -      Payments
12. Payment_status - нет
13. Delivery -     Deliveries
14. Courier -      Couriers