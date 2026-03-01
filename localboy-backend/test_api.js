// End-to-end test for LocalBoy API
const http = require('http');

const BASE = 'http://localhost:3000/api';

function request(method, path, body) {
    return new Promise((resolve, reject) => {
        const url = new URL(BASE + path);
        const data = body ? JSON.stringify(body) : null;
        const options = {
            hostname: url.hostname,
            port: url.port,
            path: url.pathname,
            method,
            headers: {
                'Content-Type': 'application/json',
                ...(global.TOKEN ? { Authorization: `Bearer ${global.TOKEN}` } : {}),
            },
        };
        const req = http.request(options, (res) => {
            let body = '';
            res.on('data', (c) => (body += c));
            res.on('end', () => {
                try { resolve({ status: res.statusCode, data: JSON.parse(body) }); }
                catch { resolve({ status: res.statusCode, data: body }); }
            });
        });
        req.on('error', reject);
        if (data) req.write(data);
        req.end();
    });
}

async function test() {
    console.log('=== LocalBoy API E2E Test ===\n');

    // 1. Send OTP to tourist
    console.log('1. Tourist: Send OTP');
    const otpRes = await request('POST', '/auth/send-otp', { phone: '+911234567890' });
    console.log(`   Status: ${otpRes.status} | OTP: ${otpRes.data.otp}\n`);
    const touristOtp = otpRes.data.otp;

    // 2. Tourist verifies OTP (registers as tourist)
    console.log('2. Tourist: Verify OTP');
    const touristAuth = await request('POST', '/auth/verify-otp', {
        phone: '+911234567890', otp: touristOtp, name: 'Tourist User',
    });
    console.log(`   Status: ${touristAuth.status} | Role: ${touristAuth.data.user?.role} | ID: ${touristAuth.data.user?.id}\n`);
    const touristToken = touristAuth.data.token;

    // 3. Driver: Send OTP
    console.log('3. Driver: Send OTP');
    const driverOtpRes = await request('POST', '/auth/send-otp', { phone: '+919876543210' });
    console.log(`   Status: ${driverOtpRes.status} | OTP: ${driverOtpRes.data.otp}\n`);

    // 4. Driver: Verify OTP (registers as driver)
    console.log('4. Driver: Verify OTP (role=driver)');
    const driverAuth = await request('POST', '/auth/verify-otp', {
        phone: '+919876543210', otp: driverOtpRes.data.otp,
        name: 'Raj Kumar', email: 'raj@driver.com', role: 'driver',
    });
    console.log(`   Status: ${driverAuth.status} | Role: ${driverAuth.data.user?.role} | Name: ${driverAuth.data.user?.name}\n`);
    global.TOKEN = driverAuth.data.token;

    // 5. Driver: Check document status
    console.log('5. Driver: Check document status');
    const docStatus = await request('GET', '/documents/status');
    console.log(`   Status: ${docStatus.status} | All uploaded: ${docStatus.data.all_uploaded} | Missing: ${JSON.stringify(docStatus.data.missing)}\n`);

    // 6. Driver: List documents
    console.log('6. Driver: List my documents');
    const docList = await request('GET', '/documents/my-documents');
    console.log(`   Status: ${docList.status} | Docs: ${docList.data?.length}\n`);

    // 7. Create a booking as tourist (using tourist token)
    global.TOKEN = touristToken;
    console.log('7. Tourist: Create booking');
    const bookingRes = await request('POST', '/bookings', {
        trip_date: '2026-03-15',
        start_time: '09:00',
        package_type: 'half_day',
        hotel_address: 'Taj Hotel, Panaji, Goa',
        hotel_lat: 15.4909,
        hotel_lng: 73.8278,
    });
    console.log(`   Status: ${bookingRes.status} | Code: ${bookingRes.data.booking_code} | ID: ${bookingRes.data.id}\n`);

    if (bookingRes.status !== 201) {
        console.log('   ⚠ Booking creation may require POIs. Continuing with driver test...\n');
    }

    // 8. Driver: Accept ride (if booking was created)
    global.TOKEN = driverAuth.data.token;
    if (bookingRes.data.booking_code) {
        console.log(`8. Driver: Accept ride with code ${bookingRes.data.booking_code}`);
        const acceptRes = await request('POST', '/driver/accept-ride', {
            booking_code: bookingRes.data.booking_code,
        });
        console.log(`   Status: ${acceptRes.status} | New status: ${acceptRes.data.status}\n`);

        // 9. Driver: My rides
        console.log('9. Driver: List my rides');
        const myRides = await request('GET', '/driver/my-rides');
        console.log(`   Status: ${myRides.status} | Rides count: ${myRides.data?.length}\n`);

        // 10. Driver: Start ride
        if (acceptRes.data.id) {
            console.log('10. Driver: Start ride (in_progress)');
            const startRes = await request('PATCH', `/driver/ride/${acceptRes.data.id}/status`, {
                status: 'in_progress',
            });
            console.log(`   Status: ${startRes.status}\n`);
        }
    } else {
        console.log('8-10. Skipped (no booking code)\n');
    }

    console.log('=== Test Complete ===');
}

test().catch(console.error);
