import bcrypt from 'bcryptjs';
import { query, pool } from '../config/db.js';
import dotenv from 'dotenv';
dotenv.config();

async function seedAdmin() {
  const name = process.env.ADMIN_NAME || 'WeSafe Security Admin';
  const email = (process.env.ADMIN_EMAIL || 'admin@wesafe.org').toLowerCase();
  const phone = process.env.ADMIN_PHONE || '+91 90000 00001';
  const password = process.env.ADMIN_PASSWORD || 'AdminSecure2026!';

  try {
    console.log(`Checking admin existence for ${email}...`);
    const existing = await query('SELECT id FROM users WHERE email = ?', [email]);

    const salt = await bcrypt.genSalt(10);
    const hash = await bcrypt.hash(password, salt);

    if (existing.rows.length > 0) {
      const adminId = existing.rows[0].id;
      console.log(`Admin account exists (ID: ${adminId}). Updating credentials and role...`);
      await query(
        'UPDATE users SET role = ?, password_hash = ?, name = ?, updated_at = CURRENT_TIMESTAMP WHERE email = ?',
        ['admin', hash, name, email]
      );
      await query('INSERT IGNORE INTO user_roles (user_id, role_id, assigned_by) VALUES (?, 3, ?)', [adminId, adminId]);
      console.log('✅ Admin user updated successfully.');
    } else {
      console.log('Creating new admin user...');
      const res = await query(
        'INSERT INTO users (name, email, phone, password_hash, role, is_demo) VALUES (?, ?, ?, ?, ?, FALSE)',
        [name, email, phone, hash, 'admin']
      );
      const adminId = res.insertId;
      await query('INSERT IGNORE INTO user_profiles (user_id, home_city) VALUES (?, ?)', [adminId, 'Chandigarh']);
      await query('INSERT IGNORE INTO user_roles (user_id, role_id, assigned_by) VALUES (?, 3, ?)', [adminId, adminId]);
      await query('INSERT IGNORE INTO admins (admin_id, badge_number) VALUES (?, ?)', [adminId, `WS-ADM-${adminId}`]);
      console.log(`✅ Admin user created with ID: ${adminId}`);
    }
  } catch (err) {
    console.error('❌ Failed to seed admin:', err.message);
  } finally {
    await pool.end();
  }
}

seedAdmin();
