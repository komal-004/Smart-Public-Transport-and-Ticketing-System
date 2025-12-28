CREATE DATABASE IF NOT EXISTS college_bus_system;
USE college_bus_system;

CREATE TABLE users (
    user_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(50),
    email VARCHAR(100) UNIQUE,
    password VARCHAR(255),
    role ENUM('admin', 'student') DEFAULT 'student',
    type ENUM('day_scholar', 'hostel'),
    address VARCHAR(255),
    hostel_block VARCHAR(50),
    room_no VARCHAR(20),
    contact_no VARCHAR(15),
    emergency_name VARCHAR(100),
    emergency_phone VARCHAR(15),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);


CREATE TABLE buses (
    bus_id INT AUTO_INCREMENT PRIMARY KEY,
    bus_no VARCHAR(20) UNIQUE,
    driver_name VARCHAR(100),
    capacity INT,
    route_name VARCHAR(100),
    start_time TIME,
    end_time TIME,
    status ENUM('on_time', 'delayed', 'cancelled', 'inactive') DEFAULT 'on_time',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE routes (
    route_id INT AUTO_INCREMENT PRIMARY KEY,
    route_name VARCHAR(100) UNIQUE,
    stops TEXT,
    total_distance_km DECIMAL(5,2),
    estimated_duration VARCHAR(50),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);


CREATE TABLE bookings (
    booking_id INT AUTO_INCREMENT PRIMARY KEY,
    student_id INT,
    bus_id INT,
    date DATE,
    status ENUM('pending', 'approved', 'rejected', 'auto_assigned') DEFAULT 'pending',
    remarks TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (student_id) REFERENCES users(user_id) ON DELETE CASCADE,
    FOREIGN KEY (bus_id) REFERENCES buses(bus_id) ON DELETE SET NULL
);


CREATE TABLE allocations (
    allocation_id INT AUTO_INCREMENT PRIMARY KEY,
    student_id INT UNIQUE,
    bus_id INT,
    allocation_date DATE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (student_id) REFERENCES users(user_id) ON DELETE CASCADE,
    FOREIGN KEY (bus_id) REFERENCES buses(bus_id) ON DELETE CASCADE
);

CREATE TABLE locations (
    bus_id INT PRIMARY KEY,
    current_stop VARCHAR(100),
    next_stop VARCHAR(100),
    latitude DECIMAL(10,6),
    longitude DECIMAL(10,6),
    eta VARCHAR(50),
    status VARCHAR(50),
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (bus_id) REFERENCES buses(bus_id) ON DELETE CASCADE
);


INSERT INTO users (name, email, password, role, type, address, contact_no) VALUES
('Admin','admin@jklu.edu.in','admin123','admin',NULL,'JKLU Campus','9876543210'),
('Aditi Sharma','aditi@jklu.edu.in','pass123','student','day_scholar','Mansarovar, Jaipur','9823456712'),
('Rohan Singh','rohan@jklu.edu.in','pass123','student','day_scholar','Vaishali Nagar, Jaipur','9812345671'),
('Priya Meena','priya@jklu.edu.in','pass123','student','hostel','JKLU Hostel','9876123450');


INSERT INTO buses (bus_no, driver_name, capacity, route_name, start_time, end_time, status) VALUES
('RJ14-AB-1201','Rajesh Kumar',40,'Mansarovar → JKLU','08:00','09:00','on_time'),
('RJ14-CD-1456','Suresh Singh',45,'Vaishali Nagar → JKLU','08:15','09:00','on_time');


INSERT INTO routes (route_name, stops, total_distance_km, estimated_duration) VALUES
('Mansarovar → JKLU','Mansarovar, Gopalpura, Tonk Road, JKLU',13.2,'45 min'),
('Vaishali Nagar → JKLU','Vaishali Nagar, Sodala, JKLU',15.0,'50 min');


INSERT INTO bookings (student_id, bus_id, date, status, remarks) VALUES
(4, NULL, '2025-11-03', 'pending', 'Waiting for admin approval'),
(3, 2, '2025-11-03', 'approved', 'Approved for Vaishali route');


INSERT INTO allocations (student_id, bus_id, allocation_date) VALUES
(2, 1, '2025-11-01'),
(3, 2, '2025-11-01');


INSERT INTO locations (bus_id, current_stop, next_stop, latitude, longitude, eta, status) VALUES
(1,'Gopalpura','Tonk Road',26.866880,75.789210,'12 min','On Route'),
(2,'Sodala','JKLU',26.899640,75.793650,'10 min','On Route');

CREATE VIEW user_complete_details AS
SELECT
    u.user_id,
    u.name,
    u.email,
    u.role,
    u.type,
    a.bus_id AS allocated_bus_id,
    b.bus_no AS allocated_bus_no,
    bk.booking_id,
    bk.status AS booking_status
FROM users u
LEFT JOIN allocations a ON u.user_id = a.student_id
LEFT JOIN buses b ON a.bus_id = b.bus_id
LEFT JOIN bookings bk ON u.user_id = bk.student_id;

DELIMITER //

CREATE PROCEDURE add_new_member(
    IN p_name VARCHAR(50),
    IN p_email VARCHAR(100),
    IN p_password VARCHAR(255),
    IN p_role ENUM('admin','student'),
    IN p_type ENUM('day_scholar','hostel'),
    IN p_address VARCHAR(255),
    IN p_contact_no VARCHAR(15)
)
BEGIN
    INSERT INTO users (name, email, password, role, type, address, contact_no)
    VALUES (p_name, p_email, p_password, p_role, p_type, p_address, p_contact_no);
END//

DELIMITER ;
