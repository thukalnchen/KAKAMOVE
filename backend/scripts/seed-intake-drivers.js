require('dotenv').config({ path: './config.env' });
const bcrypt = require('bcryptjs');
const { pool } = require('../config/database');

const PASSWORD = 'Driver@123';

const drivers = [
  { email: 'driver1@lalamove.com', legacyEmail: 'driver1@intake.test', full_name: 'Nguyễn Văn Anh', phone: '0901234501', vehicle_type: 'bike', vehicle_number: '59A-12301' },
  { email: 'driver2@lalamove.com', legacyEmail: 'driver2@intake.test', full_name: 'Trần Thị Bình', phone: '0902234502', vehicle_type: 'bike', vehicle_number: '59B-23402' },
  { email: 'driver3@lalamove.com', legacyEmail: 'driver3@intake.test', full_name: 'Lê Văn Cường', phone: '0903234503', vehicle_type: 'bike', vehicle_number: '59C-34503' },
  { email: 'driver9@lalamove.com', legacyEmail: 'driver9@intake.test', full_name: 'Ngô Văn Inh', phone: '0909234509', vehicle_type: 'van_500', vehicle_number: '51I-90109' },
  { email: 'driver10@lalamove.com', legacyEmail: 'driver10@intake.test', full_name: 'Lý Thị Kim', phone: '0910234510', vehicle_type: 'van_500', vehicle_number: '51K-01210' },
  { email: 'driver11@lalamove.com', legacyEmail: 'driver11@intake.test', full_name: 'Phan Văn Long', phone: '0911234511', vehicle_type: 'van_750', vehicle_number: '51L-12311' },
  { email: 'driver12@lalamove.com', legacyEmail: 'driver12@intake.test', full_name: 'Vũ Thị Mai', phone: '0912234512', vehicle_type: 'van', vehicle_number: '51M-23412' },
  { email: 'driver13@lalamove.com', legacyEmail: 'driver13@intake.test', full_name: 'Đinh Văn Nam', phone: '0913234513', vehicle_type: 'truck_500', vehicle_number: '51N-34513' },
  { email: 'driver14@lalamove.com', legacyEmail: 'driver14@intake.test', full_name: 'Hồ Thị Oanh', phone: '0914234514', vehicle_type: 'truck', vehicle_number: '51O-45614' },
  { email: 'driver15@lalamove.com', legacyEmail: 'driver15@intake.test', full_name: 'Mai Văn Phúc', phone: '0915234515', vehicle_type: 'car', vehicle_number: '51P-56715' },
];

async function upsertShipperProfile(client, userId, driver) {
  await client.query(
    `INSERT INTO shipper_profiles (
       user_id, vehicle_type, vehicle_plate, driver_license_number,
       identity_card_number, approved_at
     ) VALUES ($1, $2, $3, $4, $5, NOW())
     ON CONFLICT (user_id) DO UPDATE SET
       vehicle_type = EXCLUDED.vehicle_type,
       vehicle_plate = EXCLUDED.vehicle_plate,
       approved_at = COALESCE(shipper_profiles.approved_at, NOW()),
       updated_at = CURRENT_TIMESTAMP`,
    [
      userId,
      driver.vehicle_type,
      driver.vehicle_number,
      `GPLX-${driver.vehicle_number}`,
      `CCCD-${userId}`,
    ]
  );
}

async function main() {
  const hashedPassword = await bcrypt.hash(PASSWORD, 12);
  const client = await pool.connect();

  try {
    await client.query('BEGIN');

    await client.query(`ALTER TABLE users ADD COLUMN IF NOT EXISTS vehicle_type VARCHAR(50)`);
    await client.query(`ALTER TABLE users ADD COLUMN IF NOT EXISTS vehicle_number VARCHAR(50)`);
    await client.query(`ALTER TABLE users ADD COLUMN IF NOT EXISTS vehicle_registration VARCHAR(50)`);

    // Migrate legacy @intake.test emails in place (keeps shipper_id on orders)
    for (const driver of drivers) {
      await client.query(
        `UPDATE users SET email = $1 WHERE email = $2`,
        [driver.email, driver.legacyEmail]
      );
    }

    for (const driver of drivers) {
      const existing = await client.query(
        'SELECT id FROM users WHERE email = $1',
        [driver.email]
      );

      let userId;

      if (existing.rows.length > 0) {
        userId = existing.rows[0].id;
        await client.query(
          `UPDATE users
           SET password = $1,
               full_name = $2,
               phone = $3,
               role = 'shipper',
               status = 'active',
               vehicle_type = $4,
               vehicle_number = $5,
               vehicle_registration = $5,
               updated_at = CURRENT_TIMESTAMP
           WHERE email = $6`,
          [
            hashedPassword,
            driver.full_name,
            driver.phone,
            driver.vehicle_type,
            driver.vehicle_number,
            driver.email,
          ]
        );
        console.log(`Updated shipper: ${driver.email}`);
      } else {
        const inserted = await client.query(
          `INSERT INTO users (
             email, password, full_name, phone, role, status,
             vehicle_type, vehicle_number, vehicle_registration
           ) VALUES ($1, $2, $3, $4, 'shipper', 'active', $5, $6, $6)
           RETURNING id`,
          [
            driver.email,
            hashedPassword,
            driver.full_name,
            driver.phone,
            driver.vehicle_type,
            driver.vehicle_number,
          ]
        );
        userId = inserted.rows[0].id;
        console.log(`Created shipper: ${driver.email}`);
      }

      await upsertShipperProfile(client, userId, driver);
    }

    await client.query('COMMIT');

    console.log('\n=== App giao hang (app_giaohang) ===');
    console.log('Email:    driver1@lalamove.com');
    console.log(`Password: ${PASSWORD}`);
  } catch (error) {
    await client.query('ROLLBACK');
    console.error('Error:', error.message);
    process.exit(1);
  } finally {
    client.release();
    await pool.end();
  }
}

main();
