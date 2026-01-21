drop database if exists exam008;
create database exam008;
use exam008;

-- PHẦN 1: THIẾT KẾ CSDL & CHÈN DỮ LIỆU (25 ĐIỂM)
-- Thiết kế bảng
--   - Bảng 1: Readers (Độc giả)
create table Readers (
    reader_id int auto_increment primary key,
    full_name varchar(100) not null,
    email varchar(100) not null unique,
    phone_number varchar(15),
    created_at date
);

--   - Bảng 2: Membership_Details (Chi tiết thẻ thành viên)
create table Membership_Details (
    card_number varchar(20) primary key,
    reader_id int not null unique,
    `rank` enum('Standard', 'VIP') not null,
    expiry_date date not null,
    citizen_id varchar(12) not null unique,
    constraint fk_member_reader
        foreign key (reader_id) references Readers(reader_id)
        on delete cascade
);

-- Bảng 3: Categories (Danh mục sách)
create table Categories (
    category_id int auto_increment primary key,
    category_name varchar(50) not null,
    description text
);

-- Bảng 4: Books (Sách)
create table Books (
    book_id int auto_increment primary key,
    title varchar(200) not null,
    author varchar(100) not null,
    category_id int not null,
    price decimal(10,2) not null check (price > 0),
    stock_quantity int not null check (stock_quantity >= 0),
    constraint fk_book_category
        foreign key (category_id) references Categories(category_id)
);

--   Bảng 5: Loan_Records (Hồ sơ mượn trả)
create table Loan_Records (
    loan_id int primary key,
    reader_id int not null,
    book_id int not null,
    borrow_date date not null,
    due_date date not null,
    return_date date default null,
    constraint fk_loan_reader
        foreign key (reader_id) references Readers(reader_id),
    constraint fk_loan_book
        foreign key (book_id) references Books(book_id),
    constraint chk_due_date
        check (due_date > borrow_date)
);

-- DML (15 điểm): 
-- script INSERT để chèn dữ liệu mẫu vào 5 bảng 

-- 1. bảng Readers
insert into Readers (reader_id, full_name, email, phone_number, created_at) values
(1, 'Nguyen Van A', 'anv@gmail.com', '901234567', '2022-01-15'),
(2, 'Tran Thi B', 'btt@gmail.com', '912345678', '2022-05-20'),
(3, 'Le Van C', 'cle@yahoo.com', '922334455', '2023-02-10'),
(4, 'Pham Minh D', 'dpham@hotmail.com', '933445566', '2023-11-05'),
(5, 'Hoang Anh E', 'ehoang@gmail.com', '944556677', '2024-01-12');

-- 2. bảng Membership_Details
insert into Membership_Details (card_number, reader_id, `rank`, expiry_date, citizen_id) values
('CARD-001', 1, 'Standard', '2025-01-15', '123456789'),
('CARD-002', 2, 'VIP', '2025-05-20', '234567890'),
('CARD-003', 3, 'Standard', '2024-02-10', '345678901'),
('CARD-004', 4, 'VIP', '2025-11-05', '456789012'),
('CARD-005', 5, 'Standard', '2026-01-12', '567890123');

-- 3. bảng Categories
insert into Categories (category_id, category_name, description) values
(1, 'IT', 'Sách về công nghệ thông tin và lập trình'),
(2, 'Kinh Te', 'Sách kinh doanh, tài chính, khởi nghiệp'),
(3, 'Van Hoc', 'Tiểu thuyết, truyện ngắn, thơ'),
(4, 'Ngoai Ngu', 'Sách học tiếng Anh, Nhật, Hàn'),
(5, 'Lich Su', 'Sách nghiên cứu lịch sử, văn hóa');

-- 4. bảng Books
insert into Books (book_id, title, author, category_id, price, stock_quantity) values
(1, 'Clean Code', 'Robert C. Martin', 1, 450000, 10),
(2, 'Dac Nhan Tam', 'Dale Carnegie', 2, 150000, 50),
(3, 'Harry Potter 1', 'J.K. Rowling', 3, 250000, 5),
(4, 'IELTS Reading', 'Cambridge', 4, 180000, 0),
(5, 'Dai Viet Su Ky', 'Le Van Huu', 5, 300000, 20);

-- 5. bảng Loan_Records
insert into Loan_Records (loan_id, reader_id, book_id, borrow_date, due_date, return_date) values
(101, 1, 1, '2023-11-15', '2023-11-22', '2023-11-20'),
(102, 2, 2, '2023-12-01', '2023-12-08', '2023-12-05'),
(103, 1, 3, '2024-01-10', '2024-01-17', null),
(104, 3, 4, '2023-05-20', '2023-05-27', null),
(105, 4, 1, '2024-01-18', '2024-01-25', null);

-- Gia hạn thêm 7 ngày cho due_date (Ngày dự kiến trả) đối với tất cả các phiếu mượn sách thuộc danh mục 'Van Hoc' mà chưa được trả (return_date IS NULL).
update Loan_Records lr
join Books b on lr.book_id = b.book_id
join Categories c on b.category_id = c.category_id
set lr.due_date = lr.due_date + interval 7 day
where c.category_name = 'Van Hoc'
  and lr.return_date is null;

--   Xóa các hồ sơ mượn trả (Loan_Records) đã hoàn tất trả sách (return_date KHÔNG NULL) và có ngày mượn trước tháng 10/2023.
delete from Loan_Records
where return_date is not null
  and borrow_date < '2023-10-01';

-- PHẦN 2: TRUY VẤN DỮ LIỆU CƠ BẢN (15 ĐIỂM)
-- - Câu 1 (5đ): Viết câu lệnh lấy ra danh sách các cuốn sách (book_id, title, price) thuộc danh mục 'IT' và có giá bán lớn hơn 200.000 VNĐ.
select b.book_id, b.title, b.price
from Books b
join Categories c on b.category_id = c.category_id
where c.category_name = 'IT'
  and b.price > 200000;

-- - Câu 2 (5đ): Lấy ra thông tin độc giả (reader_id, full_name, email) đã đăng ký tài khoản trong năm 2022 và có địa chỉ Email thuộc tên miền '@gmail.com'.
select reader_id, full_name, email
from Readers
where year(created_at) = 2022
  and email like '%@gmail.com';

-- - Câu 3 (5đ): Hiển thị danh sách 5 cuốn sách có giá trị cao nhất, sắp xếp theo thứ tự giảm dần. Yêu cầu sử dụng LIMIT và OFFSET để bỏ qua 2 cuốn sách đắt nhất đầu tiên (lấy từ cuốn thứ 3 đến thứ 7).
select book_id, title, price
from Books
order by price desc
limit 5 offset 2;

-- PHẦN 3: TRUY VẤN DỮ LIỆU NÂNG CAO (20 ĐIỂM)
-- - Câu 1 (6đ): Viết truy vấn để hiển thị các thông tin gômg: Mã phiếu, Tên độc giả, Tên sách, Ngày mượn, Ngày trả. Chỉ hiển thị các đơn mượn chưa trả sách.
select 
    lr.loan_id,
    r.full_name,
    b.title,
    lr.borrow_date,
    lr.return_date
from Loan_Records lr
join Readers r on lr.reader_id = r.reader_id
join Books b on lr.book_id = b.book_id
where lr.return_date is null;
-- - Câu 2 (7đ): Tính tổng số lượng sách đang tồn kho (stock_quantity) của từng danh mục (category_name). Chỉ hiển thị những danh mục có tổng tồn kho lớn hơn 10.
select 
    c.category_name,
    sum(b.stock_quantity) as total_stock
from Categories c
join Books b on c.category_id = b.category_id
group by c.category_name
having sum(b.stock_quantity) > 10;
-- - Câu 3 (7đ): Tìm ra thông tin độc giả (full_name) có hạng thẻ là 'VIP' nhưng chưa từng mượn cuốn sách nào có giá trị lớn hơn 300.000 VNĐ.
select r.full_name
from Readers r
join Membership_Details m on r.reader_id = m.reader_id
where m.`rank` = 'VIP'
and r.reader_id not in (
    select lr.reader_id
    from Loan_Records lr
    join Books b on lr.book_id = b.book_id
    where b.price > 300000
);

-- PHẦN 4: INDEX VÀ VIEW (10 ĐIỂM)
-- - Câu 1 (5đ): Tạo một Composite Index đặt tên là idx_loan_dates trên bảng Loan_Records bao gồm hai cột: borrow_date và return_date để tăng tốc độ truy vấn lịch sử mượn.
create index idx_loan_dates
on Loan_Records (borrow_date, return_date);
-- - Câu 2 (5đ): Tạo một View tên là vw_overdue_loans hiển thị: Mã phiếu, Tên độc giả, Tên sách, Ngày mượn, Ngày dự kiến trả. View này chỉ chứa các bản ghi mà ngày hiện tại (CURDATE) đã vượt quá ngày dự kiến trả và sách chưa được trả.
create view vw_overdue_loans as
select
    lr.loan_id,
    r.full_name,
    b.title,
    lr.borrow_date,
    lr.due_date
from Loan_Records lr
join Readers r on lr.reader_id = r.reader_id
join Books b on lr.book_id = b.book_id
where lr.return_date is null
  and curdate() > lr.due_date;
  
-- PHẦN 5: TRIGGER (10 ĐIỂM)
-- - Câu 1 (5đ): Viết Trigger trg_after_loan_insert. Khi một phiếu mượn mới được thêm vào bảng Loan_Records, hãy tự động trừ số lượng tồn kho (stock_quantity) của cuốn sách tương ứng trong bảng Books đi 1 đơn vị.
delimiter $$

create trigger trg_after_loan_insert
after insert on Loan_Records
for each row
begin
    update Books
    set stock_quantity = stock_quantity - 1
    where book_id = new.book_id;
end$$
delimiter ;

-- - Câu 2 (5đ): Viết Trigger trg_prevent_delete_active_reader. Ngăn chặn việc xóa thông tin độc giả trong bảng Readers nếu độc giả đó vẫn còn sách đang mượn (tức là tồn tại bản ghi trong Loan_Records mà return_date là NULL). Gợi ý: Sử dụng SIGNAL SQLSTATE.

-- PHẦN 6: STORED PROCEDURE (20 ĐIỂM)
-- - Câu 1 (10đ): Viết Procedure sp_check_availability nhận vào Mã sách (p_book_id). Procedure trả về thông báo qua tham số OUT p_message:
--   - 'Hết hàng' nếu tồn kho = 0.
--   - 'Sắp hết' nếu 0 < tồn kho <= 5.
--   - 'Còn hàng' nếu tồn kho > 5.
-- câu 1: procedure kiểm tra tình trạng tồn kho sách
delimiter $$
create procedure sp_check_availability (
    in p_book_id int,
    out p_message varchar(50)
)
begin
    declare v_stock int;
    select stock_quantity
    into v_stock
    from Books
    where book_id = p_book_id;
    if v_stock = 0 then
        set p_message = 'Hết hàng';
    elseif v_stock > 0 and v_stock <= 5 then
        set p_message = 'Sắp hết';
    elseif v_stock > 5 then
        set p_message = 'Còn hàng';
    end if;
end$$
delimiter ;
