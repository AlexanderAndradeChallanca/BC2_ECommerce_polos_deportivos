const { DataTypes } = require('sequelize');
const { sequelize } = require('../config/database');

const ProductoColor = sequelize.define('ProductoColor', {
  producto_id: {
    type: DataTypes.INTEGER,
    primaryKey: true,
  },
  color_id: {
    type: DataTypes.INTEGER,
    primaryKey: true,
  },
}, {
  tableName: 'ProductoColores',
  timestamps: false,
});

module.exports = ProductoColor;
