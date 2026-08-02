require('dotenv').config({ path: './config.env' });
const { pool } = require('../config/database');

async function main() {
  const result = await pool.query(`
    SELECT 
      u.id,
      u.email,
      u.full_name,
      u.phone,
      u.role,
      u.status,
      u.vehicle_type,
      COALESCE(u.vehicle_number, u.vehicle_registration, sp.vehicle_plate) AS plate,
      COUNT(o.id) FILTER (
        WHERE o.status IN (
          'assigned_to_driver', 'picked_up', 'in_delivery', 'in_transit', 'delivering'
        )
      ) AS busy_orders
    FROM users u
    LEFT JOIN shipper_profiles sp ON sp.user_id = u.id
    LEFT JOIN orders o ON o.shipper_id = u.id 
      AND o.status IN (
        'assigned_to_driver', 'picked_up', 'in_delivery', 'in_transit', 'delivering'
      )
    WHERE u.role IN ('driver', 'shipper')
      AND (u.status = 'active' OR u.status IS NULL)
    GROUP BY u.id, u.email, u.full_name, u.phone, u.role, u.status,
             u.vehicle_type, u.vehicle_number, u.vehicle_registration, sp.vehicle_plate
    ORDER BY busy_orders ASC, u.full_name ASC
  `);

  const free = result.rows.filter((d) => Number(d.busy_orders) === 0);
  const busy = result.rows.filter((d) => Number(d.busy_orders) > 0);

  console.log('\n=== TÀI XẾ TRONG HỆ THỐNG ===');
  console.log(`Tổng: ${result.rows.length} | Rảnh: ${free.length} | Đang bận: ${busy.length}\n`);

  if (free.length === 0) {
    console.log('❌ Không có tài xế rảnh lúc này.\n');
  } else {
    console.log('✅ TÀI XẾ RẢNH:');
    free.forEach((d) => {
      console.log(`  • ${d.full_name} — ${d.vehicle_type} — ${d.plate || 'N/A'} — ${d.phone} — ${d.email}`);
    });
    console.log('');
  }

  if (busy.length > 0) {
    console.log('🚚 TÀI XẾ ĐANG BẬN:');
    busy.forEach((d) => {
      console.log(`  • ${d.full_name} — ${d.busy_orders} đơn — ${d.vehicle_type} — ${d.plate || 'N/A'}`);
    });
    console.log('');
  }

  await pool.end();
}

main().catch((err) => {
  console.error(err);
  process.exit(1);
});
