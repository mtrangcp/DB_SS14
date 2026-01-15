create database ss14_cb2;
use ss14_cb2;
-- drop database ss14_cb2;

CREATE TABLE products (
    product_id INT PRIMARY KEY AUTO_INCREMENT,
    product_name VARCHAR(50),
    price DECIMAL(10,2),
    stock INT NOT NULL
);

CREATE TABLE orders (
    order_id INT PRIMARY KEY AUTO_INCREMENT,
    product_id INT,
    quantity INT NOT NULL,
    total_price DECIMAL(10,2),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);

INSERT INTO products (product_name, price, stock) VALUES
('Laptop Dell', 1500.00, 10),
('iPhone 13', 1200.00, 8),
('Samsung TV', 800.00, 5),
('AirPods Pro', 250.00, 20),
('MacBook Air', 1300.00, 7);

delimiter //
create procedure sell(p_product_id int, p_quantity int)
begin
	declare p_price decimal(10,2);
	declare exit handler for sqlexception
    begin
		rollback;
		resignal;
    end;

	start transaction;
    if (select stock from products where product_id = p_product_id ) < p_quantity then
		rollback;
        signal sqlstate '45000' set message_text = 'So luong kho k du';
	end if;
    
    set p_price = (select price from products where product_id = p_product_id);
    insert into orders(product_id, quantity, total_price) 
    values (p_product_id, p_quantity, p_price*p_quantity);
    
    update products set stock = stock - p_quantity where product_id = p_product_id;
    commit;
    
end //
delimiter ;

select * from products;
select * from orders;
call sell(1, 5);
