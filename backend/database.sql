CREATE DATABASE IF NOT EXISTS hospital_databse;
USE hospital_databse;

CREATE TABLE IF NOT EXISTS patients (
  id INT AUTO_INCREMENT PRIMARY KEY,
  patient_id VARCHAR(50) UNIQUE NOT NULL,
  name VARCHAR(100) NOT NULL,
  phone VARCHAR(20) NOT NULL,
  gender ENUM('Male', 'Female', 'Other') NOT NULL,
  age INT NOT NULL,
  weight DECIMAL(5,2),
  blood_pressure VARCHAR(20),
  temperature DECIMAL(4,1),
  pulse_rate INT,
  respiratory_rate INT,
  diagnosis TEXT,
  is_emergency BOOLEAN DEFAULT FALSE,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
); 