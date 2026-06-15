/**
 * Test Chat API Script
 * Run this to test chat functionality
 */

const http = require('http');

// Test data - Test recent orders feature
const testMessage = {
  message: "Xem đơn hàng gần đây của tôi",
  language: "vi"
};

// First login to get a valid token
const loginData = JSON.stringify({
  email: "test123@gmail.com",
  password: "Trongkhang205@"
});

const loginOptions = {
  hostname: 'localhost',
  port: 3000,
  path: '/api/auth/login',
  method: 'POST',
  headers: {
    'Content-Type': 'application/json',
    'Content-Length': Buffer.byteLength(loginData)
  }
};

console.log('🔐 Step 1: Logging in...');

const loginReq = http.request(loginOptions, (loginRes) => {
  let loginBody = '';
  
  loginRes.on('data', (chunk) => {
    loginBody += chunk;
  });
  
  loginRes.on('end', () => {
    console.log('📥 Login response:', loginRes.statusCode);
    
    try {
      const loginResult = JSON.parse(loginBody);
      
      if (loginResult.status === 'success' && loginResult.data?.token) {
        console.log('✅ Login successful! Token received.');
        testChatAPI(loginResult.data.token);
      } else {
        console.log('❌ Login failed:', loginResult.message);
        console.log('Full response:', loginBody);
      }
    } catch (e) {
      console.log('❌ Parse error:', e.message);
      console.log('Raw response:', loginBody);
    }
  });
});

loginReq.on('error', (e) => {
  console.log('❌ Connection error:', e.message);
  console.log('Make sure server is running: node server.js');
});

loginReq.write(loginData);
loginReq.end();

// Test chat API with token
function testChatAPI(token) {
  console.log('\n💬 Step 2: Testing Chat API...');
  
  const chatData = JSON.stringify(testMessage);
  
  const chatOptions = {
    hostname: 'localhost',
    port: 3000,
    path: '/api/chat/message',
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
      'Authorization': `Bearer ${token}`,
      'Content-Length': Buffer.byteLength(chatData)
    }
  };
  
  const chatReq = http.request(chatOptions, (chatRes) => {
    let chatBody = '';
    
    chatRes.on('data', (chunk) => {
      chatBody += chunk;
    });
    
    chatRes.on('end', () => {
      console.log('📥 Chat response status:', chatRes.statusCode);
      
      try {
        const chatResult = JSON.parse(chatBody);
        
        if (chatResult.status === 'success') {
          console.log('\n✅ Chat API working!');
          console.log('🤖 AI Response:', chatResult.data?.message);
          console.log('📋 Intent:', JSON.stringify(chatResult.data?.intent, null, 2));
          console.log('⚡ Quick Actions:', JSON.stringify(chatResult.data?.quickActions, null, 2));
          console.log('📡 Source:', chatResult.data?.source);
        } else {
          console.log('❌ Chat failed:', chatResult.message);
          if (chatResult.details) {
            console.log('📝 Details:', chatResult.details);
          }
        }
      } catch (e) {
        console.log('❌ Parse error:', e.message);
        console.log('Raw response:', chatBody);
      }
    });
  });
  
  chatReq.on('error', (e) => {
    console.log('❌ Chat request error:', e.message);
  });
  
  chatReq.write(chatData);
  chatReq.end();
}
