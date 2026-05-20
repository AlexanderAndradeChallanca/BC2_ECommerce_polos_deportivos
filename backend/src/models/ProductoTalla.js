const { DataTypes } = require('sequelize');
const { sequelize } = require('../config/database');

const ProductoTalla = sequelize.define('ProductoTalla', {
  producto_id: {
    type: DataTypes.INTEGER,
    primaryKey: true,
  },
  talla_id: {
    type: DataTypes.INTEGER,
    primaryKey: true,
  },
  stock_talla: {
    type: DataTypes.INTEGER,
    defaultValue: 0,
    validate: { min: 0 },
  },
}, {
  tableName: 'ProductoTallas',
  timestamps: false,
});

module.exports = ProductoTalla;
