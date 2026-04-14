-- Create the database
CREATE DATABASE IF NOT EXISTS hospital;
USE hospital;

-- Create administrators table
CREATE TABLE administrators (
    admin_id INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    phone VARCHAR(15) NOT NULL,
    username VARCHAR(50) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- Create completed_patients table
CREATE TABLE completed_patients (
    id INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    patient_id INT,
    completed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Create doctors table
CREATE TABLE doctors (
    doctor_id INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    admin_id INT,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    phone BIGINT NOT NULL,
    gender ENUM('Male', 'Female', 'Other'),
    date_of_birth DATE NOT NULL,
    profile_picture VARCHAR(255),
    license_number VARCHAR(50) NOT NULL,
    specialization VARCHAR(100),
    years_of_experience INT NOT NULL,
    qualifications TEXT NOT NULL,
    username VARCHAR(50) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (admin_id) REFERENCES administrators(admin_id)
);

-- Create nurses table
CREATE TABLE nurses (
    nurse_id INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    admin_id INT,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    phone BIGINT NOT NULL,
    gender ENUM('Male', 'Female', 'Other'),
    date_of_birth DATE NOT NULL,
    profile_picture VARCHAR(255),
    license_number VARCHAR(50) NOT NULL,
    specialization VARCHAR(100),
    training_institute VARCHAR(100) NOT NULL,
    nursing_qualifications TEXT NOT NULL,
    years_of_experience INT NOT NULL,
    username VARCHAR(50) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (admin_id) REFERENCES administrators(admin_id)
);

-- Create patients table
CREATE TABLE patients (
    patient_id INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    gender ENUM('Male', 'Female', 'Other') NOT NULL,
    visited_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- Create patient_history table
CREATE TABLE patient_history (
    history_id INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    patient_id INT NOT NULL,
    phone_number BIGINT NOT NULL,
    age INT NOT NULL,
    weight DECIMAL(5,2),
    blood_pressure VARCHAR(20),
    temperature DECIMAL(4,2),
    pulse_rate INT,
    respiratory_rate INT,
    diagnosis TEXT,
    visited_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (patient_id) REFERENCES patients(patient_id)
);

-- Create prescription table
CREATE TABLE prescription (
    id INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    patient_id INT,
    prescription_text TEXT NOT NULL,
    prescribed_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (patient_id) REFERENCES patients(patient_id)
);

-- Add foreign key to completed_patients table
ALTER TABLE completed_patients
ADD FOREIGN KEY (patient_id) REFERENCES patients(patient_id); 