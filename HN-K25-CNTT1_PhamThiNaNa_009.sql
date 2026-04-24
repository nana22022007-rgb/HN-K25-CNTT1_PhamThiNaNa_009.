DROP DATABASE IF EXISTS HACKATHON;
CREATE DATABASE HACKATHON;
USE HACKATHON;

-- Bảng Passengers (Hành khách)
CREATE TABLE Passengers (
	passenger_id VARCHAR(5) PRIMARY KEY,
    full_name VARCHAR(100),
    email VARCHAR(100) UNIQUE,
    phone VARCHAR(15) UNIQUE
);

-- Bảng Airlines (Hãng hàng không)
CREATE TABLE Airlines (
	airline_id VARCHAR(5) PRIMARY KEY,
    airline_name VARCHAR(100) UNIQUE
);

-- Bảng Flights (Chuyến bay)
CREATE TABLE Flights (
	flight_id VARCHAR(5) PRIMARY KEY,
    route_name VARCHAR(100) UNIQUE,
    airline_id VARCHAR(5),
    FOREIGN KEY (airline_id) REFERENCES Airlines(airline_id),
    ticket_price DECIMAL(10, 2),
    available_seats INT 
);

-- Bảng Bookings (Đặt chỗ)
CREATE TABLE Bookings (
	booking_id INT PRIMARY KEY AUTO_INCREMENT,
    passenger_id VARCHAR(5),
    FOREIGN KEY (passenger_id) REFERENCES Passengers(passenger_id),
    flight_id VARCHAR(5),
    FOREIGN KEY (flight_id) REFERENCES Flights(flight_id),
    status VARCHAR(20),
    booking_date DATE
);

-- Thêm dữ liệu 
INSERT INTO Passengers(passenger_id,full_name,email,phone)
VALUES 
	("P01","Trần Văn Bình","binh.tv@gmail.com","0981111111"),
    ("P02","Lê Thị Hoa","hoa.lt@gmail.com","0982222222"),
    ("P03","Nguyễn Trọng Tuấn","tuan.nt@gmail.com","0983333333"),
    ("P04","Hoàng Minh Châu","chau.hm@gmail.com","0984444444"),
    ("P05","Đinh Kiều Oanh","oanh.dk@gmail.com","0985555555");
    
    
INSERT INTO Airlines(airline_id,airline_name)
VALUES 
	("A01","Vietnam Airlines"),
    ("A02","VietJet Air"),
    ("A03","Bamboo Airways"),
    ("A04","Pacific Airlines");
    
INSERT INTO Flights(flight_id,route_name,airline_id,ticket_price,available_seats)
VALUES
	("F01","HN-HCM","A01",2500000,50),
    ("F02","HN-DN","A01",1500000,30),
    ("F03","HCM-DN","A02",1200000,40),
    ("F04","HN-PQ","A03",3000000,20),
    ("F05","HCM-DL","A04",1000000,15);
    
INSERT INTO Bookings(booking_id,passenger_id,flight_id,status,booking_date)
VALUES 
	(1,"P01","F01","Booked","2025-10-01"),
    (2,"P02","F03","Boarded","2025-10-02"),
    (3,"P01","F02","Boarded","2025-10-03"),
    (4,"P04","F05","Cancelled","2025-10-04"),
    (5,"P05","F01","Booked","2025-10-05");
    
-- CẬP NHẬT VÀ XÓA
-- Chuyến bay 'HN-PQ' vừa được tăng cường tàu bay lớn hơn, hãy tăng available_seats thêm 10 ghế và tăng ticket_price lên 5%.
UPDATE Flights
SET available_seats = available_seats + 10, ticket_price = ticket_price *1.05
WHERE route_name = 'HN-PQ';

-- Cập nhật số điện thoại của hành khách có passenger_id = 'P03' thành '0999999999
UPDATE Passengers
SET phone = '0999999999'
WHERE passenger_id = 'P03';

-- Xóa tất cả các bản ghi đặt vé trong bảng Bookings có trạng thái là 'Cancelled' và được đặt trước ngày '2025-10-03'.
DELETE FROM Bookings 
WHERE status = 'Cancelled'AND booking_date <'2025-10-03';

-- TRUY VẤN CƠ BẢN
-- Liệt kê các chuyến bay gồm flight_id, route_name, ticket_price có giá vé từ 1,200,000 đến 2,500,000 và đang có available_seats > 0. 
SELECT flight_id, route_name, ticket_price FROM Flights
WHERE ticket_price BETWEEN 1200000 AND 2500000 AND available_seats > 0;

-- Lấy thông tin full_name, email của những hành khách có họ là 'Trần'.
SELECT full_name, email FROM Passengers
WHERE full_name LIKE "Trần%";

-- Hiển thị danh sách các vé đã đặt gồm booking_id, passenger_id, booking_date. Sắp xếp theo booking_date giảm dần.
SELECT booking_id, passenger_id, booking_date FROM Bookings
ORDER BY booking_date DESC;

-- Lấy ra 3 chuyến bay có giá vé (ticket_price) đắt nhất trong hệ thống.
SELECT * FROM Flights
ORDER BY ticket_price DESC
LIMIT 3;

-- Hiển thị danh sách route_name, available_seats từ bảng Flights, bỏ qua 2 chuyến bay đầu tiên và lấy 2 chuyến bay tiếp theo (Phân trang).
SELECT route_name, available_seats FROM Flights
LIMIT 2 OFFSET 2;

-- TRUY VẤN NÂNG CAO
-- Hiển thị danh sách gồm: booking_id, full_name (của hành khách), route_name (của chuyến bay) và booking_date. Chỉ lấy những vé đang có trạng thái 'Booked'.
SELECT b.booking_id, p.full_name , f.route_name, b.booking_date FROM Bookings AS b
JOIN Passengers AS p
ON b.passenger_id = p.passenger_id
JOIN Flights AS f
ON b.flight_id = f.flight_id
WHERE b.status = 'Booked';

-- Liệt kê tất cả các Hãng hàng không (Airlines) và tên chặng bay (route_name) thuộc hãng đó. Hiển thị cả những hãng chưa có chuyến bay nào khai thác.
SELECT a.airline_name, f.route_name FROM Airlines AS a
LEFT JOIN Flights AS f
ON a.airline_id = f.airline_id;

-- Tính tổng số lượt đặt vé theo từng trạng thái (status). Kết quả gồm hai cột: status và Total_Bookings.
SELECT status, COUNT(booking_id) AS Total_Bookings FROM Bookings
GROUP BY status;

-- Thống kê số lượng vé mà mỗi hành khách đã đặt. Chỉ hiển thị tên hành khách (full_name) có từ 2 lượt đặt vé trở lên.
SELECT p.full_name, COUNT(b.booking_id) AS Total_Tickets FROM Bookings AS b
JOIN Passengers AS p
ON b.passenger_id=p.passenger_id
GROUP BY p.full_name
HAVING Total_Tickets >=2 ;

-- Lấy thông tin chi tiết các chuyến bay (flight_id, route_name, ticket_price) có giá vé nhỏ hơn giá vé trung bình của tất cả các chuyến bay.
SELECT flight_id, route_name, ticket_price FROM Flights
WHERE ticket_price < (SELECT AVG(ticket_price) FROM Flights );

-- Hiển thị full_name và phone của những hành khách đã từng đặt vé cho chuyến bay có tên chặng là 'HN-HCM'.
SELECT p.full_name, p.phone FROM Bookings AS b
JOIN Flights AS f
ON b.flight_id = f.flight_id
JOIN Passengers AS p
ON b.passenger_id = p.passenger_id
WHERE p.passenger_id IN (SELECT passenger_id FROM Bookings WHERE flight_id IN (SELECT flight_id FROM Flights WHERE route_name = 'HN-HCM' ));
    
    

