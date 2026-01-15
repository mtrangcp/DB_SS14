create database ss14_cb4;
use ss14_cb4;
-- drop database ss14_cb4;

CREATE TABLE students (
    student_id INT PRIMARY KEY AUTO_INCREMENT,
    student_name VARCHAR(50)
);
CREATE TABLE courses (
    course_id INT PRIMARY KEY AUTO_INCREMENT,
    course_name VARCHAR(100),
    available_seats INT NOT NULL
);
CREATE TABLE enrollments (
    enrollment_id INT PRIMARY KEY AUTO_INCREMENT,
    student_id INT,
    course_id INT,
    FOREIGN KEY (student_id) REFERENCES students(student_id),
    FOREIGN KEY (course_id) REFERENCES courses(course_id)
);

INSERT INTO students (student_name) VALUES ('Nguyễn Văn An'), ('Trần Thị Ba');
INSERT INTO courses (course_name, available_seats) VALUES 
('Lập trình C', 25), 
('Cơ sở dữ liệu', 22);

delimiter //
create procedure register(p_student_name varchar(50), p_course_name varchar(100))
begin
	declare c_available_seats int;
	declare p_student_id int;
	declare p_course_id int;
    
	declare exit handler for sqlexception
    begin
		rollback;
        resignal;
    end;
    
    start transaction;
    select available_seats into c_available_seats from courses where course_name = p_course_name;
	if c_available_seats  <= 0 then 
		rollback;
        signal sqlstate '45000' set message_text = 'khong con cho trong';
	end if;
    
    select student_id into p_student_id from students where student_name = p_student_name;
    select course_id into p_course_id from courses where course_name = p_course_name;
    insert into enrollments(student_id, course_id) value (p_student_id, p_course_id);
    
    update courses set available_seats = available_seats -1 where course_name = p_course_name;
    commit;
end //
delimiter ;

select * from students;
select * from courses;
select * from enrollments;
call register('Nguyễn Văn An', 'Lập trình C');