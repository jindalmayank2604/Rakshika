import bcrypt from 'bcryptjs';
import jwt from 'jsonwebtoken';
import { query, withTransaction } from '../config/db.js';

const JWT_SECRET = process.env.JWT_SECRET || 'rakshika_secure_jwt_secret_token_2026';
const JWT_EXPIRES_IN = process.env.JWT_EXPIRES_IN || '7d';

const COOKIE_OPTIONS = {
  httpOnly: true,
  secure: process.env.NODE_ENV === 'production',
  sameSite: 'lax',
  maxAge: 7 * 24 * 60 * 60 * 1000
};

export const register = async (req, res, next) => {
  try {
    const { name, email, phone, password, home_city } = req.body;

    if (!name || !email || !phone || !password) {
      return res.status(400).json({ success: false, message: 'Name, email, phone number, and password are required.' });
    }

    if (password.length < 6) {
      return res.status(400).json({ success: false, message: 'Password must be at least 6 characters.' });
    }

    const normalizedEmail = email.trim().toLowerCase();
    const trimmedPhone = phone.trim();

    const existingResult = await query('SELECT id FROM users WHERE email = ? OR phone = ?', [normalizedEmail, trimmedPhone]);
    if (existingResult.rows.length > 0) {
      return res.status(409).json({ success: false, message: 'An account with this email or phone already exists. Please log in.' });
    }

    const salt = await bcrypt.genSalt(10);
    const password_hash = await bcrypt.hash(password, salt);

    const user = await withTransaction(async (txQuery) => {
      const insertRes = await txQuery(
        'INSERT INTO users (name, email, phone, password_hash, role, is_demo) VALUES (?, ?, ?, ?, ?, FALSE)',
        [name.trim(), normalizedEmail, trimmedPhone, password_hash, 'user']
      );
      const userId = insertRes.insertId;

      await txQuery(
        'INSERT INTO user_profiles (user_id, home_city) VALUES (?, ?)',
        [userId, home_city ? home_city.trim() : 'Chandigarh']
      );

      await txQuery(
        'INSERT IGNORE INTO user_roles (user_id, role_id, assigned_by) VALUES (?, 1, ?)',
        [userId, userId]
      );

      const userRes = await txQuery(
        'SELECT id, name, email, phone, role, profile_image, created_at FROM users WHERE id = ?',
        [userId]
      );
      return userRes.rows[0];
    });

    const token = jwt.sign(
      { id: user.id, name: user.name, email: user.email, role: user.role },
      JWT_SECRET,
      { expiresIn: JWT_EXPIRES_IN }
    );

    res.cookie('wesafe_token', token, COOKIE_OPTIONS);

    return res.status(201).json({
      success: true,
      message: 'Account created successfully.',
      token,
      user
    });
  } catch (error) {
    next(error);
  }
};

export const login = async (req, res, next) => {
  try {
    const { email, password } = req.body;

    if (!email || !password) {
      return res.status(400).json({ success: false, message: 'Email and password are required.' });
    }

    const normalizedEmail = email.trim().toLowerCase();

    const result = await query(
      `SELECT u.*, up.home_city, up.blood_group, up.preferred_language, up.bio
       FROM users u
       LEFT JOIN user_profiles up ON u.id = up.user_id
       WHERE u.email = ?`,
      [normalizedEmail]
    );
    if (result.rows.length === 0) {
      return res.status(401).json({ success: false, message: 'Invalid email or password.' });
    }

    const user = result.rows[0];

    const isMatch = await bcrypt.compare(password, user.password_hash);
    if (!isMatch) {
      return res.status(401).json({ success: false, message: 'Invalid email or password.' });
    }

    const userPayload = {
      id: user.id,
      name: user.name,
      email: user.email,
      phone: user.phone,
      role: user.role,
      profile_image: user.profile_image,
      home_city: user.home_city || 'Chandigarh',
      blood_group: user.blood_group || 'Unknown',
      preferred_language: user.preferred_language || 'English',
      bio: user.bio || ''
    };

    const token = jwt.sign(
      { id: user.id, name: user.name, email: user.email, role: user.role },
      JWT_SECRET,
      { expiresIn: JWT_EXPIRES_IN }
    );

    res.cookie('wesafe_token', token, COOKIE_OPTIONS);

    return res.status(200).json({
      success: true,
      message: 'Login successful.',
      token,
      user: userPayload
    });
  } catch (error) {
    next(error);
  }
};

export const logout = async (req, res, next) => {
  try {
    res.clearCookie('wesafe_token', COOKIE_OPTIONS);
    return res.status(200).json({
      success: true,
      message: 'Logged out successfully.'
    });
  } catch (error) {
    next(error);
  }
};

export const getMe = async (req, res, next) => {
  try {
    const userId = req.user.id;
    const result = await query(
      `SELECT u.id, u.name, u.email, u.phone, u.role, u.profile_image, u.created_at,
              up.home_city, up.home_address, up.blood_group, up.preferred_language, up.bio, up.sos_message_template
       FROM users u
       LEFT JOIN user_profiles up ON u.id = up.user_id
       WHERE u.id = ?`,
      [userId]
    );

    if (result.rows.length === 0) {
      return res.status(404).json({ success: false, message: 'User not found.' });
    }

    return res.status(200).json({
      success: true,
      user: result.rows[0]
    });
  } catch (error) {
    next(error);
  }
};

export const getProfile = getMe;

export const updateProfile = async (req, res, next) => {
  try {
    const userId = req.user.id;
    const { name, phone, profile_image, home_city, home_address, blood_group, preferred_language, bio } = req.body;

    const updatedUser = await withTransaction(async (txQuery) => {
      await txQuery(
        `UPDATE users
         SET name = COALESCE(?, name),
             phone = COALESCE(?, phone),
             profile_image = COALESCE(?, profile_image),
             updated_at = CURRENT_TIMESTAMP
         WHERE id = ?`,
        [name ? name.trim() : null, phone ? phone.trim() : null, profile_image || null, userId]
      );

      await txQuery(
        `INSERT INTO user_profiles (user_id, home_city, home_address, blood_group, preferred_language, bio)
         VALUES (?, COALESCE(?, 'Chandigarh'), ?, COALESCE(?, 'Unknown'), COALESCE(?, 'English'), ?)
         ON DUPLICATE KEY UPDATE
           home_city = COALESCE(VALUES(home_city), home_city),
           home_address = COALESCE(VALUES(home_address), home_address),
           blood_group = COALESCE(VALUES(blood_group), blood_group),
           preferred_language = COALESCE(VALUES(preferred_language), preferred_language),
           bio = COALESCE(VALUES(bio), bio)`,
        [userId, home_city || null, home_address || null, blood_group || null, preferred_language || null, bio || null]
      );

      const resUser = await txQuery(
        `SELECT u.id, u.name, u.email, u.phone, u.role, u.profile_image, u.updated_at,
                up.home_city, up.home_address, up.blood_group, up.preferred_language, up.bio
         FROM users u
         LEFT JOIN user_profiles up ON u.id = up.user_id
         WHERE u.id = ?`,
        [userId]
      );
      return resUser.rows[0];
    });

    if (!updatedUser) {
      return res.status(404).json({ success: false, message: 'User not found.' });
    }

    return res.status(200).json({
      success: true,
      message: 'Profile updated successfully.',
      user: updatedUser
    });
  } catch (error) {
    next(error);
  }
};

export const forgotPassword = async (req, res, next) => {
  try {
    const { email } = req.body;
    if (!email) {
      return res.status(400).json({ success: false, message: 'Email is required.' });
    }

    await query('SELECT id FROM users WHERE email = ?', [email.trim().toLowerCase()]);

    return res.status(200).json({
      success: true,
      message: 'If the email exists in our system, password reset instructions have been sent.'
    });
  } catch (error) {
    next(error);
  }
};
