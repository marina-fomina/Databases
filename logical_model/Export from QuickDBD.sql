-- Exported from QuickDBD: https://www.quickdatabasediagrams.com/
-- NOTE! If you have used non-SQL datatypes in your design, you will have to change these here.


CREATE TABLE "Store" (
    "store_id" int   NOT NULL,
    "store_name" varchar   NOT NULL,
    "store_address" varchar   NOT NULL,
    CONSTRAINT "pk_Store" PRIMARY KEY (
        "store_id"
     )
);

CREATE TABLE "Store_catalog" (
    "catalog_id" int   NOT NULL,
    "store_id" int   NOT NULL,
    CONSTRAINT "pk_Store_catalog" PRIMARY KEY (
        "catalog_id"
     ),
    CONSTRAINT "uc_Store_catalog_store_id" UNIQUE (
        "store_id"
    )
);

CREATE TABLE "Product" (
    "product_id" int   NOT NULL,
    "product_name" varchar   NOT NULL,
    "category_id" int   NOT NULL,
    CONSTRAINT "pk_Product" PRIMARY KEY (
        "product_id"
     )
);

CREATE TABLE "Category" (
    "category_id" int   NOT NULL,
    "category_name" varchar   NOT NULL,
    CONSTRAINT "pk_Category" PRIMARY KEY (
        "category_id"
     )
);

CREATE TABLE "Customer" (
    "customer_id" int   NOT NULL,
    "first_name" varchar   NOT NULL,
    "last_name" varchar   NOT NULL,
    CONSTRAINT "pk_Customer" PRIMARY KEY (
        "customer_id"
     )
);

CREATE TABLE "Customer_Address" (
    "id" int   NOT NULL,
    "customer_id" int   NOT NULL,
    "address_id" int   NOT NULL,
    CONSTRAINT "pk_Customer_Address" PRIMARY KEY (
        "id"
     )
);

CREATE TABLE "Address" (
    "address_id" int   NOT NULL,
    "city" varchar   NOT NULL,
    "street" varchar   NOT NULL,
    "house_number" int   NOT NULL,
    "flat_number" int   NOT NULL,
    CONSTRAINT "pk_Address" PRIMARY KEY (
        "address_id"
     )
);

CREATE TABLE "Orders" (
    "order_id" int   NOT NULL,
    "customer_id" int   NOT NULL,
    "store_id" int   NOT NULL,
    "order_date" date   NOT NULL,
    CONSTRAINT "pk_Orders" PRIMARY KEY (
        "order_id"
     )
);

CREATE TABLE "Order_items" (
    "id" int   NOT NULL,
    "order_id" int   NOT NULL,
    "product_id" int   NOT NULL,
    "quantity" int   NOT NULL,
    "price" numeric   NOT NULL,
    CONSTRAINT "pk_Order_items" PRIMARY KEY (
        "id"
     )
);

CREATE TABLE "Catalog_items" (
    "id" int   NOT NULL,
    "catalog_id" int   NOT NULL,
    "product_id" int   NOT NULL,
    "quantity" int   NOT NULL,
    "price" numeric   NOT NULL,
    CONSTRAINT "pk_Catalog_items" PRIMARY KEY (
        "id"
     )
);

CREATE TABLE "Payment" (
    "payment_id" int   NOT NULL,
    "order_id" int   NOT NULL,
    "payment_amount" int   NOT NULL,
    "payment_date" date   NOT NULL,
    "payment_status" int   NOT NULL,
    CONSTRAINT "pk_Payment" PRIMARY KEY (
        "payment_id"
     ),
     CONSTRAINT "uc_Payment_order_id" UNIQUE (
        "order_id"
    )
);

CREATE TABLE "Payment_status"(
    "id" int   NOT NULL,
    "status_description" varchar   NOT NULL,
    CONSTRAINT "pk_Payment_status" PRIMARY KEY (
        "id"
     )
);

CREATE TABLE "Delivery"(
    "delivery_id" int   NOT NULL,
    "order_id" int   NOT NULL,
    "address_id" int   NOT NULL,
    "courier_id" int   NOT NULL,
    CONSTRAINT "pk_Delivery" PRIMARY KEY (
        "delivery_id"
     ),
     CONSTRAINT "uc_Delivery_order_id" UNIQUE (
        "order_id"
    )
);

CREATE TABLE "Courier"(
    "courier_id" int   NOT NULL,
    "first_name" varchar   NOT NULL,
    "last_name" varchar   NOT NULL,
    "phone_number" varchar   NOT NULL,
    CONSTRAINT "pk_Courier" PRIMARY KEY (
        "courier_id"
     )
);




ALTER TABLE "Store_catalog" ADD CONSTRAINT "fk_Store_catalog_store_id" FOREIGN KEY("store_id")
REFERENCES "Store" ("store_id");

ALTER TABLE "Product" ADD CONSTRAINT "fk_Product_category_id" FOREIGN KEY("category_id")
REFERENCES "Category" ("category_id");

ALTER TABLE "Customer_Address" ADD CONSTRAINT "fk_Customer_Address_customer_id" FOREIGN KEY("customer_id")
REFERENCES "Customer" ("customer_id");

ALTER TABLE "Customer_Address" ADD CONSTRAINT "fk_Customer_Address_address_id" FOREIGN KEY("address_id")
REFERENCES "Address" ("address_id");

ALTER TABLE "Orders" ADD CONSTRAINT "fk_Orders_customer_id" FOREIGN KEY("customer_id")
REFERENCES "Customer" ("customer_id");

ALTER TABLE "Orders" ADD CONSTRAINT "fk_Orders_store_id" FOREIGN KEY("store_id")
REFERENCES "Store" ("store_id");

ALTER TABLE "Order_items" ADD CONSTRAINT "fk_Order_items_order_id" FOREIGN KEY("order_id")
REFERENCES "Orders" ("order_id");

ALTER TABLE "Order_items" ADD CONSTRAINT "fk_Order_items_product_id" FOREIGN KEY("product_id")
REFERENCES "Product" ("product_id");

ALTER TABLE "Catalog_items" ADD CONSTRAINT "fk_Catalog_items_catalog_id" FOREIGN KEY("catalog_id")
REFERENCES "Store_catalog" ("catalog_id");

ALTER TABLE "Catalog_items" ADD CONSTRAINT "fk_Catalog_items_product_id" FOREIGN KEY("product_id")
REFERENCES "Product" ("product_id");


ALTER TABLE "Payment" ADD CONSTRAINT "fk_Payment_order_id" FOREIGN KEY("order_id")
REFERENCES "Orders" ("order_id");

ALTER TABLE "Payment" ADD CONSTRAINT "fk_Payment_payment_status" FOREIGN KEY("payment_status")
REFERENCES "Payment_status" ("id");

ALTER TABLE "Delivery" ADD CONSTRAINT "fk_Delivery_order_id" FOREIGN KEY("order_id")
REFERENCES "Orders" ("order_id");

ALTER TABLE "Delivery" ADD CONSTRAINT "fk_Delivery_address_id" FOREIGN KEY("address_id")
REFERENCES "Address" ("address_id");

ALTER TABLE "Delivery" ADD CONSTRAINT "fk_Delivery_courier_id" FOREIGN KEY("courier_id")
REFERENCES "Courier" ("courier_id");