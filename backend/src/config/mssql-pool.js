const sql = require('mssql');
require('dotenv').config();

const config = {
  user: process.env.DB_USER,
  password: process.env.DB_PASSWORD,
  server: process.env.DB_HOST || 'localhost',
  port: parseInt(process.env.DB_PORT) || 1433,
  database: process.env.DB_NAME,
  options: {
    encrypt: process.env.DB_ENCRYPT === 'true',
    trustServerCertificate: process.env.DB_TRUST_SERVER_CERT === 'true',
  },
  pool: {
    max: 10,
    min: 0,
    idleTimeoutMillis: 30000,
  },
};

let pool = null;

const getConnection = async () => {
  try {
    if (pool && pool.connected) {
      return pool;
    }
    pool = await sql.connect(config);
    console.log('Conexion a SQL Server establecida correctamente (mssql).');
    return pool;
  } catch (error) {
    console.error('Error al conectar con SQL Server:', error.message);
    throw error;
  }
};

const closeConnection = async () => {
  try {
    if (pool) {
      await pool.close();
      pool = null;
      console.log('Conexion a SQL Server cerrada.');
    }
  } catch (error) {
    console.error('Error al cerrar conexion:', error.message);
  }
};

module.exports = { getConnection, closeConnection, sql };
