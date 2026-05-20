const { DataTypes } = require('sequelize');
const { sequelize } = require('../config/database');

const Color = sequelize.define('Color', {
  id: {
    type: DataTypes.INTEGER,
    primaryKey: true,
    autoIncrement: true,
  },
  nombre: {
    type: DataTypes.STRING(50),
    allowNull: false,
  },
  codigo_hex: {
    type: DataTypes.STRING(7),
    allowNull: false,
  },
}, {
  tableName: 'Colores',
  timestamps: false,
});

module.exports = Color;
