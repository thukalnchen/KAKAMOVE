-- =============================================
-- AI Chatbot Database Schema
-- Run this script to add chat tables to your database
-- =============================================

-- Chat Sessions Table
CREATE TABLE IF NOT EXISTS chat_sessions (
    id SERIAL PRIMARY KEY,
    user_id INTEGER REFERENCES users(id) ON DELETE CASCADE,
    started_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    ended_at TIMESTAMP,
    context JSONB DEFAULT '{}',
    status VARCHAR(20) DEFAULT 'active' CHECK (status IN ('active', 'closed', 'transferred')),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Chat Messages Table
CREATE TABLE IF NOT EXISTS chat_messages (
    id SERIAL PRIMARY KEY,
    session_id INTEGER REFERENCES chat_sessions(id) ON DELETE CASCADE,
    sender_type VARCHAR(20) NOT NULL CHECK (sender_type IN ('user', 'ai', 'support')),
    message TEXT NOT NULL,
    metadata JSONB DEFAULT '{}',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- FAQ Knowledge Base Table (for future expansion)
CREATE TABLE IF NOT EXISTS faq_knowledge (
    id SERIAL PRIMARY KEY,
    question TEXT NOT NULL,
    answer TEXT NOT NULL,
    category VARCHAR(50),
    keywords TEXT[],
    priority INTEGER DEFAULT 0,
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Indexes for better performance
CREATE INDEX IF NOT EXISTS idx_chat_sessions_user_id ON chat_sessions(user_id);
CREATE INDEX IF NOT EXISTS idx_chat_sessions_status ON chat_sessions(status);
CREATE INDEX IF NOT EXISTS idx_chat_messages_session_id ON chat_messages(session_id);
CREATE INDEX IF NOT EXISTS idx_chat_messages_created_at ON chat_messages(created_at);
CREATE INDEX IF NOT EXISTS idx_faq_knowledge_category ON faq_knowledge(category);
CREATE INDEX IF NOT EXISTS idx_faq_knowledge_keywords ON faq_knowledge USING GIN(keywords);

-- Insert default FAQ entries
INSERT INTO faq_knowledge (question, answer, category, keywords, priority) VALUES
('Làm sao để tạo đơn hàng?', 
 'Để tạo đơn hàng, bạn vào trang chủ → nhấn "Giao hàng ngay" → chọn địa chỉ lấy/giao hàng → chọn loại xe → xác nhận đơn hàng.',
 'order', ARRAY['tạo đơn', 'đặt hàng', 'order', 'create'], 10),

('Giá giao hàng tính như thế nào?',
 'Giá giao hàng được tính dựa trên: loại xe, khoảng cách, và phụ phí (nếu có). Công thức: Giá = Phí cơ bản + (Khoảng cách x Đơn giá/km)',
 'pricing', ARRAY['giá', 'phí', 'tính tiền', 'price', 'cost'], 10),

('Làm sao để hủy đơn hàng?',
 'Để hủy đơn: vào "Đơn hàng" → chọn đơn cần hủy → nhấn "Hủy đơn" → chọn lý do. Lưu ý: Đơn đã có tài xế nhận có thể bị tính phí.',
 'order', ARRAY['hủy đơn', 'cancel', 'không muốn'], 9),

('Làm sao để khiếu nại?',
 'Để khiếu nại: vào "Đơn hàng" → chọn đơn cần khiếu nại → nhấn "Khiếu nại" → điền thông tin → gửi. Chúng tôi sẽ phản hồi trong 24-48 giờ.',
 'complaint', ARRAY['khiếu nại', 'complaint', 'report', 'vấn đề'], 9),

('Các loại xe nào có sẵn?',
 'Lalamove có 4 loại xe: Xe máy (<5kg), Xe Van (<50kg), Xe tải nhỏ (<500kg), Xe tải lớn (<1000kg). Chọn loại xe phù hợp với kích thước và trọng lượng hàng của bạn.',
 'vehicle', ARRAY['loại xe', 'xe', 'vehicle', 'xe máy', 'van', 'tải'], 8),

('Thời gian giao hàng là bao lâu?',
 'Thời gian giao hàng phụ thuộc vào khoảng cách và tình trạng giao thông. Thông thường: Nội thành 30-60 phút, Ngoại thành 1-2 giờ.',
 'delivery', ARRAY['thời gian', 'bao lâu', 'time', 'eta'], 8),

('Tôi có thể theo dõi đơn hàng không?',
 'Có! Bạn có thể theo dõi đơn hàng realtime trong mục "Đơn hàng" → chọn đơn → xem bản đồ và vị trí tài xế.',
 'tracking', ARRAY['theo dõi', 'tracking', 'vị trí', 'location'], 8),

('Làm sao liên hệ tài xế?',
 'Sau khi có tài xế nhận đơn, bạn có thể gọi hoặc nhắn tin cho tài xế qua các nút liên hệ trong chi tiết đơn hàng.',
 'contact', ARRAY['liên hệ', 'gọi', 'call', 'tài xế', 'driver'], 7)

ON CONFLICT DO NOTHING;

-- Update trigger for updated_at
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ language 'plpgsql';

-- Apply trigger to chat_sessions
DROP TRIGGER IF EXISTS update_chat_sessions_updated_at ON chat_sessions;
CREATE TRIGGER update_chat_sessions_updated_at
    BEFORE UPDATE ON chat_sessions
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();

-- Apply trigger to faq_knowledge
DROP TRIGGER IF EXISTS update_faq_knowledge_updated_at ON faq_knowledge;
CREATE TRIGGER update_faq_knowledge_updated_at
    BEFORE UPDATE ON faq_knowledge
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();

-- Success message
DO $$
BEGIN
    RAISE NOTICE '✅ AI Chatbot tables created successfully!';
    RAISE NOTICE '📋 Tables: chat_sessions, chat_messages, faq_knowledge';
    RAISE NOTICE '🔑 Default FAQ entries inserted';
END $$;
