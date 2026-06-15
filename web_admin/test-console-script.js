// Quick test script - paste this in browser console

async function testShippersAPI() {
    console.log('=== Testing Shippers API ===');
    
    // Get token
    const token = localStorage.getItem('token') || sessionStorage.getItem('token');
    console.log('Token exists:', !!token);
    console.log('Token (first 50 chars):', token ? token.substring(0, 50) : 'NO TOKEN');
    
    if (!token) {
        console.error('❌ No token found! Please login first.');
        return;
    }
    
    try {
        console.log('\n🔄 Making API call...');
        const response = await fetch('http://localhost:3000/api/admin/shippers', {
            method: 'GET',
            headers: {
                'Content-Type': 'application/json',
                'Authorization': `Bearer ${token}`
            }
        });
        
        console.log('Response status:', response.status);
        console.log('Response ok:', response.ok);
        
        const data = await response.json();
        console.log('\n📦 Response data:', data);
        
        if (data.status === 'success') {
            console.log('✅ Success!');
            console.log('Data type:', typeof data.data);
            console.log('Is array:', Array.isArray(data.data));
            console.log('Length:', data.data ? data.data.length : 'N/A');
            console.log('First shipper:', data.data && data.data[0]);
        } else {
            console.error('❌ API returned error:', data.message);
        }
        
    } catch (error) {
        console.error('❌ Error:', error);
    }
}

// Run test
testShippersAPI();
