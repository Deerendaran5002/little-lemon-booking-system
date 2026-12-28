-- Little Lemon booking database. Target: MySQL 8.0+
CREATE DATABASE IF NOT EXISTS little_lemon;
USE little_lemon;

CREATE TABLE IF NOT EXISTS Customers (
  customer_id INT AUTO_INCREMENT PRIMARY KEY,
  first_name VARCHAR(100) NOT NULL,
  last_name VARCHAR(100) NOT NULL,
  email VARCHAR(255) NOT NULL UNIQUE,
  phone VARCHAR(30)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS DiningTables (
  table_id INT PRIMARY KEY,
  capacity TINYINT UNSIGNED NOT NULL,
  CHECK (capacity BETWEEN 1 AND 20)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS Bookings (
  booking_id INT AUTO_INCREMENT PRIMARY KEY,
  customer_id INT NOT NULL,
  table_id INT NOT NULL,
  booking_date DATE NOT NULL,
  booking_time TIME NOT NULL,
  guests TINYINT UNSIGNED NOT NULL,
  status ENUM('BOOKED','CANCELLED','COMPLETED') NOT NULL DEFAULT 'BOOKED',
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_booking_customer FOREIGN KEY (customer_id) REFERENCES Customers(customer_id),
  CONSTRAINT fk_booking_table FOREIGN KEY (table_id) REFERENCES DiningTables(table_id),
  CONSTRAINT uq_table_slot UNIQUE (table_id, booking_date, booking_time),
  CHECK (guests BETWEEN 1 AND 20),
  INDEX ix_booking_date_status (booking_date, status)
) ENGINE=InnoDB;

DELIMITER $$
DROP PROCEDURE IF EXISTS GetMaxQuantity$$
CREATE PROCEDURE GetMaxQuantity()
BEGIN
  SELECT COALESCE(MAX(guests), 0) AS max_guests FROM Bookings WHERE status = 'BOOKED';
END$$

DROP PROCEDURE IF EXISTS ManageBooking$$
CREATE PROCEDURE ManageBooking(IN p_booking_id INT)
BEGIN
  SELECT b.booking_id, b.booking_date, b.booking_time, b.guests, b.status,
         c.customer_id, CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
         t.table_id, t.capacity
  FROM Bookings b JOIN Customers c USING (customer_id) JOIN DiningTables t USING (table_id)
  WHERE b.booking_id = p_booking_id;
END$$

DROP PROCEDURE IF EXISTS UpdateBooking$$
CREATE PROCEDURE UpdateBooking(IN p_booking_id INT, IN p_date DATE, IN p_time TIME, IN p_guests TINYINT)
BEGIN
  DECLARE v_capacity TINYINT UNSIGNED;
  DECLARE v_table_id INT;
  DECLARE v_status VARCHAR(20);
  SELECT table_id, status INTO v_table_id, v_status FROM Bookings WHERE booking_id = p_booking_id;
  IF v_table_id IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Booking not found'; END IF;
  IF v_status <> 'BOOKED' THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Only active bookings can be updated'; END IF;
  SELECT capacity INTO v_capacity FROM DiningTables WHERE table_id = v_table_id;
  IF p_guests < 1 OR p_guests > v_capacity THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Guest count exceeds table capacity'; END IF;
  UPDATE Bookings SET booking_date=p_date, booking_time=p_time, guests=p_guests WHERE booking_id=p_booking_id;
  SELECT 'Booking updated' AS message;
END$$

DROP PROCEDURE IF EXISTS AddBooking$$
CREATE PROCEDURE AddBooking(IN p_customer_id INT, IN p_table_id INT, IN p_date DATE, IN p_time TIME, IN p_guests TINYINT)
BEGIN
  DECLARE v_capacity TINYINT UNSIGNED;
  SELECT capacity INTO v_capacity FROM DiningTables WHERE table_id=p_table_id;
  IF v_capacity IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Table not found'; END IF;
  IF p_guests < 1 OR p_guests > v_capacity THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Guest count exceeds table capacity'; END IF;
  INSERT INTO Bookings(customer_id, table_id, booking_date, booking_time, guests)
  VALUES(p_customer_id, p_table_id, p_date, p_time, p_guests);
  SELECT LAST_INSERT_ID() AS booking_id, 'Booking added' AS message;
END$$

DROP PROCEDURE IF EXISTS CancelBooking$$
CREATE PROCEDURE CancelBooking(IN p_booking_id INT)
BEGIN
  UPDATE Bookings SET status='CANCELLED' WHERE booking_id=p_booking_id AND status='BOOKED';
  IF ROW_COUNT() = 0 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Active booking not found'; END IF;
  SELECT 'Booking cancelled' AS message;
END$$
DELIMITER ;

-- Starter tables (optional): run once on an empty database.
INSERT IGNORE INTO DiningTables(table_id, capacity) VALUES (1,2),(2,2),(3,4),(4,4),(5,6),(6,8);
