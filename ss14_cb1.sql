create database ss14_cb1;
use ss14_cb1;
-- drop database ss14_cb1;

create table accounts (
	account_id int primary key auto_increment,
    account_name varchar(50) not null,
    balance decimal(10,2) not null check(balance >= 0)
);

INSERT INTO accounts (account_name, balance) VALUES 
('Nguyễn Văn An', 1000.00),
('Trần Thị Bảy', 500.00);

delimiter //
create procedure transfer_money (from_account int, to_account int, amount decimal(10,2))
begin
	declare amount_curr decimal(10,2);
    declare exit handler for sqlexception
    begin
        rollback;
        resignal;
    end;
    start transaction;
    
    if amount <= 0 then 
		rollback;
        signal sqlstate '45000' set message_text = 'So tien can chuyen phai lon hon 0';
	end if;
    
    set amount_curr = (select balance from accounts where account_id = from_account);
	if amount_curr < amount then
		rollback;
        signal sqlstate '45000' set message_text = 'So du khong du';
	end if;
    
    if (select count(account_id) from accounts where account_id = to_account) < 1 then
		rollback;
        signal sqlstate '45000' set message_text = 'Nguoi nhan khong ton tai';
	end if;
    
    -- dap ung dk
    update accounts 
    set balance = balance - amount
    where account_id = from_account;
    
    update accounts 
    set balance = balance + amount
    where account_id = to_account;
    commit;
    
end //
delimiter ;

drop procedure if exists transfer_money;

select * from accounts;
call transfer_money(1,2,200);
