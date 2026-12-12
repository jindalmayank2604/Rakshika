import app from '../src/app.js';
import { query, pool } from '../src/config/db.js';

async function runTwoClientTest() {
  const server = app.listen(5003);
  const baseUrl = 'http://127.0.0.1:5003/api';

  try {
    console.log('=== STEP 1: USER A REGISTRATION & AUTH ===');
    const uniqueSuffix = Date.now().toString().slice(-6);
    const userAEmail = `usera_${uniqueSuffix}@wesafe-test.in`;
    const regResA = await fetch(`${baseUrl}/auth/register`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ name: 'Test User A', email: userAEmail, phone: `9876${uniqueSuffix}`, password: 'password123' })
    });
    const regDataA = await regResA.json();
    console.log('User A Registered:', regDataA.success, 'Token received:', !!regDataA.token);
    const tokenA = regDataA.token;

    console.log('\n=== STEP 2: USER A SUBMITS INCIDENT TO MYSQL ===');
    const reportPayload = {
      title: 'Broken CCTV and Pitch Dark Alley',
      category: 'Broken CCTV',
      description: 'Street cameras broken, zero visibility after 8pm.',
      latitude: 30.7250,
      longitude: 76.7650,
      address: 'Sector 22 Market Alley, Chandigarh',
      city: 'Chandigarh',
      severity: 'High'
    };

    const postRes = await fetch(`${baseUrl}/reports`, {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        Authorization: `Bearer ${tokenA}`
      },
      body: JSON.stringify(reportPayload)
    });
    const postData = await postRes.json();
    console.log('POST /api/reports Status:', postRes.status, 'Success:', postData.success);
    console.log('Created Report ID in MySQL:', postData.data?.id, 'Title:', postData.data?.title);

    console.log('\n=== STEP 3: DIRECT MYSQL VERIFICATION ===');
    const dbCheck = await query(
      'SELECT id, user_id, title, category_id, latitude, longitude, severity, status, created_at FROM incident_reports WHERE id = ?',
      [postData.data.id]
    );
    console.log('Direct MySQL Query Result:', dbCheck.rows[0]);

    console.log('\n=== STEP 4: CLEANUP TEST RECORDS ===');
    await query('DELETE FROM incident_reports WHERE id = ?', [postData.data.id]);
    await query('DELETE FROM users WHERE id = ?', [regDataA.user.id]);
    console.log('Test records cleaned up.');
  } finally {
    server.close();
    await pool.end();
  }
}

runTwoClientTest();
