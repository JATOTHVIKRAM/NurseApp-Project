const mysql = require('mysql2');

const db = mysql.createConnection({
  host: 'localhost',
  user: 'root',
  password: 'Vikram@2005',
  database: 'hospital_database'  // Changed to your actual database name
});

db.connect((err) => {
  if (err) {
    console.error('Error connecting to MySQL:', err);
    return;
  }
  console.log('Connected to MySQL database');

  // Query to show all tables
  db.query('SHOW TABLES', (err, tables) => {
    if (err) {
      console.error('Error fetching tables:', err);
      return;
    }
    console.log('Tables in database:');
    console.log(tables);

    // For each table, show its structure
    tables.forEach(tableObj => {
      const tableName = tableObj[Object.keys(tableObj)[0]];
      db.query(`DESCRIBE ${tableName}`, (err, columns) => {
        if (err) {
          console.error(`Error describing table ${tableName}:`, err);
          return;
        }
        console.log(`\nStructure of table ${tableName}:`);
        console.log(columns);
      });
    });
  });
}); 