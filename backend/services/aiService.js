/**
 * AI Service - Google Gemini Integration
 * Handles AI-powered chat responses for Lalamove delivery app
 */

const { GoogleGenerativeAI } = require('@google/generative-ai');

class AIService {
  constructor() {
    this.genAI = null;
    this.model = null;
    this.isInitialized = false;
    
    // Initialize if API key exists
    this.initialize();
  }

  initialize() {
    const apiKey = process.env.GEMINI_API_KEY;
    
    if (!apiKey) {
      console.warn('⚠️ GEMINI_API_KEY not found. AI features will use fallback responses.');
      return;
    }

    try {
      this.genAI = new GoogleGenerativeAI(apiKey);
      // Model text nhanh, phù hợp free-tier. Đổi model nếu Google cập nhật tên.
      this.model = this.genAI.getGenerativeModel({ model: 'gemini-3.1-flash-lite' });
      this.isInitialized = true;
      console.log('✅ Gemini AI Service initialized successfully');
    } catch (error) {
      console.error('❌ Failed to initialize Gemini AI:', error.message);
    }
  }

  // System prompt for the AI assistant
  getSystemPrompt(userContext) {
    const { userName, recentOrders, language } = userContext;
    
    const isVietnamese = language === 'vi';
    
    return `${isVietnamese ? `
Bạn là trợ lý AI của Lalamove Express - ứng dụng giao hàng nhanh.

THÔNG TIN NGƯỜI DÙNG:
- Tên: ${userName || 'Khách hàng'}
- Đơn hàng gần đây: ${recentOrders?.length || 0} đơn

NGUYÊN TẮC TRẢ LỜI:
1. Trả lời ngắn gọn, thân thiện, chuyên nghiệp
2. Sử dụng emoji phù hợp để tăng tính thân thiện
3. Nếu người dùng hỏi về đơn hàng cụ thể, yêu cầu mã đơn
4. Hướng dẫn rõ ràng các bước thực hiện
5. Nếu không chắc chắn, đề xuất liên hệ hotline: 1900-xxxx

CHỨC NĂNG HỖ TRỢ:
- 📦 Tra cứu trạng thái đơn hàng
- 💰 Tính giá giao hàng ước tính
- 🚚 Thông tin về các loại xe
- ❓ Giải đáp thắc mắc về dịch vụ
- 🔔 Hướng dẫn khiếu nại
- 📍 Thông tin khu vực giao hàng

LOẠI XE VÀ GIÁ CƠ BẢN:
- Xe máy: Gói nhỏ <5kg, giá từ 15,000đ
- Xe Van: Gói vừa <50kg, giá từ 50,000đ
- Xe tải nhỏ: Hàng lớn <500kg, giá từ 150,000đ
- Xe tải lớn: Hàng nặng <1000kg, giá từ 300,000đ

TRẠNG THÁI ĐƠN HÀNG:
- pending: Chờ xác nhận
- confirmed: Đã xác nhận
- picked_up: Đã lấy hàng
- in_transit: Đang giao
- delivered: Đã giao
- cancelled: Đã hủy
` : `
You are an AI assistant for Lalamove Express - a fast delivery app.

USER INFORMATION:
- Name: ${userName || 'Customer'}
- Recent orders: ${recentOrders?.length || 0} orders

RESPONSE GUIDELINES:
1. Keep responses short, friendly, and professional
2. Use appropriate emojis for friendliness
3. If user asks about specific order, request order code
4. Provide clear step-by-step guidance
5. If unsure, suggest contacting hotline: 1900-xxxx

SUPPORT CAPABILITIES:
- 📦 Order status tracking
- 💰 Delivery price estimation
- 🚚 Vehicle type information
- ❓ Service FAQ answers
- 🔔 Complaint guidance
- 📍 Delivery area information

VEHICLE TYPES & BASE PRICES:
- Motorcycle: Small packages <5kg, from 15,000 VND
- Van: Medium packages <50kg, from 50,000 VND
- Small Truck: Large items <500kg, from 150,000 VND
- Large Truck: Heavy items <1000kg, from 300,000 VND

ORDER STATUSES:
- pending: Awaiting confirmation
- confirmed: Confirmed
- picked_up: Picked up
- in_transit: In transit
- delivered: Delivered
- cancelled: Cancelled
`}`;
  }

  // Detect user intent from message
  detectIntent(message) {
    const lowerMessage = message.toLowerCase();
    
    // Recent orders intent - show latest orders
    if (lowerMessage.match(/đơn gần đây|đơn hàng gần đây|recent order|latest order|my order|đơn của tôi|xem đơn|danh sách đơn|tất cả đơn|all order/)) {
      return {
        intent: 'recent_orders',
        confidence: 0.95
      };
    }
    
    // Phone lookup intent - search by recipient phone
    if (lowerMessage.match(/số điện thoại|phone|sđt|người nhận|recipient/)) {
      // Extract phone number from message
      const phoneMatch = message.match(/0\d{9,10}|\+84\d{9,10}|84\d{9,10}/i);
      return {
        intent: 'phone_lookup',
        phone: phoneMatch ? phoneMatch[0] : null,
        confidence: 0.9
      };
    }
    
    // Order tracking intent
    if (lowerMessage.match(/đơn hàng|order|tra cứu|tracking|trạng thái|status|ở đâu|where|giao đến đâu/)) {
      // Check if contains order code
      const orderCodeMatch = message.match(/ORD-?\d+|[A-Z]{2,3}-?\d{4,}/i);
      return {
        intent: 'order_tracking',
        orderCode: orderCodeMatch ? orderCodeMatch[0] : null,
        confidence: 0.9
      };
    }
    
    // Price inquiry intent
    if (lowerMessage.match(/giá|price|bao nhiêu|cost|tính tiền|phí|fee|báo giá|estimate/)) {
      return { intent: 'price_inquiry', confidence: 0.85 };
    }
    
    // Vehicle info intent
    if (lowerMessage.match(/xe|vehicle|loại xe|xe máy|van|tải|truck|motorcycle/)) {
      return { intent: 'vehicle_info', confidence: 0.85 };
    }
    
    // Complaint intent
    if (lowerMessage.match(/khiếu nại|complaint|phàn nàn|vấn đề|issue|problem|report|báo cáo/)) {
      return { intent: 'complaint', confidence: 0.9 };
    }
    
    // Cancel order intent
    if (lowerMessage.match(/hủy|cancel|không muốn|đổi ý/)) {
      return { intent: 'cancel_order', confidence: 0.85 };
    }
    
    // Contact support intent
    if (lowerMessage.match(/hotline|liên hệ|contact|hỗ trợ|support|nhân viên|người thật|human/)) {
      return { intent: 'contact_support', confidence: 0.9 };
    }
    
    // Greeting intent
    if (lowerMessage.match(/^(hi|hello|xin chào|chào|hey|alo)/)) {
      return { intent: 'greeting', confidence: 0.95 };
    }
    
    // Thank you intent
    if (lowerMessage.match(/cảm ơn|thank|thanks/)) {
      return { intent: 'thanks', confidence: 0.95 };
    }
    
    // Default - general question
    return { intent: 'general', confidence: 0.5 };
  }

  // Generate quick action suggestions based on intent
  generateQuickActions(intent, language = 'vi') {
    const isVi = language === 'vi';
    
    const actions = {
      greeting: [
        { label: isVi ? '📦 Tra cứu đơn hàng' : '📦 Track Order', action: 'track_order' },
        { label: isVi ? '📋 Đơn hàng gần đây' : '📋 Recent Orders', action: 'recent_orders' },
        { label: isVi ? '💰 Tính giá giao hàng' : '💰 Get Quote', action: 'get_quote' },
      ],
      recent_orders: [
        { label: isVi ? '📦 Tra cứu theo mã' : '📦 Track by Code', action: 'track_order' },
        { label: isVi ? '📱 Tra theo SĐT' : '📱 Search by Phone', action: 'phone_lookup' },
        { label: isVi ? '🚚 Tạo đơn mới' : '🚚 Create Order', action: 'create_order' },
      ],
      phone_lookup: [
        { label: isVi ? '📋 Đơn hàng gần đây' : '📋 Recent Orders', action: 'recent_orders' },
        { label: isVi ? '📦 Tra cứu theo mã' : '📦 Track by Code', action: 'track_order' },
        { label: isVi ? '📞 Liên hệ hỗ trợ' : '📞 Contact Support', action: 'contact_support' },
      ],
      order_tracking: [
        { label: isVi ? '📋 Đơn hàng gần đây' : '📋 Recent Orders', action: 'recent_orders' },
        { label: isVi ? '📞 Gọi tài xế' : '📞 Call Driver', action: 'call_driver' },
        { label: isVi ? '🔔 Khiếu nại' : '🔔 Complaint', action: 'complaint' },
      ],
      price_inquiry: [
        { label: isVi ? '🏍️ Xe máy' : '🏍️ Motorcycle', action: 'price_motorcycle' },
        { label: isVi ? '🚐 Xe Van' : '🚐 Van', action: 'price_van' },
        { label: isVi ? '🚚 Xe tải' : '🚚 Truck', action: 'price_truck' },
      ],
      complaint: [
        { label: isVi ? '📝 Tạo khiếu nại' : '📝 Create Complaint', action: 'create_complaint' },
        { label: isVi ? '📋 Xem khiếu nại' : '📋 View Complaints', action: 'view_complaints' },
        { label: isVi ? '📞 Gọi hotline' : '📞 Call Hotline', action: 'call_hotline' },
      ],
      default: [
        { label: isVi ? '📦 Tra cứu đơn' : '📦 Track Order', action: 'track_order' },
        { label: isVi ? '❓ Câu hỏi khác' : '❓ Other Questions', action: 'faq' },
        { label: isVi ? '📞 Liên hệ hỗ trợ' : '📞 Contact Support', action: 'contact_support' },
      ]
    };
    
    return actions[intent] || actions.default;
  }

  // Get AI response using Gemini
  async getAIResponse(message, userContext, chatHistory = []) {
    // Detect intent first
    const intentResult = this.detectIntent(message);
    
    // If Gemini is not initialized, use fallback responses
    if (!this.isInitialized) {
      return this.getFallbackResponse(message, intentResult, userContext);
    }

    try {
      console.log('🤖 Calling Gemini API...');
      const systemPrompt = this.getSystemPrompt(userContext);
      
      // Build conversation history for context
      const historyContext = chatHistory.slice(-10).map(msg => 
        `${msg.sender_type === 'user' ? 'User' : 'Assistant'}: ${msg.message}`
      ).join('\n');
      
      const fullPrompt = `${systemPrompt}

CONVERSATION HISTORY:
${historyContext}

USER MESSAGE: ${message}

Please respond appropriately based on the context and guidelines above.`;

      const result = await this.model.generateContent(fullPrompt);
      const response = await result.response;
      const text = response.text();
      
      console.log('✅ Gemini API response received');
      
      return {
        success: true,
        message: text,
        intent: intentResult,
        quickActions: this.generateQuickActions(intentResult.intent, userContext.language),
        source: 'gemini'
      };
    } catch (error) {
      console.error('❌ Gemini API error:', error.message);
      console.error('❌ Full error:', error);
      return this.getFallbackResponse(message, intentResult, userContext);
    }
  }

  // Fallback responses when AI is unavailable
  getFallbackResponse(message, intentResult, userContext) {
    const { intent } = intentResult;
    const isVi = userContext.language === 'vi';
    
    const responses = {
      greeting: {
        vi: `Xin chào ${userContext.userName || 'bạn'}! 👋\n\nTôi là trợ lý ảo của Lalamove. Tôi có thể giúp bạn:\n• 📦 Tra cứu đơn hàng\n• 💰 Tính giá giao hàng\n• 🚚 Thông tin dịch vụ\n• 🔔 Hỗ trợ khiếu nại\n\nBạn cần hỗ trợ gì hôm nay?`,
        en: `Hello ${userContext.userName || 'there'}! 👋\n\nI'm Lalamove's virtual assistant. I can help you with:\n• 📦 Order tracking\n• 💰 Price estimation\n• 🚚 Service information\n• 🔔 Complaint support\n\nHow can I help you today?`
      },
      order_tracking: {
        vi: intentResult.orderCode 
          ? `Tôi sẽ tra cứu đơn hàng ${intentResult.orderCode} cho bạn. Vui lòng đợi trong giây lát... 🔍`
          : `Để tra cứu đơn hàng, bạn vui lòng cung cấp mã đơn hàng (VD: ORD-12345) hoặc vào mục "Đơn hàng" để xem danh sách. 📦`,
        en: intentResult.orderCode
          ? `I'll look up order ${intentResult.orderCode} for you. Please wait a moment... 🔍`
          : `To track your order, please provide the order code (e.g., ORD-12345) or go to "Orders" to view your list. 📦`
      },
      price_inquiry: {
        vi: `💰 **Bảng giá tham khảo:**\n\n🏍️ **Xe máy** (< 5kg): từ 15,000đ\n🚐 **Xe Van** (< 50kg): từ 50,000đ\n🚚 **Xe tải nhỏ** (< 500kg): từ 150,000đ\n🚛 **Xe tải lớn** (< 1000kg): từ 300,000đ\n\n*Giá thực tế phụ thuộc vào khoảng cách và khu vực giao hàng.*\n\nBạn muốn tính giá cụ thể cho tuyến đường nào?`,
        en: `💰 **Price Reference:**\n\n🏍️ **Motorcycle** (< 5kg): from 15,000 VND\n🚐 **Van** (< 50kg): from 50,000 VND\n🚚 **Small Truck** (< 500kg): from 150,000 VND\n🚛 **Large Truck** (< 1000kg): from 300,000 VND\n\n*Actual price depends on distance and delivery area.*\n\nWhich route would you like a quote for?`
      },
      vehicle_info: {
        vi: `🚚 **Các loại xe của Lalamove:**\n\n🏍️ **Xe máy**\n• Tải trọng: < 5kg\n• Kích thước: 40x40x40cm\n• Phù hợp: Tài liệu, đồ ăn, gói nhỏ\n\n🚐 **Xe Van**\n• Tải trọng: < 50kg\n• Phù hợp: Đồ điện tử, đồ gia dụng nhỏ\n\n🚚 **Xe tải nhỏ**\n• Tải trọng: < 500kg\n• Phù hợp: Nội thất, đồ cồng kềnh\n\n🚛 **Xe tải lớn**\n• Tải trọng: < 1000kg\n• Phù hợp: Chuyển nhà, hàng hóa lớn`,
        en: `🚚 **Lalamove Vehicle Types:**\n\n🏍️ **Motorcycle**\n• Capacity: < 5kg\n• Size: 40x40x40cm\n• Suitable for: Documents, food, small packages\n\n🚐 **Van**\n• Capacity: < 50kg\n• Suitable for: Electronics, small appliances\n\n🚚 **Small Truck**\n• Capacity: < 500kg\n• Suitable for: Furniture, bulky items\n\n🚛 **Large Truck**\n• Capacity: < 1000kg\n• Suitable for: Moving, large goods`
      },
      complaint: {
        vi: `🔔 **Hướng dẫn khiếu nại:**\n\n1️⃣ Vào mục "Đơn hàng"\n2️⃣ Chọn đơn hàng cần khiếu nại\n3️⃣ Nhấn "Khiếu nại" ở cuối trang\n4️⃣ Điền thông tin và gửi\n\n⏰ Thời gian xử lý: 24-48 giờ\n📞 Hotline hỗ trợ: 1900-xxxx\n\nBạn có cần hỗ trợ thêm không?`,
        en: `🔔 **Complaint Guide:**\n\n1️⃣ Go to "Orders"\n2️⃣ Select the order to complain about\n3️⃣ Tap "Complaint" at the bottom\n4️⃣ Fill in details and submit\n\n⏰ Processing time: 24-48 hours\n📞 Support hotline: 1900-xxxx\n\nDo you need further assistance?`
      },
      cancel_order: {
        vi: `❌ **Hướng dẫn hủy đơn:**\n\n1️⃣ Vào "Đơn hàng"\n2️⃣ Chọn đơn cần hủy\n3️⃣ Nhấn "Hủy đơn"\n4️⃣ Chọn lý do và xác nhận\n\n⚠️ **Lưu ý:**\n• Chỉ hủy được đơn chưa có tài xế nhận\n• Đơn đã lấy hàng có thể bị tính phí\n\nBạn cần hủy đơn nào?`,
        en: `❌ **Cancel Order Guide:**\n\n1️⃣ Go to "Orders"\n2️⃣ Select order to cancel\n3️⃣ Tap "Cancel Order"\n4️⃣ Select reason and confirm\n\n⚠️ **Note:**\n• Can only cancel orders not yet picked up\n• Picked up orders may incur fees\n\nWhich order do you want to cancel?`
      },
      contact_support: {
        vi: `📞 **Liên hệ hỗ trợ:**\n\n📱 Hotline: 1900-xxxx (8h-22h)\n📧 Email: support@lalamove.com\n💬 Chat: Bạn đang ở đây!\n\nNhân viên hỗ trợ sẽ phản hồi trong vòng 5-10 phút trong giờ làm việc.\n\nBạn muốn chuyển sang chat với nhân viên hỗ trợ không?`,
        en: `📞 **Contact Support:**\n\n📱 Hotline: 1900-xxxx (8am-10pm)\n📧 Email: support@lalamove.com\n💬 Chat: You're here!\n\nSupport staff will respond within 5-10 minutes during working hours.\n\nWould you like to transfer to a support agent?`
      },
      thanks: {
        vi: `Không có gì ạ! 😊 Rất vui được hỗ trợ bạn.\n\nNếu cần thêm trợ giúp, đừng ngại nhắn cho tôi nhé! 💬`,
        en: `You're welcome! 😊 Happy to help.\n\nIf you need more assistance, feel free to message me! 💬`
      },
      general: {
        vi: `Cảm ơn bạn đã liên hệ! 💬\n\nTôi có thể hỗ trợ bạn về:\n• 📦 Tra cứu đơn hàng\n• 💰 Tính giá giao hàng\n• 🚚 Thông tin dịch vụ\n• 🔔 Khiếu nại\n\nVui lòng cho tôi biết bạn cần hỗ trợ gì cụ thể?`,
        en: `Thank you for contacting us! 💬\n\nI can help you with:\n• 📦 Order tracking\n• 💰 Price estimation\n• 🚚 Service information\n• 🔔 Complaints\n\nPlease let me know what you specifically need help with?`
      }
    };
    
    const responseText = responses[intent]?.[isVi ? 'vi' : 'en'] || responses.general[isVi ? 'vi' : 'en'];
    
    return {
      success: true,
      message: responseText,
      intent: intentResult,
      quickActions: this.generateQuickActions(intent, userContext.language),
      source: 'fallback'
    };
  }
}

// Export singleton instance
module.exports = new AIService();
