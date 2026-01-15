create database ss14_btth;
use ss14_btth;

-- 1. Tạo bảng Users (Người dùng)
CREATE TABLE users (
    user_id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) NOT NULL,
    total_posts INT DEFAULT 0
);

-- 2. Tạo bảng Posts (Bài viết)
CREATE TABLE posts (
    post_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT,
    content TEXT,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(user_id)
);

-- 3. Tạo dữ liệu mẫu
INSERT INTO users (username, total_posts) VALUES ('nguyen_van_a', 0);
INSERT INTO users (username, total_posts) VALUES ('le_thi_b', 0);

delimiter //
create procedure sp_create_post (p_user_id  int, p_content  text)
begin
	declare exit handler for sqlexception
    begin
        rollback;
        signal sqlstate '45000' set message_text = 'da xay ra loi, giao dich da bi huy';
    end;

    -- 2. validation
    if (p_content is null or p_content = '') then
        signal sqlstate '45000' set message_text = 'noi dung bai viet khong duoc de trong';
    end if;

    -- 3. bắt đầu giao dịch (transaction)
    start transaction;

    -- thêm bài viết mới
    insert into posts (user_id, content) 
    values (p_user_id, p_content);

    -- cập nhật số lượng bài viết của user
    update users 
    set total_posts = total_posts + 1 
    where user_id = p_user_id;

    -- 4. xác nhận thành công
    commit;
end//

delimiter ;
-- task 3: kiểm thử (testing)
-- case 1 (happy case): user id 1 dang bai hop le
call sp_create_post(1, 'chao mung den voi he thong');

select * from posts;
select * from users where user_id = 1;

-- case 2 (error case): dang bai cho user id khong ton tai
call sp_create_post(999, 'bai viet loi');
-- kiem tra lai: bang posts va users khong duoc thay doi du lieu sai
select * from posts;
select * from users;


