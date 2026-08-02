const { pool } = require('../config/database');
const { generateReceiptPDF } = require('../services/pdfService');

// Get all warehouse orders (pending, received, classified, ready)
exports.getWarehouseOrders = async (req, res) => {
  try {
    const query = `
      SELECT 
        o.*,
        u.full_name as customer_name,
        u.phone as customer_phone,
        u.email as customer_email
      FROM orders o
      LEFT JOIN users u ON o.user_id = u.id
      WHERE o.status IN (
        'pending', 'received_at_warehouse', 'classified', 'ready_for_pickup',
        'assigned_to_driver', 'in_transit', 'delivered', 'failed_delivery',
        'returning', 'returned'
      )
      ORDER BY o.created_at DESC
    `;
    
    const result = await pool.query(query);
    
    res.json({
      success: true,
      orders: result.rows
    });
  } catch (error) {
    console.error('Error getting warehouse orders:', error);
    res.status(500).json({
      success: false,
      message: error.message
    });
  }
};

// Search order by code (QR scan)
exports.searchOrderByCode = async (req, res) => {
  try {
    const { code } = req.query;
    
    if (!code) {
      return res.status(400).json({
        success: false,
        message: 'Mã đơn hàng không được để trống'
      });
    }
    
    // Parse QR code if in format ORDER:id:timestamp or ORDER:id
    let orderId = null;
    if (code.startsWith('ORDER:')) {
      const parts = code.split(':');
      if (parts.length >= 2) {
        orderId = parseInt(parts[1]);
      }
    } else {
      // Try direct order_number match or ID
      orderId = isNaN(code) ? null : parseInt(code);
    }
    
    let query, params;
    if (orderId) {
      // Search by ID
      query = `
        SELECT 
          o.*,
          u.full_name as customer_name,
          u.phone as customer_phone,
          u.email as customer_email
        FROM orders o
        LEFT JOIN users u ON o.user_id = u.id
        WHERE o.id = $1
      `;
      params = [orderId];
    } else {
      // Search by order_number
      query = `
        SELECT 
          o.*,
          u.full_name as customer_name,
          u.phone as customer_phone,
          u.email as customer_email
        FROM orders o
        LEFT JOIN users u ON o.user_id = u.id
        WHERE o.order_number = $1
      `;
      params = [code];
    }
    
    const result = await pool.query(query, params);
    
    if (result.rows.length === 0) {
      return res.status(404).json({
        success: false,
        message: 'Không tìm thấy đơn hàng'
      });
    }
    
    res.json({
      success: true,
      order: result.rows[0]
    });
  } catch (error) {
    console.error('Error searching order by code:', error);
    res.status(500).json({
      success: false,
      message: error.message
    });
  }
};

// Story #8: Receive order at warehouse
exports.receiveOrder = async (req, res) => {
  try {
    const {
      order_id,
      package_size,
      package_type,
      weight,
      description,
      images
    } = req.body;
    
    // Validation
    if (!order_id || !package_size || !package_type || !weight) {
      return res.status(400).json({
        success: false,
        message: 'Thiếu thông tin bắt buộc (order_id, package_size, package_type, weight)'
      });
    }
    
    // Get staff info from database (JWT only has id, email, role)
    const staffQuery = 'SELECT full_name FROM users WHERE id = $1';
    const staffResult = await pool.query(staffQuery, [req.user.id]);
    
    const warehouseId = req.user.warehouse_id || null;
    const warehouseName = req.user.warehouse_name || null;
    const intakeStaffId = req.user.id;
    const intakeStaffName = staffResult.rows[0]?.full_name || 'Unknown Staff';
    
    const query = `
      UPDATE orders 
      SET 
        status = 'received_at_warehouse',
        package_size = $1,
        package_type = $2,
        weight = $3,
        description = $4,
        images = $5,
        warehouse_id = $6,
        warehouse_name = $7,
        intake_staff_id = $8,
        intake_staff_name = $9,
        received_at = NOW(),
        updated_at = NOW()
      WHERE id = $10 AND status = 'pending'
      RETURNING *
    `;
    
    const result = await pool.query(query, [
      package_size,
      package_type,
      weight,
      description,
      JSON.stringify(images || []),
      warehouseId,
      warehouseName,
      intakeStaffId,
      intakeStaffName,
      order_id
    ]);
    
    if (result.rows.length === 0) {
      return res.status(400).json({
        success: false,
        message: 'Không thể nhận đơn hàng. Đơn hàng không tồn tại hoặc đã được xử lý.'
      });
    }
    
    console.log(`Order ${order_id} received by ${intakeStaffName}`);
    
    res.json({
      success: true,
      message: 'Đã nhận đơn hàng thành công',
      order: result.rows[0]
    });
  } catch (error) {
    console.error('Error receiving order:', error);
    res.status(500).json({
      success: false,
      message: error.message
    });
  }
};

// Story #9: Classify order
exports.classifyOrder = async (req, res) => {
  try {
    const {
      order_id,
      zone,
      recommended_vehicle
    } = req.body;
    
    // Validation
    if (!order_id || !zone || !recommended_vehicle) {
      return res.status(400).json({
        success: false,
        message: 'Thiếu thông tin bắt buộc (order_id, zone, recommended_vehicle)'
      });
    }
    
    const query = `
      UPDATE orders 
      SET 
        status = 'classified',
        zone = $1,
        recommended_vehicle = $2,
        classified_at = NOW(),
        updated_at = NOW()
      WHERE id = $3 AND status = 'received_at_warehouse'
      RETURNING *
    `;
    
    const result = await pool.query(query, [
      zone,
      recommended_vehicle,
      order_id
    ]);
    
    if (result.rows.length === 0) {
      return res.status(400).json({
        success: false,
        message: 'Không thể phân loại. Đơn hàng chưa được nhận tại kho.'
      });
    }
    
    console.log(`Order ${order_id} classified: ${zone}, ${recommended_vehicle}`);
    
    res.json({
      success: true,
      message: 'Đã phân loại đơn hàng thành công',
      order: result.rows[0]
    });
  } catch (error) {
    console.error('Error classifying order:', error);
    res.status(500).json({
      success: false,
      message: error.message
    });
  }
};

// Story #21: Assign driver
exports.assignDriver = async (req, res) => {
  try {
    const { order_id, driver_id } = req.body;
    
    console.log('📡 assignDriver called:', { order_id, driver_id });
    
    // Validation
    if (!order_id || !driver_id) {
      return res.status(400).json({
        success: false,
        message: 'Thiếu thông tin bắt buộc (order_id, driver_id)'
      });
    }
    
    // Get driver info
    const driverQuery = `SELECT * FROM users WHERE id = $1 AND role IN ('driver', 'shipper')`;
    const driverResult = await pool.query(driverQuery, [driver_id]);
    
    if (driverResult.rows.length === 0) {
      return res.status(404).json({
        success: false,
        message: 'Không tìm thấy tài xế'
      });
    }
    
    const driver = driverResult.rows[0];
    console.log('✅ Found driver:', driver.full_name);
    
    // Update order - sử dụng shipper_id thay vì driver_id
    const query = `
      UPDATE orders 
      SET 
        status = 'assigned_to_driver',
        shipper_id = $1,
        vehicle_type = $2,
        updated_at = NOW()
      WHERE id = $3 AND status IN ('classified', 'ready_for_pickup')
      RETURNING *
    `;
    
    const result = await pool.query(query, [
      driver.id,
      driver.vehicle_type || 'bike',
      order_id
    ]);
    
    if (result.rows.length === 0) {
      return res.status(400).json({
        success: false,
        message: 'Không thể phân tài xế. Đơn hàng chưa được phân loại.'
      });
    }
    
    console.log(`✅ Order ${order_id} assigned to driver ${driver.full_name}`);
    
    res.json({
      success: true,
      message: 'Đã phân tài xế thành công',
      order: result.rows[0]
    });
  } catch (error) {
    console.error('Error assigning driver:', error);
    res.status(500).json({
      success: false,
      message: error.message
    });
  }
};

// Get available drivers
const VEHICLE_TYPE_GROUPS = {
  bike: ['bike', 'motorcycle'],
  car: ['car', 'pickup'],
  van: ['van', 'van_500', 'van_750', 'van_1000', 'truck_500'],
  truck: [
    'truck',
    'truck_750',
    'truck_1000',
    'truck_1250',
    'truck_1500',
    'truck_2000',
    'truck_2500',
    'truck_3500',
    'truck_5000',
  ],
};

exports.getAvailableDrivers = async (req, res) => {
  try {
    const { vehicle_type } = req.query;
    
    console.log('📡 getAvailableDrivers called with vehicle_type:', vehicle_type);
    
    let query = `
      SELECT 
        u.id,
        u.full_name as name,
        u.phone,
        u.vehicle_type,
        u.vehicle_number,
        u.vehicle_registration,
        COUNT(o.id) FILTER (WHERE o.status IN ('assigned_to_driver', 'picked_up', 'in_delivery', 'in_transit')) as current_orders
      FROM users u
      LEFT JOIN orders o ON o.shipper_id = u.id 
        AND o.status IN ('assigned_to_driver', 'picked_up', 'in_delivery', 'in_transit')
      WHERE u.role IN ('driver', 'shipper')
        AND (u.status = 'active' OR u.status IS NULL)
    `;
    
    const params = [];
    
    if (vehicle_type) {
      const types = VEHICLE_TYPE_GROUPS[vehicle_type] || [vehicle_type];
      params.push(types);
      query += ` AND (u.vehicle_type = ANY($${params.length}) OR u.vehicle_type IS NULL)`;
    }
    
    query += ' GROUP BY u.id, u.full_name, u.phone, u.vehicle_type, u.vehicle_number, u.vehicle_registration';
    query += ' ORDER BY current_orders ASC, u.full_name ASC';
    
    console.log('📡 SQL Query:', query);
    console.log('📡 Params:', params);
    
    const result = await pool.query(query, params);
    
    console.log('✅ Found drivers:', result.rows.length);
    
    res.json({
      success: true,
      drivers: result.rows
    });
  } catch (error) {
    console.error('❌ Error getting available drivers:', error);
    res.status(500).json({
      success: false,
      message: error.message
    });
  }
};

// Story #12: Collect COD at warehouse
exports.collectCOD = async (req, res) => {
  try {
    const { order_id, amount } = req.body;
    
    // Validation
    if (!order_id || !amount) {
      return res.status(400).json({
        success: false,
        message: 'Thiếu thông tin bắt buộc (order_id, amount)'
      });
    }
    
    const query = `
      UPDATE orders 
      SET 
        cod_collected_at_warehouse = true,
        cod_collected_at = NOW(),
        updated_at = NOW()
      WHERE id = $1 
        AND (payment_method = 'cod' OR payment_method = 'COD')
        AND cod_payment_type = 'sender_pays'
        AND cod_collected_at_warehouse = false
      RETURNING *
    `;
    
    const result = await pool.query(query, [order_id]);
    
    if (result.rows.length === 0) {
      return res.status(400).json({
        success: false,
        message: 'Không thể thu COD. Đơn hàng không phải COD hoặc đã thu rồi hoặc người nhận trả.'
      });
    }
    
    console.log(`COD collected for order ${order_id}: ${amount} VND`);
    
    res.json({
      success: true,
      message: 'Đã xác nhận thu COD thành công',
      order: result.rows[0]
    });
  } catch (error) {
    console.error('Error collecting COD:', error);
    res.status(500).json({
      success: false,
      message: error.message
    });
  }
};

// Story #11: Generate receipt
exports.generateReceipt = async (req, res) => {
  try {
    const { order_id } = req.body;
    
    if (!order_id) {
      return res.status(400).json({
        success: false,
        message: 'Thiếu order_id'
      });
    }
    
    const query = 'SELECT * FROM orders WHERE id = $1';
    const result = await pool.query(query, [order_id]);
    
    if (result.rows.length === 0) {
      return res.status(404).json({
        success: false,
        message: 'Không tìm thấy đơn hàng'
      });
    }
    
    const order = result.rows[0];
    
    // Generate PDF receipt
    const pdfResult = await generateReceiptPDF(order_id);
    
    console.log(`Receipt generated for order ${order_id}: ${pdfResult.filename}`);
    
    res.json({
      success: true,
      message: 'Đã tạo hóa đơn PDF thành công',
      receipt: {
        order_code: order.order_code,
        filename: pdfResult.filename,
        url: pdfResult.url,
        generated_at: new Date(),
        generated_by: req.user.email
      }
    });
  } catch (error) {
    console.error('Error generating receipt:', error);
    res.status(500).json({
      success: false,
      message: error.message
    });
  }
};

// Get statistics
exports.getStatistics = async (req, res) => {
  try {
    const today = new Date().toISOString().split('T')[0];
    
    const query = `
      SELECT 
        COUNT(*) FILTER (WHERE status = 'pending') as pending_count,
        COUNT(*) FILTER (WHERE status = 'received_at_warehouse') as received_count,
        COUNT(*) FILTER (WHERE status = 'classified') as classified_count,
        COUNT(*) FILTER (WHERE status = 'ready_for_pickup') as ready_count,
        COUNT(*) FILTER (WHERE DATE(received_at) = $1) as today_received
      FROM orders
    `;
    
    const result = await pool.query(query, [today]);
    
    res.json({
      success: true,
      statistics: result.rows[0]
    });
  } catch (error) {
    console.error('Error getting statistics:', error);
    res.status(500).json({
      success: false,
      message: error.message
    });
  }
};
