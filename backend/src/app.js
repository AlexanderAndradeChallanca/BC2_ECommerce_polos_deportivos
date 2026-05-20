const express = require('express');
const cors = require('cors');
require('dotenv').config();

const { testConnection } = require('./config/database');

const app = express();
const PORT = process.env.PORT || 3000;

app.use(cors());
app.use(express.json());

// Ruta de salud
app.get('/api/health', (req, res) => {
  res.json({ status: 'OK', message: 'API B2C E-Commerce funcionando' });
});

// Ejemplo de ruta usando Sequelize
app.get('/api/productos/destacados', async (req, res) => {
  try {
    const { Producto, Categoria, ProductoImagen } = require('./models');
    const productos = await Producto.findAll({
      where: { destacado: true, activo: true },
      include: [
        { model: Categoria, attributes: ['nombre'] },
        { model: ProductoImagen, as: 'imagenes', attributes: ['url', 'orden'] },
      ],
    });
    res.json(productos);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

// Ejemplo de ruta usando mssql directo
app.get('/api/productos/mssql', async (req, res) => {
  try {
    const { getConnection } = require('./config/mssql-pool');
    const pool = await getConnection();
    const result = await pool.request().query(`
      SELECT p.id, p.nombre, p.precio, c.nombre AS categoria,
        (SELECT TOP 1 url FROM ProductoImagenes WHERE producto_id = p.id ORDER BY orden) AS imagen
      FROM Productos p
      INNER JOIN Categorias c ON c.id = p.categoria_id
      WHERE p.activo = 1
    `);
    res.json(result.recordset);
  } catch (error) {
    res.status(500).json({ error: error.message });
  }
});

const start = async () => {
  await testConnection();
  app.listen(PORT, () => {
    console.log(`Servidor corriendo en http://localhost:${PORT}`);
  });
};

start();
