/**
 * Chat Controller
 * Handles AI chatbot interactions for Lalamove app
 */

const { pool } = require('../config/database');
const aiService = require('../services/aiService');

// Get or create chat session for user
const getOrCreateSession = async (req, res) => {
  try {
    const userId = req.user.id;
    const { context } = req.query; // Optional context from which screen user opened chat
    
    // Check for existing active session
    const existingSession = await pool.query(
      `SELECT * FROM chat_sessions 
       WHERE user_id = $1 AND status = 'active' 
       ORDER BY started_at DESC LIMIT 1`,
      [userId]
    );
    
    if (existingSession.rows.length > 0) {
      return res.json({
        status: 'success',
        data: {
          session: existingSession.rows[0],
          isNew: false
        }
      });
    }
    
    // Create new session
    const contextJson = context ? JSON.parse(context) : {};
    const newSession = await pool.query(
      `INSERT INTO chat_sessions (user_id, context, status)
       VALUES ($1, $2, 'active')
       RETURNING *`,
      [userId, JSON.stringify(contextJson)]
    );
    
    return res.status(201).json({
      status: 'success',
      data: {
        session: newSession.rows[0],
        isNew: true
      }
    });
  } catch (error) {
    console.error('Error getting/creating chat session:', error);
    return res.status(500).json({
      status: 'error',
      message: 'Failed to get/create chat session'
    });
  }
};

// Send message and get AI response
const sendMessage = async (req, res) => {
  try {
    console.log('💬 ChatController: sendMessage called');
    console.log('💬 User:', req.user);
    console.log('💬 Body:', req.body);
    
    const userId = req.user.id;
    const { message, sessionId, language = 'vi' } = req.body;
    
    if (!message || message.trim() === '') {
      return res.status(400).json({
        status: 'error',
        message: 'Message is required'
      });
    }
    
    // Get or create session
    let currentSessionId = sessionId;
    if (!currentSessionId) {
      console.log('💬 Creating new session...');
      const newSession = await pool.query(
        `INSERT INTO chat_sessions (user_id, status)
         VALUES ($1, 'active')
         RETURNING id`,
        [userId]
      );
      currentSessionId = newSession.rows[0].id;
      console.log('💬 Created session:', currentSessionId);
    }
    
    // Save user message to database
    await pool.query(
      `INSERT INTO chat_messages (session_id, sender_type, message, metadata)
       VALUES ($1, 'user', $2, $3)`,
      [currentSessionId, message.trim(), JSON.stringify({ language })]
    );
    
    // Get user context for AI
    const userResult = await pool.query(
      `SELECT id, full_name, email, phone FROM users WHERE id = $1`,
      [userId]
    );
    const user = userResult.rows[0];
    
    // Get recent orders for context
    const ordersResult = await pool.query(
      `SELECT id, order_number, status, created_at 
       FROM orders 
       WHERE user_id = $1 
       ORDER BY created_at DESC 
       LIMIT 5`,
      [userId]
    );
    
    // Get chat history for context
    const historyResult = await pool.query(
      `SELECT sender_type, message, created_at 
       FROM chat_messages 
       WHERE session_id = $1 
       ORDER BY created_at DESC 
       LIMIT 20`,
      [currentSessionId]
    );
    
    const userContext = {
      userId: user.id,
      userName: user.full_name,
      email: user.email,
      phone: user.phone,
      recentOrders: ordersResult.rows,
      language: language
    };
    
    // Get AI response
    const aiResponse = await aiService.getAIResponse(
      message.trim(),
      userContext,
      historyResult.rows.reverse() // Oldest first for context
    );
    
    // Handle recent orders intent - show 5 latest orders
    let orderData = null;
    let recentOrdersList = null;
    
    if (aiResponse.intent?.intent === 'recent_orders') {
      const recentOrders = await pool.query(
        `SELECT o.id, o.order_number, o.status, o.total_amount, o.delivery_address,
                o.recipient_name, o.recipient_phone, o.created_at
         FROM orders o
         WHERE o.user_id = $1
         ORDER BY o.created_at DESC
         LIMIT 5`,
        [userId]
      );
      
      if (recentOrders.rows.length > 0) {
        recentOrdersList = recentOrders.rows;
        // Format response with order list
        const orderListText = recentOrders.rows.map((order, index) => {
          const statusText = getOrderStatusText(order.status, language);
          const date = new Date(order.created_at).toLocaleDateString(language === 'vi' ? 'vi-VN' : 'en-US');
          return language === 'vi'
            ? `${index + 1}. **${order.order_number}** - ${statusText}\n   📍 ${order.delivery_address?.substring(0, 50)}...\n   📅 ${date}`
            : `${index + 1}. **${order.order_number}** - ${statusText}\n   📍 ${order.delivery_address?.substring(0, 50)}...\n   📅 ${date}`;
        }).join('\n\n');
        
        aiResponse.message = language === 'vi'
          ? `📋 **5 đơn hàng gần đây của bạn:**\n\n${orderListText}\n\n💡 Nhập mã đơn hàng để xem chi tiết hoặc tra cứu theo số điện thoại người nhận.`
          : `📋 **Your 5 recent orders:**\n\n${orderListText}\n\n💡 Enter order code to view details or search by recipient phone.`;
      } else {
        aiResponse.message = language === 'vi'
          ? `📭 Bạn chưa có đơn hàng nào. Hãy tạo đơn hàng mới nhé! 🚚`
          : `📭 You don't have any orders yet. Create a new order! 🚚`;
      }
    }
    
    // Handle phone lookup intent - search by recipient phone
    if (aiResponse.intent?.intent === 'phone_lookup') {
      if (aiResponse.intent.phone) {
        const phoneOrders = await pool.query(
          `SELECT o.id, o.order_number, o.status, o.total_amount, o.delivery_address,
                  o.recipient_name, o.recipient_phone, o.created_at
           FROM orders o
           WHERE o.user_id = $1 AND (o.recipient_phone LIKE $2 OR o.delivery_phone LIKE $2)
           ORDER BY o.created_at DESC
           LIMIT 5`,
          [userId, `%${aiResponse.intent.phone}%`]
        );
        
        if (phoneOrders.rows.length > 0) {
          recentOrdersList = phoneOrders.rows;
          const orderListText = phoneOrders.rows.map((order, index) => {
            const statusText = getOrderStatusText(order.status, language);
            const date = new Date(order.created_at).toLocaleDateString(language === 'vi' ? 'vi-VN' : 'en-US');
            return language === 'vi'
              ? `${index + 1}. **${order.order_number}** - ${statusText}\n   👤 ${order.recipient_name || 'N/A'} - 📞 ${order.recipient_phone}\n   📍 ${order.delivery_address?.substring(0, 50)}...`
              : `${index + 1}. **${order.order_number}** - ${statusText}\n   👤 ${order.recipient_name || 'N/A'} - 📞 ${order.recipient_phone}\n   📍 ${order.delivery_address?.substring(0, 50)}...`;
          }).join('\n\n');
          
          aiResponse.message = language === 'vi'
            ? `📱 **Đơn hàng với SĐT ${aiResponse.intent.phone}:**\n\n${orderListText}\n\n💡 Nhập mã đơn hàng để xem chi tiết.`
            : `📱 **Orders with phone ${aiResponse.intent.phone}:**\n\n${orderListText}\n\n💡 Enter order code to view details.`;
        } else {
          aiResponse.message = language === 'vi'
            ? `📭 Không tìm thấy đơn hàng nào với số điện thoại ${aiResponse.intent.phone}. Vui lòng kiểm tra lại số điện thoại.`
            : `📭 No orders found with phone number ${aiResponse.intent.phone}. Please check the phone number.`;
        }
      } else {
        aiResponse.message = language === 'vi'
          ? `📱 Vui lòng nhập số điện thoại người nhận để tra cứu (VD: 0901234567)`
          : `📱 Please enter recipient phone number to search (e.g., 0901234567)`;
      }
    }
    
    // Handle order lookup if intent is order_tracking with order code
    if (aiResponse.intent?.intent === 'order_tracking' && aiResponse.intent?.orderCode) {
      const orderLookup = await pool.query(
        `SELECT o.*, 
                u.full_name as customer_name,
                s.full_name as shipper_name,
                s.phone as shipper_phone
         FROM orders o
         LEFT JOIN users u ON o.user_id = u.id
         LEFT JOIN users s ON o.shipper_id = s.id
         WHERE o.order_number ILIKE $1 AND o.user_id = $2`,
        [`%${aiResponse.intent.orderCode}%`, userId]
      );
      
      if (orderLookup.rows.length > 0) {
        orderData = orderLookup.rows[0];
        // Enhance AI response with order details
        const statusText = getOrderStatusText(orderData.status, language);
        aiResponse.message = language === 'vi' 
          ? `📦 **Đơn hàng ${orderData.order_number}**\n\n` +
            `📍 Trạng thái: ${statusText}\n` +
            `📤 Từ: ${orderData.pickup_address}\n` +
            `📥 Đến: ${orderData.delivery_address}\n` +
            (orderData.shipper_name ? `🚚 Tài xế: ${orderData.shipper_name}\n📞 SĐT: ${orderData.shipper_phone}\n` : '') +
            `\nBạn cần hỗ trợ thêm về đơn hàng này không?`
          : `📦 **Order ${orderData.order_number}**\n\n` +
            `📍 Status: ${statusText}\n` +
            `📤 From: ${orderData.pickup_address}\n` +
            `📥 To: ${orderData.delivery_address}\n` +
            (orderData.shipper_name ? `🚚 Driver: ${orderData.shipper_name}\n📞 Phone: ${orderData.shipper_phone}\n` : '') +
            `\nDo you need more help with this order?`;
      }
    }
    
    // Save AI response to database
    await pool.query(
      `INSERT INTO chat_messages (session_id, sender_type, message, metadata)
       VALUES ($1, 'ai', $2, $3)`,
      [
        currentSessionId, 
        aiResponse.message, 
        JSON.stringify({
          intent: aiResponse.intent,
          quickActions: aiResponse.quickActions,
          source: aiResponse.source,
          orderData: orderData,
          recentOrdersList: recentOrdersList
        })
      ]
    );
    
    return res.json({
      status: 'success',
      data: {
        sessionId: currentSessionId,
        message: aiResponse.message,
        intent: aiResponse.intent,
        quickActions: aiResponse.quickActions,
        orderData: orderData,
        recentOrdersList: recentOrdersList,
        source: aiResponse.source
      }
    });
  } catch (error) {
    console.error('❌ Error sending message:', error);
    console.error('❌ Error stack:', error.stack);
    return res.status(500).json({
      status: 'error',
      message: 'Failed to process message',
      details: error.message
    });
  }
};

// Get chat history
const getChatHistory = async (req, res) => {
  try {
    const userId = req.user.id;
    const { sessionId, limit = 50 } = req.query;
    
    let query, params;
    
    if (sessionId) {
      // Get messages for specific session
      query = `
        SELECT cm.*, cs.user_id
        FROM chat_messages cm
        JOIN chat_sessions cs ON cm.session_id = cs.id
        WHERE cm.session_id = $1 AND cs.user_id = $2
        ORDER BY cm.created_at ASC
        LIMIT $3
      `;
      params = [sessionId, userId, limit];
    } else {
      // Get messages from latest active session
      query = `
        SELECT cm.*, cs.user_id
        FROM chat_messages cm
        JOIN chat_sessions cs ON cm.session_id = cs.id
        WHERE cs.user_id = $1 AND cs.status = 'active'
        ORDER BY cm.created_at ASC
        LIMIT $2
      `;
      params = [userId, limit];
    }
    
    const result = await pool.query(query, params);
    
    return res.json({
      status: 'success',
      data: {
        messages: result.rows,
        count: result.rows.length
      }
    });
  } catch (error) {
    console.error('Error getting chat history:', error);
    return res.status(500).json({
      status: 'error',
      message: 'Failed to get chat history'
    });
  }
};

// Clear chat history
const clearHistory = async (req, res) => {
  try {
    const userId = req.user.id;
    const { sessionId } = req.query;
    
    if (sessionId) {
      // Verify session belongs to user
      const sessionCheck = await pool.query(
        `SELECT id FROM chat_sessions WHERE id = $1 AND user_id = $2`,
        [sessionId, userId]
      );
      
      if (sessionCheck.rows.length === 0) {
        return res.status(404).json({
          status: 'error',
          message: 'Session not found'
        });
      }
      
      // Delete messages and close session
      await pool.query(`DELETE FROM chat_messages WHERE session_id = $1`, [sessionId]);
      await pool.query(
        `UPDATE chat_sessions SET status = 'closed', ended_at = NOW() WHERE id = $1`,
        [sessionId]
      );
    } else {
      // Close all active sessions for user
      const sessions = await pool.query(
        `SELECT id FROM chat_sessions WHERE user_id = $1 AND status = 'active'`,
        [userId]
      );
      
      for (const session of sessions.rows) {
        await pool.query(`DELETE FROM chat_messages WHERE session_id = $1`, [session.id]);
      }
      
      await pool.query(
        `UPDATE chat_sessions SET status = 'closed', ended_at = NOW() 
         WHERE user_id = $1 AND status = 'active'`,
        [userId]
      );
    }
    
    return res.json({
      status: 'success',
      message: 'Chat history cleared'
    });
  } catch (error) {
    console.error('Error clearing chat history:', error);
    return res.status(500).json({
      status: 'error',
      message: 'Failed to clear chat history'
    });
  }
};

// Get quick suggestions based on context
const getQuickSuggestions = async (req, res) => {
  try {
    const userId = req.user.id;
    const { context, language = 'vi' } = req.body;
    
    const isVi = language === 'vi';
    let suggestions = [];
    
    // Get user's recent activity
    const recentOrders = await pool.query(
      `SELECT order_code, status FROM orders 
       WHERE customer_id = $1 
       ORDER BY created_at DESC LIMIT 3`,
      [userId]
    );
    
    const pendingComplaints = await pool.query(
      `SELECT id FROM complaints 
       WHERE customer_id = $1 AND status IN ('pending', 'processing')`,
      [userId]
    );
    
    // Context-based suggestions
    if (context?.screen === 'order_details') {
      suggestions = [
        { label: isVi ? '📍 Tài xế đang ở đâu?' : '📍 Where is my driver?', query: isVi ? 'Tài xế đang ở đâu?' : 'Where is my driver?' },
        { label: isVi ? '⏰ Bao lâu nữa đến?' : '⏰ ETA?', query: isVi ? 'Còn bao lâu nữa đơn hàng đến?' : 'How long until delivery?' },
        { label: isVi ? '❌ Tôi muốn hủy đơn' : '❌ Cancel order', query: isVi ? 'Tôi muốn hủy đơn hàng' : 'I want to cancel my order' },
      ];
    } else if (context?.screen === 'orders_list') {
      suggestions = [
        { label: isVi ? '📦 Tra cứu đơn hàng' : '📦 Track order', query: isVi ? 'Tra cứu đơn hàng' : 'Track my order' },
        { label: isVi ? '🔔 Tạo khiếu nại' : '🔔 Create complaint', query: isVi ? 'Tôi muốn khiếu nại' : 'I want to make a complaint' },
      ];
    } else {
      // Default suggestions
      suggestions = [
        { label: isVi ? '📦 Tra cứu đơn hàng' : '📦 Track order', query: isVi ? 'Tra cứu đơn hàng của tôi' : 'Track my order' },
        { label: isVi ? '💰 Tính giá giao hàng' : '💰 Price estimate', query: isVi ? 'Giá giao hàng bao nhiêu?' : 'How much for delivery?' },
        { label: isVi ? '🚚 Tạo đơn hàng mới' : '🚚 Create order', query: isVi ? 'Hướng dẫn tạo đơn hàng' : 'How to create an order?' },
      ];
      
      // Add order-specific suggestion if user has recent orders
      if (recentOrders.rows.length > 0) {
        const latestOrder = recentOrders.rows[0];
        if (['pending', 'confirmed', 'picked_up', 'in_transit'].includes(latestOrder.status)) {
          suggestions.unshift({
            label: isVi ? `📦 Đơn ${latestOrder.order_code}` : `📦 Order ${latestOrder.order_code}`,
            query: isVi ? `Trạng thái đơn ${latestOrder.order_code}` : `Status of order ${latestOrder.order_code}`
          });
        }
      }
      
      // Add complaint suggestion if user has pending complaints
      if (pendingComplaints.rows.length > 0) {
        suggestions.push({
          label: isVi ? '📋 Xem khiếu nại' : '📋 View complaints',
          query: isVi ? 'Xem khiếu nại của tôi' : 'View my complaints'
        });
      }
    }
    
    return res.json({
      status: 'success',
      data: {
        suggestions: suggestions.slice(0, 4) // Max 4 suggestions
      }
    });
  } catch (error) {
    console.error('Error getting suggestions:', error);
    return res.status(500).json({
      status: 'error',
      message: 'Failed to get suggestions'
    });
  }
};

// Helper function to get order status text
function getOrderStatusText(status, language = 'vi') {
  const statusMap = {
    vi: {
      pending: '⏳ Chờ xác nhận',
      confirmed: '✅ Đã xác nhận',
      picked_up: '📦 Đã lấy hàng',
      in_transit: '🚚 Đang giao',
      delivered: '✅ Đã giao',
      cancelled: '❌ Đã hủy'
    },
    en: {
      pending: '⏳ Pending',
      confirmed: '✅ Confirmed',
      picked_up: '📦 Picked up',
      in_transit: '🚚 In transit',
      delivered: '✅ Delivered',
      cancelled: '❌ Cancelled'
    }
  };
  
  return statusMap[language]?.[status] || status;
}

module.exports = {
  getOrCreateSession,
  sendMessage,
  getChatHistory,
  clearHistory,
  getQuickSuggestions
};
