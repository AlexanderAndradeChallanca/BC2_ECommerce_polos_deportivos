const { DataTypes } = require('sequelize');
const { sequelize } = require('../config/database');

const CarritoItem = sequelize.define('CarritoItem', {
  id: {
    type: DataTypes.INTEGER,
    primaryKey: true,
    autoIncrement: true,
  },
  carrito_id: {
    type: DataTypes.INTEGER,
    allowNull: false,
  },
  producto_id: {
    type: DataTypes.INTEGER,
    allowNull: false,
  },
  talla_id: {
    type: DataTypes.INTEGER,
  },
  color_id: {
    type: DataTypes.INTEGER,
  },
  cantidad: {
    type: DataTypes.INTEGER,
    defaultValue: 1,
    validate: { min: 1 },
  },
  precio_unitario: {
    type: DataTypes.DECIMAL(10, 2),
    allowNull: false,
    validate: { min: 0 },
  },
}, {
  tableName: 'CarritoItems',
  timestamps: false,
});

module.exports = CarritoItem;
