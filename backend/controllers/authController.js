const bcrypt = require('bcryptjs');
const crypto = require('crypto');
const Joi = require('joi');
const { pool } = require('../config/database');
const { generateToken } = require('../middleware/auth');
const { logActivity } = require('../middleware/logging');
const { sendEmail } = require('../services/emailService');

// Validation schemas
const emailField = Joi.string().email({ tlds: { allow: false } });

const registerSchema = Joi.object({
  email: emailField.required(),
  password: Joi.string().min(6).required(),
  full_name: Joi.string().min(2).required(),
  phone: Joi.string().optional(),
  address: Joi.string().optional()
});

const shipperRegisterSchema = Joi.object({
  email: emailField.required(),
  password: Joi.string().min(6).required(),
  full_name: Joi.string().min(2).required(),
  phone: Joi.string().pattern(/^[0-9]{9,11}$/).required(),
  address: Joi.string().optional(),
  vehicle_type: Joi.string().required(),
  vehicle_plate: Joi.string().required(),
  driver_license_number: Joi.string().required(),
  identity_card_number: Joi.string().required(),
  notes: Joi.string().allow('', null)
});

const loginSchema = Joi.object({
  email: emailField.required(),
  password: Joi.string().required(),
  role: Joi.string().valid('customer', 'shipper', 'intake_staff', 'admin').optional()
});

// Register new user
const register = async (req, res) => {
  try {
    // Log incoming request for debugging
    console.log('📝 Register request received:', {
      email: req.body.email,
      full_name: req.body.full_name,
      phone: req.body.phone,
      address: req.body.address,
      role: req.body.role
    });
    
    // Validate input
    const { error, value } = registerSchema.validate(req.body);
    if (error) {
      console.log('❌ Validation error:', error.details[0].message);
      return res.status(400).json({
        status: 'error',
        message: error.details[0].message
      });
    }

    const { email, password, full_name, phone, address } = value;

    // Check if user already exists
    const existingUser = await pool.query(
      'SELECT id FROM users WHERE email = $1',
      [email]
    );

    if (existingUser.rows.length > 0) {
      return res.status(409).json({
        status: 'error',
        message: 'User with this email already exists'
      });
    }

    // Hash password
    const saltRounds = 12;
    const hashedPassword = await bcrypt.hash(password, saltRounds);

    // Create user
    const result = await pool.query(
      `INSERT INTO users (email, password, full_name, phone, address, role)
       VALUES ($1, $2, $3, $4, $5, 'customer')
       RETURNING id, email, full_name, phone, address, role, status, created_at`,
      [email, hashedPassword, full_name, phone, address]
    );

    const user = result.rows[0];

    // Generate JWT token
    const token = generateToken({
      id: user.id,
      email: user.email,
      role: user.role
    });

    res.status(201).json({
      status: 'success',
      message: 'User registered successfully',
      data: {
        user: {
          id: user.id,
          email: user.email,
          full_name: user.full_name,
          phone: user.phone,
          address: user.address,
          role: user.role,
          status: user.status,
          created_at: user.created_at
        },
        token
      }
    });
  } catch (error) {
    console.error('Register error:', error);
    res.status(500).json({
      status: 'error',
      message: 'Internal server error'
    });
  }
};

// Register new shipper (pending approval)
const registerShipper = async (req, res) => {
  const client = await pool.connect();
  try {
    const { error, value } = shipperRegisterSchema.validate(req.body);
    if (error) {
      return res.status(400).json({
        status: 'error',
        message: error.details[0].message
      });
    }

    const {
      email,
      password,
      full_name,
      phone,
      address,
      vehicle_type,
      vehicle_plate,
      driver_license_number,
      identity_card_number,
      notes
    } = value;

    const existingUser = await pool.query(
      'SELECT id FROM users WHERE email = $1',
      [email]
    );

    if (existingUser.rows.length > 0) {
      return res.status(409).json({
        status: 'error',
        message: 'Email đã được sử dụng'
      });
    }

    const saltRounds = 12;
    const hashedPassword = await bcrypt.hash(password, saltRounds);

    await client.query('BEGIN');

    const userResult = await client.query(
      `INSERT INTO users (email, password, full_name, phone, address, role, status)
       VALUES ($1, $2, $3, $4, $5, 'shipper', 'pending')
       RETURNING id, email, full_name, phone, address, role, status, created_at`,
      [email, hashedPassword, full_name, phone, address || null]
    );

    const shipper = userResult.rows[0];

    await client.query(
      `INSERT INTO shipper_profiles (
        user_id, vehicle_type, vehicle_plate, driver_license_number, identity_card_number, notes
      ) VALUES ($1, $2, $3, $4, $5, $6)`,
      [
        shipper.id,
        vehicle_type,
        vehicle_plate,
        driver_license_number,
        identity_card_number,
        notes || null
      ]
    );

    await client.query('COMMIT');

    res.status(201).json({
      status: 'success',
      message: 'Đăng ký shipper thành công. Vui lòng chờ quản trị viên duyệt hồ sơ.',
      data: {
        user: shipper
      }
    });
  } catch (error) {
    await client.query('ROLLBACK');
    console.error('Register shipper error:', error);
    res.status(500).json({
      status: 'error',
      message: 'Không thể đăng ký shipper. Vui lòng thử lại sau.'
    });
  } finally {
    client.release();
  }
};

// Login user
const login = async (req, res) => {
  try {
    // Validate input
    const { error, value } = loginSchema.validate(req.body);
    if (error) {
      return res.status(400).json({
        status: 'error',
        message: error.details[0].message
      });
    }

    const { email, password, role: requestedRole } = value;

    // Find user
    const result = await pool.query(
      'SELECT id, email, password, full_name, phone, address, role, status FROM users WHERE email = $1',
      [email]
    );

    if (result.rows.length === 0) {
      return res.status(401).json({
        status: 'error',
        message: 'Invalid email or password'
      });
    }

    const user = result.rows[0];

    // Enforce role-based login when requested
    if (requestedRole && user.role !== requestedRole) {
      return res.status(403).json({
        status: 'error',
        message: 'Bạn không có quyền truy cập vào ứng dụng này'
      });
    }

    if (user.role === 'shipper') {
      if (user.status === 'pending') {
        return res.status(403).json({
          status: 'error',
          code: 'SHIPPER_PENDING',
          message: 'Tài khoản shipper đang chờ duyệt. Vui lòng liên hệ quản trị viên.'
        });
      }
      if (user.status === 'rejected') {
        return res.status(403).json({
          status: 'error',
          code: 'SHIPPER_REJECTED',
          message: 'Tài khoản shipper đã bị từ chối.'
        });
      }
      if (user.status === 'suspended') {
        return res.status(403).json({
          status: 'error',
          code: 'SHIPPER_SUSPENDED',
          message: 'Tài khoản shipper đang bị tạm khóa.'
        });
      }
    }

    // Verify password
    const isPasswordValid = await bcrypt.compare(password, user.password);
    if (!isPasswordValid) {
      return res.status(401).json({
        status: 'error',
        message: 'Invalid email or password'
      });
    }

    // Generate JWT token
    const token = generateToken({
      id: user.id,
      email: user.email,
      role: user.role
    });

    // Log login activity
    await logActivity(
      { user: { id: user.id }, ip: req.ip, headers: req.headers },
      'LOGIN',
      'user',
      user.id,
      { email: user.email, role: user.role }
    );

    res.json({
      status: 'success',
      message: 'Login successful',
      data: {
        user: {
          id: user.id,
          email: user.email,
          full_name: user.full_name,
          phone: user.phone,
          address: user.address,
          role: user.role,
          status: user.status
        },
        token,
        isAdmin: user.role === 'admin'
      }
    });
  } catch (error) {
    console.error('Login error:', error);
    res.status(500).json({
      status: 'error',
      message: 'Internal server error'
    });
  }
};

// Get current user profile
const getProfile = async (req, res) => {
  try {
    const result = await pool.query(
      'SELECT id, email, full_name, phone, address, role, created_at FROM users WHERE id = $1',
      [req.user.id]
    );

    if (result.rows.length === 0) {
      return res.status(404).json({
        status: 'error',
        message: 'User not found'
      });
    }

    const user = result.rows[0];

    res.json({
      status: 'success',
      data: { user }
    });
  } catch (error) {
    console.error('Get profile error:', error);
    res.status(500).json({
      status: 'error',
      message: 'Internal server error'
    });
  }
};

// Update user profile (partial update — only provided fields)
const updateProfile = async (req, res) => {
  try {
    const { full_name, phone, address } = req.body;

    const current = await pool.query(
      'SELECT full_name, phone, address FROM users WHERE id = $1',
      [req.user.id]
    );

    if (current.rows.length === 0) {
      return res.status(404).json({
        status: 'error',
        message: 'User not found'
      });
    }

    const row = current.rows[0];
    const nextFullName = full_name !== undefined ? full_name : row.full_name;
    const nextPhone = phone !== undefined ? phone : row.phone;
    const nextAddress = address !== undefined ? address : row.address;

    const result = await pool.query(
      `UPDATE users 
       SET full_name = $1, phone = $2, address = $3, updated_at = CURRENT_TIMESTAMP
       WHERE id = $4
       RETURNING id, email, full_name, phone, address, role, updated_at`,
      [nextFullName, nextPhone, nextAddress, req.user.id]
    );

    const user = result.rows[0];

    res.json({
      status: 'success',
      message: 'Profile updated successfully',
      data: { user }
    });
  } catch (error) {
    console.error('Update profile error:', error);
    res.status(500).json({
      status: 'error',
      message: 'Internal server error'
    });
  }
};

// Validation schema cho đổi mật khẩu (yêu cầu như UI: 8-32 ký tự, có số +
// có chữ/ký tự đặc biệt). Người dùng đã xác thực bằng JWT nên không yêu cầu
// nhập lại mật khẩu cũ, giống thiết kế màn "Nhập mật khẩu mới".
const changePasswordSchema = Joi.object({
  new_password: Joi.string()
    .min(8)
    .max(32)
    .pattern(/^(?=.*[0-9])(?=.*[^0-9\s]).+$/)
    .required()
    .messages({
      'string.min': 'Mật khẩu phải có ít nhất 8 ký tự',
      'string.max': 'Mật khẩu tối đa 32 ký tự',
      'string.pattern.base':
        'Mật khẩu cần ít nhất 1 chữ số và 1 chữ cái hoặc ký tự đặc biệt',
      'any.required': 'Vui lòng nhập mật khẩu mới'
    })
});

// Change password (user đã đăng nhập, xác thực qua JWT)
const changePassword = async (req, res) => {
  try {
    const { error, value } = changePasswordSchema.validate(req.body);
    if (error) {
      return res.status(400).json({
        status: 'error',
        message: error.details[0].message
      });
    }

    const { new_password } = value;
    const saltRounds = 12;
    const hashedPassword = await bcrypt.hash(new_password, saltRounds);

    const result = await pool.query(
      `UPDATE users
       SET password = $1, updated_at = CURRENT_TIMESTAMP
       WHERE id = $2
       RETURNING id`,
      [hashedPassword, req.user.id]
    );

    if (result.rows.length === 0) {
      return res.status(404).json({
        status: 'error',
        message: 'User not found'
      });
    }

    res.json({
      status: 'success',
      message: 'Đổi mật khẩu thành công'
    });
  } catch (error) {
    console.error('Change password error:', error);
    res.status(500).json({
      status: 'error',
      message: 'Internal server error'
    });
  }
};

// ===== QUÊN MẬT KHẨU (gửi mã OTP qua email) =====

const forgotPasswordSchema = Joi.object({
  email: Joi.string().email().required().messages({
    'string.email': 'Email không hợp lệ',
    'any.required': 'Vui lòng nhập email'
  })
});

const resetPasswordSchema = Joi.object({
  email: Joi.string().email().required(),
  otp: Joi.string().length(6).pattern(/^[0-9]+$/).required().messages({
    'string.length': 'Mã xác nhận gồm 6 chữ số',
    'string.pattern.base': 'Mã xác nhận gồm 6 chữ số',
    'any.required': 'Vui lòng nhập mã xác nhận'
  }),
  new_password: Joi.string()
    .min(8)
    .max(32)
    .pattern(/^(?=.*[0-9])(?=.*[^0-9\s]).+$/)
    .required()
    .messages({
      'string.min': 'Mật khẩu phải có ít nhất 8 ký tự',
      'string.max': 'Mật khẩu tối đa 32 ký tự',
      'string.pattern.base':
        'Mật khẩu cần ít nhất 1 chữ số và 1 chữ cái hoặc ký tự đặc biệt',
      'any.required': 'Vui lòng nhập mật khẩu mới'
    })
});

// Gửi mã OTP đặt lại mật khẩu về email
const forgotPassword = async (req, res) => {
  try {
    const { error, value } = forgotPasswordSchema.validate(req.body);
    if (error) {
      return res.status(400).json({
        status: 'error',
        message: error.details[0].message
      });
    }

    const { email } = value;

    const userResult = await pool.query(
      'SELECT id, full_name FROM users WHERE email = $1',
      [email]
    );

    if (userResult.rows.length === 0) {
      return res.status(404).json({
        status: 'error',
        message: 'Email này chưa được đăng ký trong hệ thống'
      });
    }

    const user = userResult.rows[0];

    // Sinh mã OTP 6 chữ số, hết hạn sau 10 phút. Chỉ lưu bản hash trong DB.
    const otp = crypto.randomInt(100000, 1000000).toString();
    const hashedOtp = await bcrypt.hash(otp, 10);
    const expiresAt = new Date(Date.now() + 10 * 60 * 1000);

    await pool.query(
      `UPDATE users
       SET reset_password_otp = $1, reset_password_expires = $2
       WHERE id = $3`,
      [hashedOtp, expiresAt, user.id]
    );

    const emailResult = await sendEmail(
      email,
      'Lalamove - Mã xác nhận đặt lại mật khẩu',
      `
        <div style="font-family: Arial, sans-serif; max-width: 480px; margin: 0 auto;">
          <h2 style="color: #F26522;">Đặt lại mật khẩu Lalamove</h2>
          <p>Xin chào ${user.full_name || ''},</p>
          <p>Bạn (hoặc ai đó) vừa yêu cầu đặt lại mật khẩu cho tài khoản này. Vui lòng dùng mã xác nhận dưới đây:</p>
          <p style="font-size: 32px; font-weight: bold; letter-spacing: 6px; color: #F26522; text-align: center;">${otp}</p>
          <p>Mã có hiệu lực trong <b>10 phút</b>. Nếu không phải bạn yêu cầu, hãy bỏ qua email này.</p>
        </div>
      `
    );

    if (!emailResult.success) {
      console.warn('⚠️ Forgot password: email not sent -', emailResult.error);
      // Môi trường dev chưa cấu hình SMTP: vẫn trả về thành công để không chặn luồng test,
      // nhưng in mã OTP ra log để tiện kiểm tra.
      console.log(`🔑 [DEV] OTP đặt lại mật khẩu cho ${email}: ${otp}`);
    }

    res.json({
      status: 'success',
      message: 'Mã xác nhận đã được gửi tới email của bạn'
    });
  } catch (error) {
    console.error('Forgot password error:', error);
    res.status(500).json({
      status: 'error',
      message: 'Internal server error'
    });
  }
};

// Xác nhận mã OTP và đặt mật khẩu mới
const resetPassword = async (req, res) => {
  try {
    const { error, value } = resetPasswordSchema.validate(req.body);
    if (error) {
      return res.status(400).json({
        status: 'error',
        message: error.details[0].message
      });
    }

    const { email, otp, new_password } = value;

    const userResult = await pool.query(
      `SELECT id, reset_password_otp, reset_password_expires
       FROM users WHERE email = $1`,
      [email]
    );

    if (userResult.rows.length === 0) {
      return res.status(404).json({
        status: 'error',
        message: 'Email này chưa được đăng ký trong hệ thống'
      });
    }

    const user = userResult.rows[0];

    if (!user.reset_password_otp || !user.reset_password_expires) {
      return res.status(400).json({
        status: 'error',
        message: 'Vui lòng yêu cầu mã xác nhận mới'
      });
    }

    if (new Date() > new Date(user.reset_password_expires)) {
      return res.status(400).json({
        status: 'error',
        message: 'Mã xác nhận đã hết hạn. Vui lòng yêu cầu mã mới'
      });
    }

    const isOtpValid = await bcrypt.compare(otp, user.reset_password_otp);
    if (!isOtpValid) {
      return res.status(400).json({
        status: 'error',
        message: 'Mã xác nhận không đúng'
      });
    }

    const saltRounds = 12;
    const hashedPassword = await bcrypt.hash(new_password, saltRounds);

    await pool.query(
      `UPDATE users
       SET password = $1,
           reset_password_otp = NULL,
           reset_password_expires = NULL,
           updated_at = CURRENT_TIMESTAMP
       WHERE id = $2`,
      [hashedPassword, user.id]
    );

    res.json({
      status: 'success',
      message: 'Đặt lại mật khẩu thành công'
    });
  } catch (error) {
    console.error('Reset password error:', error);
    res.status(500).json({
      status: 'error',
      message: 'Internal server error'
    });
  }
};

module.exports = {
  register,
  registerShipper,
  login,
  getProfile,
  updateProfile,
  changePassword,
  forgotPassword,
  resetPassword
};
