<?php
// WebSocket server to handle real-time updates

// Set error reporting
error_reporting(E_ALL);
set_time_limit(0);
ob_implicit_flush();

// Create WebSocket server
$host = '0.0.0.0'; // Listen on all available network interfaces
$port = 8080;      // WebSocket server port

// Create TCP/IP socket
$socket = socket_create(AF_INET, SOCK_STREAM, SOL_TCP);
// Set socket options to reuse address
socket_set_option($socket, SOL_SOCKET, SO_REUSEADDR, 1);

// Bind socket to specified host and port
if (!socket_bind($socket, $host, $port)) {
    echo "Failed to bind socket: " . socket_strerror(socket_last_error()) . "\n";
    exit;
}

// Start listening for connections
if (!socket_listen($socket)) {
    echo "Failed to listen on socket: " . socket_strerror(socket_last_error()) . "\n";
    exit;
}

echo "WebSocket server running at $host:$port\n";

// Array to store client connections
$clients = [];

// Main loop to handle connections
while (true) {
    // Create a copy of the clients array to be monitored for changes
    $read = $clients;
    $read[] = $socket; // Add the main socket
    $write = $except = null;
    
    // Monitor sockets for activity
    if (socket_select($read, $write, $except, 0) < 1) {
        continue;
    }
    
    // Check if there is a new connection
    if (in_array($socket, $read)) {
        $newSocket = socket_accept($socket);
        $clients[] = $newSocket;
        
        // Remove the listening socket from the read array
        $key = array_search($socket, $read);
        unset($read[$key]);
        
        // Perform WebSocket handshake with the new client
        $headers = socket_read($newSocket, 1024);
        performHandshake($headers, $newSocket);
        
        echo "New client connected\n";
        
        // Send welcome message
        $message = json_encode([
            'type' => 'connection',
            'message' => 'Connected to WebSocket server'
        ]);
        sendMessage($newSocket, $message);
        continue;
    }
    
    // Handle client communication
    foreach ($read as $changedSocket) {
        // Read data from the client
        $data = socket_read($changedSocket, 1024, PHP_BINARY_READ);
        
        // Check if the client disconnected
        if ($data === false || $data === '') {
            // Remove client from the clients array
            $key = array_search($changedSocket, $clients);
            unset($clients[$key]);
            socket_close($changedSocket);
            echo "Client disconnected\n";
            continue;
        }
        
        // Decode the WebSocket frame
        $message = decodeWebSocketFrame($data);
        
        // Process the message if needed
        echo "Received message: $message\n";
    }
}

// Function to perform WebSocket handshake
function performHandshake($headers, $socket) {
    preg_match('/Sec-WebSocket-Key:\s(.*)\r\n/i', $headers, $matches);
    if (isset($matches[1])) {
        $key = $matches[1];
        $acceptKey = base64_encode(sha1($key . '258EAFA5-E914-47DA-95CA-C5AB0DC85B11', true));
        
        $headers = "HTTP/1.1 101 Switching Protocols\r\n";
        $headers .= "Upgrade: websocket\r\n";
        $headers .= "Connection: Upgrade\r\n";
        $headers .= "Sec-WebSocket-Accept: $acceptKey\r\n\r\n";
        
        socket_write($socket, $headers, strlen($headers));
    }
}

// Function to decode WebSocket frame
function decodeWebSocketFrame($data) {
    $length = ord($data[1]) & 127;
    $masks = $length == 126 ? 4 : ($length == 127 ? 10 : 2);
    $dataOffset = 2 + $masks;
    $masked = true;
    
    // Get masks
    $mask = array();
    if ($masked) {
        for ($i = 0; $i < 4; $i++) {
            $mask[$i] = ord($data[$i + $dataOffset - 4]);
        }
    }
    
    // Get data
    $text = '';
    for ($i = $dataOffset; $i < strlen($data); $i++) {
        $text .= $masked ? chr(ord($data[$i]) ^ $mask[($i - $dataOffset) % 4]) : $data[$i];
    }
    
    return $text;
}

// Function to send message to a client
function sendMessage($client, $message) {
    $header = chr(129) . chr(strlen($message));
    socket_write($client, $header . $message, strlen($header . $message));
}

// Function to broadcast message to all clients
function broadcastMessage($message) {
    global $clients;
    
    foreach ($clients as $client) {
        sendMessage($client, $message);
    }
}

// Create a simplified version of the WebSocket server for testing
function createSimpleNotificationEndpoint() {
    $notificationFile = __DIR__ . '/notify_clients.php';
    
    $content = '<?php
// Simple endpoint to notify WebSocket clients
// This can be called from other PHP scripts to broadcast messages

// Add CORS headers
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: POST, GET, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type");

if ($_SERVER["REQUEST_METHOD"] === "POST") {
    $data = file_get_contents("php://input");
    $jsonData = json_decode($data, true);
    
    if (isset($jsonData["message"])) {
        // Write to a notification file that WebSocket clients can check
        file_put_contents(__DIR__ . "/notifications.txt", json_encode($jsonData) . "\n", FILE_APPEND);
        echo json_encode(["status" => "success", "message" => "Notification sent"]);
    } else {
        echo json_encode(["status" => "error", "message" => "Invalid message format"]);
    }
} else {
    // For GET requests, return the latest notification
    if (file_exists(__DIR__ . "/notifications.txt")) {
        $notifications = file_get_contents(__DIR__ . "/notifications.txt");
        $lines = explode("\n", $notifications);
        $latestNotification = end($lines);
        
        if (!empty($latestNotification)) {
            echo $latestNotification;
        } else {
            echo json_encode(["status" => "success", "message" => "No notifications"]);
        }
    } else {
        echo json_encode(["status" => "success", "message" => "No notifications"]);
    }
}
?>';
    
    file_put_contents($notificationFile, $content);
    echo "Created notify_clients.php\n";
}

// Create the notification endpoint
createSimpleNotificationEndpoint();
?> 