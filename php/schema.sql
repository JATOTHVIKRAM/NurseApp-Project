-- Create database
CREATE DATABASE IF NOT EXISTS nurse_module;
USE nurse_module;

-- Create patients table
CREATE TABLE IF NOT EXISTS patients (
    id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    gender VARCHAR(10) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Create patient_history table
CREATE TABLE IF NOT EXISTS patient_history (
    id INT PRIMARY KEY AUTO_INCREMENT,
    patient_id INT NOT NULL,
    phone_number VARCHAR(15),
    age INT,
    weight DECIMAL(5,2),
    blood_pressure VARCHAR(20),
    temperature DECIMAL(4,2),
    pulse_rate INT,
    respiratory_rate INT,
    diagnosis TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (patient_id) REFERENCES patients(id)
);

-- Create visits table
CREATE TABLE IF NOT EXISTS visits (
    id INT AUTO_INCREMENT PRIMARY KEY,
    patient_id VARCHAR(50) NOT NULL,
    date DATETIME NOT NULL,
    blood_pressure VARCHAR(20) NOT NULL,
    temperature DECIMAL(5,2) NOT NULL,
    pulse_rate INT NOT NULL,
    respiratory_rate INT NOT NULL,
    weight DECIMAL(5,2) NOT NULL,
    diagnosis TEXT NOT NULL,
    prescription TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (patient_id) REFERENCES patients(id) ON DELETE CASCADE
);

-- Create indexes
CREATE INDEX idx_patient_phone ON patients(phone);
CREATE INDEX idx_visit_patient ON visits(patient_id);
CREATE INDEX idx_visit_date ON visits(date); 