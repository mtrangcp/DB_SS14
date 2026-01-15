create database ss14_cb3;
use ss14_cb3;
-- drop database ss14_cb3;

CREATE TABLE company_funds (
    fund_id INT PRIMARY KEY AUTO_INCREMENT,
    balance DECIMAL(15,2) NOT NULL -- Số dư quỹ công ty
);
CREATE TABLE employees (
    emp_id INT PRIMARY KEY AUTO_INCREMENT,
    emp_name VARCHAR(50) NOT NULL,   -- Tên nhân viên
    salary DECIMAL(10,2) NOT NULL    -- Lương nhân viên
);
CREATE TABLE payroll (
    payroll_id INT PRIMARY KEY AUTO_INCREMENT,
    emp_id INT,                      -- ID nhân viên (FK)
    salary DECIMAL(10,2) NOT NULL,   -- Lương được nhận
    pay_date DATE NOT NULL,          -- Ngày nhận lương
    FOREIGN KEY (emp_id) REFERENCES employees(emp_id)
);

INSERT INTO company_funds (balance) VALUES (50000.00);
INSERT INTO employees (emp_name, salary) VALUES
('Nguyễn Văn An', 5000.00),
('Trần Thị Bốn', 4000.00),
('Lê Văn Cường', 3500.00),
('Hoàng Thị Dung', 4500.00),
('Phạm Văn Em', 3800.00);

delimiter //
create procedure pay_salaries(p_emp_id int)
begin
	declare v_em_salary decimal(10,2);
    declare v_fund_balance decimal(15,2);
    
	declare exit handler for sqlexception
    begin
		rollback;
        resignal;
    end;
    
    start transaction;
    
    select salary into v_em_salary from employees where emp_id = p_emp_id;
    select balance into v_fund_balance from company_funds where fund_id = 1;
    
    if v_fund_balance < v_em_salary then
		rollback;
        signal sqlstate '45000' set message_text = 'So du k du tra luong';
	end if;
    
    -- tru luong
    update company_funds set balance = balance - v_em_salary  where fund_id = 1;
    insert into payroll(emp_id, salary, pay_date) value (p_emp_id, v_em_salary , curdate());
    commit;
end //
delimiter ;

-- drop procedure if exists pay_salaries;

select * from employees;
select * from payroll;
select * from company_funds;
call pay_salaries(1);
call pay_salaries(10); -- loi