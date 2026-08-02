require('dotenv').config({ path: './config.env' });
const { pool } = require('../config/database');

async function main() {
  const client = await pool.connect();
  try {
    await client.query(`ALTER TABLE users ADD COLUMN IF NOT EXISTS vehicle_type VARCHAR(50)`);
    await client.query(`ALTER TABLE users ADD COLUMN IF NOT EXISTS vehicle_number VARCHAR(50)`);
    await client.query(`ALTER TABLE users ADD COLUMN IF NOT EXISTS vehicle_registration VARCHAR(50)`);
    console.log('Added vehicle_type, vehicle_number, vehicle_registration to users table');
  } finally {
    client.release();
    await pool.end();
  }
}

main().catch((err) => {
  console.error(err.message);
  process.exit(1);
});
