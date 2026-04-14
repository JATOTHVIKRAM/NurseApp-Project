<?php
// Prevent any unwanted output
ob_clean();

header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: GET, POST, PUT, DELETE, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type');
header('Content-Type: application/json');

// Handle preflight requests
if ($_SERVER['REQUEST_METHOD'] == 'OPTIONS') {
    http_response_code(200);
    exit();
}

require_once('config.php');

// Create connection
$conn = new mysqli($servername, $username, $password, $dbname);

// Check connection
if ($conn->connect_error) {
    http_response_code(500);
    echo json_encode(['error' => 'Connection failed: ' . $conn->connect_error]);
    exit();
}

if ($_SERVER['REQUEST_METHOD'] == 'POST') {
    // Get the raw POST data
    $json = file_get_contents('php://input');
    $data = json_decode($json, true);
    
    if (json_last_error() !== JSON_ERROR_NONE) {
        http_response_code(400);
        echo json_encode(['error' => 'Invalid JSON data']);
        exit();
    }
    
    // Start transaction
    $conn->begin_transaction();
    
    try {
        if (isset($data['patient_id']) && !empty($data['patient_id'])) {
            // Scenario 1: Patient ID is provided - only insert into patient_history
            $stmt = $conn->prepare("INSERT INTO patient_history (
                patient_id, phone_number, age, weight, blood_pressure, 
                temperature, pulse_rate, respiratory_rate, diagnosis
            ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)");
            
            $stmt->bind_param("isidsdids", 
                $data['patient_id'],
                $data['phone_number'],
                $data['age'],
                $data['weight'],
                $data['blood_pressure'],
                $data['temperature'],
                $data['pulse_rate'],
                $data['respiratory_rate'],
                $data['diagnosis']
            );
            
            if (!$stmt->execute()) {
                throw new Exception("Error inserting into patient_history: " . $stmt->error);
            }
            
            $response = [
                'success' => true, 
                'patient_id' => $data['patient_id'],
                'message' => 'Patient history updated successfully'
            ];
        } else {
            // Scenario 2: No patient ID - insert into patients first, then patient_history
            // Insert into patients table
            $stmt1 = $conn->prepare("INSERT INTO patients (name, gender) VALUES (?, ?)");
            $stmt1->bind_param("ss", $data['name'], $data['gender']);
            
            if (!$stmt1->execute()) {
                throw new Exception("Error inserting into patients: " . $stmt1->error);
            }
            
            $patient_id = $conn->insert_id;
            
            // Insert into patient_history
            $stmt2 = $conn->prepare("INSERT INTO patient_history (
                patient_id, phone_number, age, weight, blood_pressure, 
                temperature, pulse_rate, respiratory_rate, diagnosis
            ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)");
            
            $stmt2->bind_param("isidsdids",
                $patient_id,
                $data['phone_number'],
                $data['age'],
                $data['weight'],
                $data['blood_pressure'],
                $data['temperature'],
                $data['pulse_rate'],
                $data['respiratory_rate'],
                $data['diagnosis']
            );
            
            if (!$stmt2->execute()) {
                throw new Exception("Error inserting into patient_history: " . $stmt2->error);
            }
            
            $response = [
                'success' => true, 
                'patient_id' => $patient_id,
                'message' => 'New patient registered successfully'
            ];
        }
        
        // Commit transaction
        $conn->commit();
        echo json_encode($response);
        
    } catch (Exception $e) {
        // Rollback transaction on error
        $conn->rollback();
        http_response_code(500);
        echo json_encode(['error' => $e->getMessage()]);
    }
} elseif ($_SERVER['REQUEST_METHOD'] == 'GET') {
    // Handle GET request to fetch patients
    $sql = "SELECT p.*, ph.* FROM patients p 
            LEFT JOIN (
                SELECT patient_id, 
                       MAX(created_at) as latest_visit
                FROM patient_history
                GROUP BY patient_id
            ) latest ON p.id = latest.patient_id
            LEFT JOIN patient_history ph ON latest.patient_id = ph.patient_id 
                AND latest.latest_visit = ph.created_at
            ORDER BY ph.created_at DESC";
            
    $result = $conn->query($sql);
    
    if ($result === FALSE) {
        http_response_code(500);
        echo json_encode(['error' => 'Error fetching patients: ' . $conn->error]);
        exit();
    }
    
    $patients = [];
    while ($row = $result->fetch_assoc()) {
        $patients[] = $row;
    }
    
    echo json_encode($patients);
}

$conn->close();
?>