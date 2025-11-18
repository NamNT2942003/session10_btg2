DROP SCHEMA IF EXISTS btg2 CASCADE;
CREATE SCHEMA btg2;
SET search_path TO btg2;

CREATE TABLE products(
    product_id serial primary key,
    name varchar(50),
    stock int

);
CREATE TABLE orders(
    order_id SERIAL PRIMARY KEY,
    product_id INT REFERENCES products(product_id),
    quantity   INT

);

CREATE FUNCTION after_order()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
    begin
    IF(tg_op = 'INSERT') then
        UPDATE products
        set stock = stock - new.quantity
        WHERE product_id = new.product_id;
        RETURN NEW;
     ELSEIF(tg_op = 'UPDATE') then
         UPDATE products
         set stock = stock +(stock - new.quantity)
         WHERE product_id = new.product_id;
         RETURN NEW;
     ELSEIF (tg_op = 'DELETE') then
         UPDATE products
         set stock = stock + old.quantity
         WHERE product_id = old.product_id;
         RETURN NEW;
    end if;
    end;
    $$;

CREATE TRIGGER trg_after_order after insert or update or delete on orders
    for each row
    execute function after_order();

