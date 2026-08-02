const { Pool } = require('pg');

const pool = new Pool({
  host: process.env.DB_HOST || 'localhost',
  port: process.env.DB_PORT || 5432,
  database: process.env.DB_NAME || 'food_delivery_db',
  user: process.env.DB_USER || 'postgres',
  password: process.env.DB_PASSWORD || 'password',
  max: 20,
  idleTimeoutMillis: 30000,
  connectionTimeoutMillis: 2000,
});

// Test database connection
const connectDB = async () => {
  try {
    const client = await pool.connect();
    console.log('✅ Connected to PostgreSQL database');
    client.release();
    
    // Create tables if they don't exist
    await createTables();
  } catch (error) {
    console.error('❌ Database connection failed:', error.message);
    throw error;
  }
};

// Create database tables
const createTables = async () => {
  try {
    // Users table
    await pool.query(`
      CREATE TABLE IF NOT EXISTS users (
        id SERIAL PRIMARY KEY,
        email VARCHAR(255) UNIQUE NOT NULL,
        password VARCHAR(255) NOT NULL,
        full_name VARCHAR(255) NOT NULL,
        phone VARCHAR(20),
        address TEXT,
        role VARCHAR(20) DEFAULT 'customer',
        status VARCHAR(20) DEFAULT 'active',
        fcm_token TEXT,
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
        updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
      )
    `);

    // Shipper profiles table
    await pool.query(`
      CREATE TABLE IF NOT EXISTS shipper_profiles (
        id SERIAL PRIMARY KEY,
        user_id INTEGER UNIQUE REFERENCES users(id) ON DELETE CASCADE,
        vehicle_type VARCHAR(50),
        vehicle_plate VARCHAR(20),
        driver_license_number VARCHAR(50),
        identity_card_number VARCHAR(50),
        notes TEXT,
        approved_at TIMESTAMP,
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
        updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
      )
    `);

    // Driver vehicle fields on users table
    await pool.query(`
      DO $$ 
      BEGIN
        BEGIN
          ALTER TABLE users ADD COLUMN vehicle_type VARCHAR(50);
        EXCEPTION
          WHEN duplicate_column THEN NULL;
        END;

        BEGIN
          ALTER TABLE users ADD COLUMN vehicle_number VARCHAR(50);
        EXCEPTION
          WHEN duplicate_column THEN NULL;
        END;

        BEGIN
          ALTER TABLE users ADD COLUMN vehicle_registration VARCHAR(50);
        EXCEPTION
          WHEN duplicate_column THEN NULL;
        END;
      END $$;
    `);

    // Add columns for "forgot password" OTP flow (hashed OTP + expiry)
    await pool.query(`
      DO $$
      BEGIN
        BEGIN
          ALTER TABLE users ADD COLUMN reset_password_otp VARCHAR(255);
        EXCEPTION
          WHEN duplicate_column THEN NULL;
        END;

        BEGIN
          ALTER TABLE users ADD COLUMN reset_password_expires TIMESTAMP;
        EXCEPTION
          WHEN duplicate_column THEN NULL;
        END;
      END $$;
    `);

    // Delivery areas table
    await pool.query(`
      CREATE TABLE IF NOT EXISTS delivery_areas (
        id SERIAL PRIMARY KEY,
        name VARCHAR(255) NOT NULL,
        code VARCHAR(50) UNIQUE NOT NULL,
        description TEXT,
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
        updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
      )
    `);

    // Orders table
    await pool.query(`
      CREATE TABLE IF NOT EXISTS orders (
        id SERIAL PRIMARY KEY,
        order_number VARCHAR(50) UNIQUE NOT NULL,
        user_id INTEGER REFERENCES users(id) ON DELETE CASCADE,
        shipper_id INTEGER REFERENCES users(id),
        restaurant_name VARCHAR(255),
        items JSONB,
        total_amount DECIMAL(10,2) NOT NULL,
        delivery_fee DECIMAL(10,2) DEFAULT 0,
        status VARCHAR(50) DEFAULT 'pending',
        delivery_address TEXT NOT NULL,
        delivery_lat DECIMAL(10,7),
        delivery_lng DECIMAL(10,7),
        delivery_phone VARCHAR(20),
        pickup_address TEXT,
        pickup_lat DECIMAL(10,7),
        pickup_lng DECIMAL(10,7),
        recipient_name VARCHAR(255),
        recipient_phone VARCHAR(20),
        distance DECIMAL(10,2),
        duration VARCHAR(50),
        services JSONB DEFAULT '[]'::jsonb,
        base_fare DECIMAL(10,2),
        service_fee DECIMAL(10,2) DEFAULT 0,
        notes TEXT,
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
        updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
      )
    `);

    // Add cancellation columns if they don't exist
    await pool.query(`
      DO $$ 
      BEGIN
        BEGIN
          ALTER TABLE orders ADD COLUMN cancellation_reason TEXT;
        EXCEPTION
          WHEN duplicate_column THEN NULL;
        END;
        
        BEGIN
          ALTER TABLE orders ADD COLUMN cancellation_type VARCHAR(50);
        EXCEPTION
          WHEN duplicate_column THEN NULL;
        END;
        
        BEGIN
          ALTER TABLE orders ADD COLUMN cancelled_at TIMESTAMP;
        EXCEPTION
          WHEN duplicate_column THEN NULL;
        END;
        
        BEGIN
          ALTER TABLE orders ADD COLUMN cancelled_by INTEGER REFERENCES users(id);
        EXCEPTION
          WHEN duplicate_column THEN NULL;
        END;
        
        BEGIN
          ALTER TABLE orders ADD COLUMN payment_status VARCHAR(50) DEFAULT 'pending';
        EXCEPTION
          WHEN duplicate_column THEN NULL;
        END;
        
        BEGIN
          ALTER TABLE orders ADD COLUMN payment_method VARCHAR(50);
        EXCEPTION
          WHEN duplicate_column THEN NULL;
        END;
        
        BEGIN
          ALTER TABLE orders ADD COLUMN refund_status VARCHAR(50);
        EXCEPTION
          WHEN duplicate_column THEN NULL;
        END;
        
        BEGIN
          ALTER TABLE orders ADD COLUMN refund_initiated_at TIMESTAMP;
        EXCEPTION
          WHEN duplicate_column THEN NULL;
        END;
        
        BEGIN
          ALTER TABLE orders ADD COLUMN pickup_address TEXT;
        EXCEPTION
          WHEN duplicate_column THEN NULL;
        END;
        
        BEGIN
          ALTER TABLE orders ADD COLUMN pickup_lat DECIMAL(10,7);
        EXCEPTION
          WHEN duplicate_column THEN NULL;
        END;
        
        BEGIN
          ALTER TABLE orders ADD COLUMN pickup_lng DECIMAL(10,7);
        EXCEPTION
          WHEN duplicate_column THEN NULL;
        END;
        
        BEGIN
          ALTER TABLE orders ADD COLUMN delivery_lat DECIMAL(10,7);
        EXCEPTION
          WHEN duplicate_column THEN NULL;
        END;
        
        BEGIN
          ALTER TABLE orders ADD COLUMN delivery_lng DECIMAL(10,7);
        EXCEPTION
          WHEN duplicate_column THEN NULL;
        END;
        
        BEGIN
          ALTER TABLE orders ADD COLUMN shipper_id INTEGER REFERENCES users(id);
        EXCEPTION
          WHEN duplicate_column THEN NULL;
        END;
        
        BEGIN
          ALTER TABLE orders ADD COLUMN vehicle_type VARCHAR(50);
        EXCEPTION
          WHEN duplicate_column THEN NULL;
        END;
        
        BEGIN
          ALTER TABLE orders ADD COLUMN recipient_name VARCHAR(255);
        EXCEPTION
          WHEN duplicate_column THEN NULL;
        END;
        
        BEGIN
          ALTER TABLE orders ADD COLUMN recipient_phone VARCHAR(20);
        EXCEPTION
          WHEN duplicate_column THEN NULL;
        END;
        
        BEGIN
          ALTER TABLE orders ADD COLUMN distance DECIMAL(10,2);
        EXCEPTION
          WHEN duplicate_column THEN NULL;
        END;
        
        BEGIN
          ALTER TABLE orders ADD COLUMN duration VARCHAR(50);
        EXCEPTION
          WHEN duplicate_column THEN NULL;
        END;
        
        BEGIN
          ALTER TABLE orders ADD COLUMN services JSONB DEFAULT '[]'::jsonb;
        EXCEPTION
          WHEN duplicate_column THEN NULL;
        END;
        
        BEGIN
          ALTER TABLE orders ADD COLUMN base_fare DECIMAL(10,2);
        EXCEPTION
          WHEN duplicate_column THEN NULL;
        END;
        
        BEGIN
          ALTER TABLE orders ADD COLUMN service_fee DECIMAL(10,2) DEFAULT 0;
        EXCEPTION
          WHEN duplicate_column THEN NULL;
        END;
        
        BEGIN
          ALTER TABLE users ADD COLUMN status VARCHAR(20) DEFAULT 'active';
        EXCEPTION
          WHEN duplicate_column THEN NULL;
        END;
        
        -- Warehouse intake fields
        BEGIN
          ALTER TABLE orders ADD COLUMN package_size VARCHAR(50);
        EXCEPTION
          WHEN duplicate_column THEN NULL;
        END;
        
        BEGIN
          ALTER TABLE orders ADD COLUMN package_type VARCHAR(50);
        EXCEPTION
          WHEN duplicate_column THEN NULL;
        END;
        
        BEGIN
          ALTER TABLE orders ADD COLUMN weight DECIMAL(10,2);
        EXCEPTION
          WHEN duplicate_column THEN NULL;
        END;
        
        BEGIN
          ALTER TABLE orders ADD COLUMN description TEXT;
        EXCEPTION
          WHEN duplicate_column THEN NULL;
        END;
        
        BEGIN
          ALTER TABLE orders ADD COLUMN images JSONB;
        EXCEPTION
          WHEN duplicate_column THEN NULL;
        END;
        
        BEGIN
          ALTER TABLE orders ADD COLUMN warehouse_id INTEGER;
        EXCEPTION
          WHEN duplicate_column THEN NULL;
        END;
        
        BEGIN
          ALTER TABLE orders ADD COLUMN warehouse_name VARCHAR(255);
        EXCEPTION
          WHEN duplicate_column THEN NULL;
        END;
        
        BEGIN
          ALTER TABLE orders ADD COLUMN intake_staff_id INTEGER REFERENCES users(id);
        EXCEPTION
          WHEN duplicate_column THEN NULL;
        END;
        
        BEGIN
          ALTER TABLE orders ADD COLUMN intake_staff_name VARCHAR(255);
        EXCEPTION
          WHEN duplicate_column THEN NULL;
        END;
        
        BEGIN
          ALTER TABLE orders ADD COLUMN received_at TIMESTAMP;
        EXCEPTION
          WHEN duplicate_column THEN NULL;
        END;

        BEGIN
          ALTER TABLE orders ADD COLUMN classified_at TIMESTAMP;
        EXCEPTION
          WHEN duplicate_column THEN NULL;
        END;

        BEGIN
          ALTER TABLE orders ADD COLUMN zone VARCHAR(20);
        EXCEPTION
          WHEN duplicate_column THEN NULL;
        END;

        BEGIN
          ALTER TABLE orders ADD COLUMN recommended_vehicle VARCHAR(20);
        EXCEPTION
          WHEN duplicate_column THEN NULL;
        END;
        
        BEGIN
          ALTER TABLE users ADD COLUMN fcm_token TEXT;
        EXCEPTION
          WHEN duplicate_column THEN NULL;
        END;

        -- Lalamove-style delivery order fields (customer app: createOrder)
        BEGIN
          ALTER TABLE orders ADD COLUMN customer_estimated_size VARCHAR(20);
        EXCEPTION
          WHEN duplicate_column THEN NULL;
        END;

        BEGIN
          ALTER TABLE orders ADD COLUMN customer_requested_vehicle VARCHAR(20);
        EXCEPTION
          WHEN duplicate_column THEN NULL;
        END;

        BEGIN
          ALTER TABLE orders ADD COLUMN sender_name VARCHAR(255);
        EXCEPTION
          WHEN duplicate_column THEN NULL;
        END;

        BEGIN
          ALTER TABLE orders ADD COLUMN sender_phone VARCHAR(20);
        EXCEPTION
          WHEN duplicate_column THEN NULL;
        END;

        BEGIN
          ALTER TABLE orders ADD COLUMN receiver_name VARCHAR(255);
        EXCEPTION
          WHEN duplicate_column THEN NULL;
        END;

        BEGIN
          ALTER TABLE orders ADD COLUMN receiver_phone VARCHAR(20);
        EXCEPTION
          WHEN duplicate_column THEN NULL;
        END;

        BEGIN
          ALTER TABLE orders ADD COLUMN pickup_location TEXT;
        EXCEPTION
          WHEN duplicate_column THEN NULL;
        END;

        BEGIN
          ALTER TABLE orders ADD COLUMN delivery_location TEXT;
        EXCEPTION
          WHEN duplicate_column THEN NULL;
        END;
      END $$;
    `);

    // Relax constraints for delivery service compatibility
    await pool.query(`
      ALTER TABLE orders ALTER COLUMN restaurant_name DROP NOT NULL;
      ALTER TABLE orders ALTER COLUMN items DROP NOT NULL;
    `);

    // Order status history table
    await pool.query(`
      CREATE TABLE IF NOT EXISTS order_status_history (
        id SERIAL PRIMARY KEY,
        order_id INTEGER REFERENCES orders(id) ON DELETE CASCADE,
        status VARCHAR(50) NOT NULL,
        notes TEXT,
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
      )
    `);

    // Delivery tracking table
    await pool.query(`
      CREATE TABLE IF NOT EXISTS delivery_tracking (
        id SERIAL PRIMARY KEY,
        order_id INTEGER REFERENCES orders(id) ON DELETE CASCADE,
        shipper_id INTEGER REFERENCES users(id),
        latitude DECIMAL(10, 8),
        longitude DECIMAL(11, 8),
        address TEXT,
        status VARCHAR(50) DEFAULT 'preparing',
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
        updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
      )
    `);

    // US-17: Shipper locations table for check-in tracking
    await pool.query(`
      CREATE TABLE IF NOT EXISTS shipper_locations (
        id SERIAL PRIMARY KEY,
        shipper_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
        order_id INTEGER NOT NULL REFERENCES orders(id) ON DELETE CASCADE,
        latitude DECIMAL(10, 8) NOT NULL,
        longitude DECIMAL(11, 8) NOT NULL,
        address TEXT,
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
      )
    `);

    // US-18: Add reason column to order_status_history
    await pool.query(`
      DO $$ 
      BEGIN
        BEGIN
          ALTER TABLE order_status_history ADD COLUMN reason TEXT;
        EXCEPTION
          WHEN duplicate_column THEN NULL;
        END;
      END $$;
    `);

    // US-19 & US-12: Add COD confirmation flags to orders
    await pool.query(`
      DO $$ 
      BEGIN
        BEGIN
          ALTER TABLE orders ADD COLUMN is_cod_collected BOOLEAN DEFAULT FALSE;
        EXCEPTION
          WHEN duplicate_column THEN NULL;
        END;
        
        BEGIN
          ALTER TABLE orders ADD COLUMN is_cod_received BOOLEAN DEFAULT FALSE;
        EXCEPTION
          WHEN duplicate_column THEN NULL;
        END;
        
        BEGIN
          ALTER TABLE orders ADD COLUMN cod_collected_at TIMESTAMP;
        EXCEPTION
          WHEN duplicate_column THEN NULL;
        END;
        
        BEGIN
          ALTER TABLE orders ADD COLUMN cod_received_at TIMESTAMP;
        EXCEPTION
          WHEN duplicate_column THEN NULL;
        END;
        
        BEGIN
          ALTER TABLE orders ADD COLUMN cod_collected_by INTEGER REFERENCES users(id);
        EXCEPTION
          WHEN duplicate_column THEN NULL;
        END;
        
        BEGIN
          ALTER TABLE orders ADD COLUMN cod_received_by INTEGER REFERENCES users(id);
        EXCEPTION
          WHEN duplicate_column THEN NULL;
        END;
      END $$;
    `);

    // Notifications table
    await pool.query(`
      CREATE TABLE IF NOT EXISTS notifications (
        id SERIAL PRIMARY KEY,
        user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
        title VARCHAR(255) NOT NULL,
        body TEXT NOT NULL,
        type VARCHAR(50) DEFAULT 'general',
        reference_id INTEGER,
        data JSONB DEFAULT '{}',
        is_read BOOLEAN DEFAULT false,
        read_at TIMESTAMP,
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
        updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
      )
    `);

    // Complaints tables
    await pool.query(`
      CREATE TABLE IF NOT EXISTS complaints (
        id SERIAL PRIMARY KEY,
        user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
        order_id INTEGER NOT NULL REFERENCES orders(id) ON DELETE CASCADE,
        complaint_type VARCHAR(50) NOT NULL,
        subject VARCHAR(255) NOT NULL,
        description TEXT NOT NULL,
        priority VARCHAR(20) DEFAULT 'medium',
        status VARCHAR(20) DEFAULT 'open',
        evidence_images JSONB DEFAULT '[]',
        resolution_note TEXT,
        resolved_at TIMESTAMP,
        resolved_by INTEGER REFERENCES users(id),
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
        updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
      )
    `);

    await pool.query(`
      CREATE TABLE IF NOT EXISTS complaint_responses (
        id SERIAL PRIMARY KEY,
        complaint_id INTEGER NOT NULL REFERENCES complaints(id) ON DELETE CASCADE,
        user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
        user_role VARCHAR(20) NOT NULL,
        message TEXT NOT NULL,
        attachments JSONB DEFAULT '[]',
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
      )
    `);

    // System audit logs
    await pool.query(`
      CREATE TABLE IF NOT EXISTS system_logs (
        id SERIAL PRIMARY KEY,
        user_id INTEGER REFERENCES users(id) ON DELETE SET NULL,
        action VARCHAR(100) NOT NULL,
        target_type VARCHAR(50),
        target_id INTEGER,
        ip_address VARCHAR(45),
        user_agent TEXT,
        details JSONB DEFAULT '{}',
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
      )
    `);

    // Create indexes for better performance
    await pool.query(`
      CREATE INDEX IF NOT EXISTS idx_orders_user_id ON orders(user_id);
      CREATE INDEX IF NOT EXISTS idx_orders_status ON orders(status);
      CREATE INDEX IF NOT EXISTS idx_orders_shipper_id ON orders(shipper_id);
      CREATE INDEX IF NOT EXISTS idx_orders_created_at ON orders(created_at);
      CREATE INDEX IF NOT EXISTS idx_delivery_tracking_order_id ON delivery_tracking(order_id);
      CREATE INDEX IF NOT EXISTS idx_users_email ON users(email);
      CREATE INDEX IF NOT EXISTS idx_users_role ON users(role);
      CREATE INDEX IF NOT EXISTS idx_users_status ON users(status);
      CREATE INDEX IF NOT EXISTS idx_shipper_locations_shipper_id ON shipper_locations(shipper_id);
      CREATE INDEX IF NOT EXISTS idx_shipper_locations_order_id ON shipper_locations(order_id);
      CREATE INDEX IF NOT EXISTS idx_shipper_locations_created_at ON shipper_locations(created_at DESC);
      CREATE INDEX IF NOT EXISTS idx_notifications_user_id ON notifications(user_id);
      CREATE INDEX IF NOT EXISTS idx_notifications_is_read ON notifications(is_read);
      CREATE INDEX IF NOT EXISTS idx_notifications_type ON notifications(type);
      CREATE INDEX IF NOT EXISTS idx_notifications_created_at ON notifications(created_at DESC);
      CREATE INDEX IF NOT EXISTS idx_notifications_user_is_read ON notifications(user_id, is_read);
      CREATE INDEX IF NOT EXISTS idx_complaints_user_id ON complaints(user_id);
      CREATE INDEX IF NOT EXISTS idx_complaints_order_id ON complaints(order_id);
      CREATE INDEX IF NOT EXISTS idx_complaints_status ON complaints(status);
      CREATE INDEX IF NOT EXISTS idx_complaints_priority ON complaints(priority);
      CREATE INDEX IF NOT EXISTS idx_complaints_created_at ON complaints(created_at DESC);
      CREATE INDEX IF NOT EXISTS idx_complaint_responses_complaint_id ON complaint_responses(complaint_id);
      CREATE INDEX IF NOT EXISTS idx_complaint_responses_created_at ON complaint_responses(created_at ASC);
      CREATE INDEX IF NOT EXISTS idx_system_logs_user_id ON system_logs(user_id);
      CREATE INDEX IF NOT EXISTS idx_system_logs_action ON system_logs(action);
      CREATE INDEX IF NOT EXISTS idx_system_logs_target ON system_logs(target_type, target_id);
      CREATE INDEX IF NOT EXISTS idx_system_logs_created_at ON system_logs(created_at DESC);
      CREATE INDEX IF NOT EXISTS idx_system_logs_user_action ON system_logs(user_id, action);
    `);

    console.log('✅ Database tables created successfully');
  } catch (error) {
    console.error('❌ Error creating tables:', error.message);
    throw error;
  }
};

module.exports = {
  pool,
  connectDB,
  createTables
};
