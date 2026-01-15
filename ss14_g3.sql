use social_network;

alter table users 
add column following_count int default 0,
add column followers_count int default 0;

create table followers (
    follower_id int not null,
    followed_id int not null,
    primary key (follower_id, followed_id),
    foreign key (follower_id) references users(user_id),
    foreign key (followed_id) references users(user_id)
);

create table follow_log (
    log_id int primary key auto_increment,
    follower_id int,
    followed_id int,
    message text,
    created_at datetime default current_timestamp
);

drop procedure if exists sp_follow_user;

delimiter //

create procedure sp_follow_user(
    in p_follower_id int,
    in p_followed_id int
)
begin
    declare user_exists_count int;
    declare already_following int;

    declare exit handler for sqlexception
    begin
        rollback;
        insert into follow_log (follower_id, followed_id, message) 
        values (p_follower_id, p_followed_id, 'loi he thong hoac vi pham rang buoc');
    end;

    start transaction;

    select count(*) into user_exists_count 
    from users 
    where user_id in (p_follower_id, p_followed_id);

    if user_exists_count < 2 then
        insert into follow_log (follower_id, followed_id, message) 
        values (p_follower_id, p_followed_id, 'mot trong hai nguoi dung khong ton tai');
        rollback;
    elseif p_follower_id = p_followed_id then
        insert into follow_log (follower_id, followed_id, message) 
        values (p_follower_id, p_followed_id, 'khong the tu follow chinh minh');
        rollback;
    else
        select count(*) into already_following 
        from followers 
        where follower_id = p_follower_id and followed_id = p_followed_id;

        if already_following > 0 then
            insert into follow_log (follower_id, followed_id, message) 
            values (p_follower_id, p_followed_id, 'da follow nguoi dung nay truoc do');
            rollback;
        else
            insert into followers (follower_id, followed_id) 
            values (p_follower_id, p_followed_id);

            update users 
            set following_count = following_count + 1 
            where user_id = p_follower_id;

            update users 
            set followers_count = followers_count + 1 
            where user_id = p_followed_id;

            commit;
        end if;
    end if;
end //

delimiter ;

insert into users (username) values ('nguyen_van_b');

call sp_follow_user(1, 2);

select * from users;
select * from followers;
select * from follow_log;

call sp_follow_user(1, 1);

call sp_follow_user(1, 999);

call sp_follow_user(1, 2);

select * from follow_log;


