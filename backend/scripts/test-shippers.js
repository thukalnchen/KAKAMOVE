require('dotenv').config({ path: require('path').join(__dirname, '../config.env') });
const { Pool } = require('pg');

const pool = new Pool({
  host: process.env.DB_HOST || 'localhost',
  port: process.env.DB_PORT || 5432,
  database: process.env.DB_NAME || 'food_delivery_db',
  user: process.env.DB_USER || 'postgres',
  password: process.env.DB_PASSWORD || 'password'
});

async function testShippers() {
  try {
    console.log('Testing shippers query...\n');
    
    const result = await pool.query(`
      SELECT 
        u.id,
        u.full_name,
        u.email,
        u.phone,
        u.address,
        u.status,
        u.created_at,
        sp.vehicle_type,
        sp.vehicle_plate,
        sp.driver_license_number,
        sp.identity_card_number
      FROM users u
      LEFT JOIN shipper_profiles sp ON sp.user_id = u.id
      WHERE u.role = 'shipper'
      ORDER BY u.created_at DESC
      LIMIT 5
    `);
    
    console.log(`Found ${result.rows.length} shippers:`);
    console.log(JSON.stringify(result.rows, null, 2));
    
  } catch (error) {
    console.error('Error:', error.message);
  } finally {
    await pool.end();
  }
}

testShippers();
