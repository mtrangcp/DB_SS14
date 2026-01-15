use social_network;

create table delete_log (
    log_id int primary key auto_increment,
    post_id int,
    deleted_at datetime default current_timestamp,
    deleted_by int
);

drop procedure if exists sp_delete_post;

delimiter //

create procedure sp_delete_post(
    in p_post_id int,
    in p_user_id int
)
begin
    declare v_post_exists int;
    declare v_author_id int;

    declare exit handler for sqlexception
    begin
        rollback;
    end;

    start transaction;

    select count(*), user_id into v_post_exists, v_author_id
    from posts
    where post_id = p_post_id;

    if v_post_exists = 0 or v_author_id <> p_user_id then
        rollback;
    else
        delete from likes where post_id = p_post_id;

        delete from comments where post_id = p_post_id;

        delete from posts where post_id = p_post_id;

        update users 
        set posts_count = posts_count - 1 
        where user_id = p_user_id;

        insert into delete_log (post_id, deleted_by)
        values (p_post_id, p_user_id);

        commit;
    end if;
end //

delimiter ;

call sp_delete_post(1, 1);

select * from posts;
select * from likes;
select * from comments;
select * from users;
select * from delete_log;

call sp_delete_post(999, 1);

call sp_delete_post(2, 999);

select * from delete_log;