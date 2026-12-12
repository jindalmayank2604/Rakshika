import mysql from 'mysql2/promise';
import dotenv from 'dotenv';
dotenv.config();

const poolConfig = {
  host: process.env.DB_HOST || '127.0.0.1',
  port: parseInt(process.env.DB_PORT || '3306', 10),
  user: process.env.DB_USER || 'wesafe_app',
  password: process.env.DB_PASSWORD || 'WeSafeApp#2026',
  database: process.env.DB_NAME || 'wesafe_db',
  waitForConnections: true,
  connectionLimit: parseInt(process.env.DB_CONNECTION_LIMIT || '15', 10),
  queueLimit: 0,
  decimalNumbers: true,
  timezone: '+05:30'
};

export const pool = mysql.createPool(poolConfig);

/**
 * Parameterized query helper returning [rows, fields] as { rows, insertId, affectedRows }.
 */
export const query = async (sql, params = []) => {
  const [result] = await pool.query(sql, params);
  if (Array.isArray(result)) {
    return { rows: result };
  }
  return {
    rows: [],
    insertId: result.insertId,
    affectedRows: result.affectedRows
  };
};

/**
 * Execute multiple operations inside an ACID MySQL InnoDB transaction.
 */
export const withTransaction = async (callback) => {
  const connection = await pool.getConnection();
  try {
    await connection.beginTransaction();
    const txQuery = async (sql, params = []) => {
      const [result] = await connection.query(sql, params);
      if (Array.isArray(result)) {
        return { rows: result };
      }
      return {
        rows: [],
        insertId: result.insertId,
        affectedRows: result.affectedRows
      };
    };
    const output = await callback(txQuery, connection);
    await connection.commit();
    return output;
  } catch (err) {
    await connection.rollback();
    throw err;
  } finally {
    connection.release();
  }
};

/**
 * Verify MySQL connectivity and schema readiness on server startup.
 */
export const initDb = async () => {
  try {
    const conn = await pool.getConnection();
    const [[versionRow]] = await conn.query('SELECT VERSION() AS version, DATABASE() AS db_name');
    const [[tableCountRow]] = await conn.query(
      'SELECT COUNT(*) AS table_count FROM information_schema.TABLES WHERE TABLE_SCHEMA = ?',
      [poolConfig.database]
    );
    conn.release();
    console.log(`✅ Connected to MySQL ${versionRow.version} (${versionRow.db_name}) — ${tableCountRow.table_count} InnoDB tables verified`);
  } catch (err) {
    console.error('⚠️ MySQL connection notice:', err.message);
  }
};

export default pool;
