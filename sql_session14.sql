create database demo_transaction_k24_cntt04;
use demo_transaction_k24_cntt04;
create table books(
	isbn int auto_increment primary key,
    book_name varchar(100) not null,
    author varchar(50) not null,
    publisher varchar(100) not null,
    year_publish int check (year_publish>=1900),
    price decimal(10,2) check(price>=0)
);

-- Cài đặt thủ tục có sử dụng giao dịch
delimiter //
create procedure insert_book()
begin
	declare continue handler for sqlexception
    begin
		signal sqlstate '45000' set message_text = 'Thực thi thất bại';
		rollback;
	end;
	start transaction;
	insert into books(book_name,author,publisher,year_publish,price) values
    ('Lập trình Java','Nguyễn Mạnh Cường','NXB Giáo dục',2023,150000);
    insert into books(book_name,author,publisher,year_publish,price) values
    ('Lập trình C#','Ngô Tuấn Đức','NXB Tuổi Trẻ',2024,200000);
    insert into books(book_name,author,publisher,year_publish,price) values
    ('Lập trình Python','Phạm Thuý Hằng','NXB Bách Khoa',2024,-150000);
    insert into books(book_name,author,publisher,year_publish,price) values
    ('Lập trình Android','Lê Đức Thọ','NXB Kim Đồng',2025,180000);
    commit;
end //
delimiter ;

-- call thủ tục
call insert_book();

select * from books;
delete from books;

-- 
create table accounts(	
	account_number int auto_increment primary key,
    account_name varchar(50),
    balance decimal(15,2)
);

insert into accounts (account_name,balance) values
('Nguyễn Mạnh Cường',10000000),
('Phạm Lan Anh',5000000),
('Bùi Tuấn Dũng',3000000);

-- Thủ tục chuyển tiền
delimiter //
create procedure transfer_money(
	from_account int,
    to_account int,
    money decimal(15,2)
)
begin
	declare from_account_check int;
    declare to_account_check int;
    declare money_check decimal;
    
    select account_number into from_account_check from accounts where account_number = from_account;
    select account_number into to_account_check from accounts where account_number = to_account;
    select balance into money_check from accounts where account_number = from_account;
    
    if from_account_check is null then
		signal sqlstate '45000' set message_text = 'Tài khoản gửi không tồn tại!';
	end if;
    
    if to_account_check is null then
		signal sqlstate '45000' set message_text = 'Tài khoản nhận không tồn tại!';
	end if;
    
    if money_check<money then
		signal sqlstate '45000' set message_text = 'Số tiền gửi không đủ!';
	end if;
    
    start transaction;
		update accounts set balance = balance - money where account_number = from_account;
        update accounts set balance = balance + money where account_number = to_account;
    commit;
end //
delimiter ;

select * from accounts;
-- test case 1: Tài khoản gửi không tồn tại
call transfer_money(10,5,-200000);

-- test case 2: Tài khoản nhận không tồn tại
call transfer_money(4,20,2000000);

-- test case 3: Số vượt quá
call transfer_money(4,5,200000000);

-- test case 4: Chuyển thành công
call transfer_money(4,5,500000);


-- Demo bài thực hành tổng hợp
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
create procedure sp_create_post(
	p_user_id  int,
    p_content  text
)
begin
	declare user_id_check int;
    
    select user_id into user_id_check from users where user_id = p_user_id;
    
	if p_content is null or p_content = ' ' or length(p_content)=0 then
		signal sqlstate '45000' set message_text='Nội dung không được để trống';
	end if;
    
    if user_id_check is null then
		signal sqlstate '45000' set message_text='Tài khoản gửi bài không tồn tại!';
	end if;
    
    start transaction;
    insert into posts(user_id,content) values (p_user_id,p_content);
    update users set total_posts = total_posts + 1 where user_id = p_user_id;
    commit;    
end //
delimiter ;

select * from users;
-- Case 1 (Happy Case):
call sp_create_post(1,