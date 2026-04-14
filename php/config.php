<?php
// Prevent any unwanted output
ob_clean();

// Database configuration
$host = 'localhost';
$db_user = 'root';
$db_password = 'Vikram@2005';
$db_name = 'hospital_database';

// Enable error reporting for debugging
error_reporting(E_ALL);
ini_set('display_errors', 0); // Disable display errors, we'll handle them ourselves

// Create connection
$conn = new mysqli($host, $db_user, $db_password, $db_name);

if ($conn->connect_error) {
    die("Connection failed: " . $conn->connect_error);
}

// Set headers for API responses
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: POST, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type');
header('Content-Type: application/json');
?> 