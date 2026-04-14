const express = require('express');
const mysql = require('mysql2');
const cors = require('cors');
const bodyParser = require('body-parser');
require('dotenv').config();

const app = express();

// Middleware
app.use(cors());
app.use(bodyParser.json());

// MySQL Connection
const db = mysql.createConnection({
  host: 'localhost',
  user: 'root',
  password: 'Vikram@2005',
  database: 'hospital_database'
});

db.connect((err) => {
  if (err) {
    console.error('Error connecting to MySQL:', err);
    return;
  }
  console.log('Connected to MySQL database');
});

// Routes

// Get all patients
app.get('/api/patients', (req, res) => {
  const query = 'SELECT * FROM patients';
  db.query(query, (err, results) => {
    if (err) {
      res.status(500).json({ error: err.message });
      return;
    }
    res.json(results);
  });
});

// Get patient by ID
app.get('/api/patients/:id', (req, res) => {
  const query = 'SELECT * FROM patients WHERE patient_id = ?';
  db.query(query, [req.params.id], (err, results) => {
    if (err) {
      res.status(500).json({ error: err.message });
      return;
    }
    if (results.length === 0) {
      res.status(404).json({ message: 'Patient not found' });
      return;
    }
    res.json(results[0]);
  });
});

// Create new patient
app.post('/api/patients', (req, res) => {
  const {
    patient_id,
    name,
    phone,
    gender,
    age,
    weight,
    blood_pressure,
    temperature,
    pulse_rate,
    respiratory_rate,
    diagnosis,
    is_emergency
  } = req.body;

  const query = `
    INSERT INTO patients (
      patient_id, name, phone, gender, age, weight,
      blood_pressure, temperature, pulse_rate,
      respiratory_rate, diagnosis, is_emergency
    ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
  `;

  const values = [
    patient_id,
    name,
    phone,
    gender,
    age,
    weight,
    blood_pressure,
    temperature,
    pulse_rate,
    respiratory_rate,
    diagnosis,
    is_emergency
  ];

  db.query(query, values, (err, result) => {
    if (err) {
      res.status(500).json({ error: err.message });
      return;
    }
    res.status(201).json({
      message: 'Patient created successfully',
      patientId: result.insertId
    });
  });
});

// Update patient
app.put('/api/patients/:id', (req, res) => {
  const patientId = req.params.id;
  const updateData = req.body;
  
  const query = 'UPDATE patients SET ? WHERE patient_id = ?';
  db.query(query, [updateData, patientId], (err, result) => {
    if (err) {
      res.status(500).json({ error: err.message });
      return;
    }
    if (result.affectedRows === 0) {
      res.status(404).json({ message: 'Patient not found' });
      return;
    }
    res.json({ message: 'Patient updated successfully' });
  });
});

// Delete patient
app.delete('/api/patients/:id', (req, res) => {
  const query = 'DELETE FROM patients WHERE patient_id = ?';
  db.query(query, [req.params.id], (err, result) => {
    if (err) {
      res.status(500).json({ error: err.message });
      return;
    }
    if (result.affectedRows === 0) {
      res.status(404).json({ message: 'Patient not found' });
      return;
    }
    res.json({ message: 'Patient deleted successfully' });
  });
});

// Get all tables in the database
app.get('/api/tables', (req, res) => {
  const query = 'SHOW TABLES';
  db.query(query, (err, results) => {
    if (err) {
      res.status(500).json({ error: err.message });
      return;
    }
    res.json(results);
  });
});

// Get table structure
app.get('/api/tables/:tableName', (req, res) => {
  const query = 'DESCRIBE ??';
  db.query(query, [req.params.tableName], (err, results) => {
    if (err) {
      res.status(500).json({ error: err.message });
      return;
    }
    res.json(results);
  });
});

const PORT = process.env.PORT || 3000;
app.listen(PORT, () => {
  console.log(`Server is running on port ${PORT}`);
}); 