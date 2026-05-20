const { DataTypes } = require('sequelize');
const { sequelize } = require('../config/database');

const Talla = sequelize.define('Talla', {
  id: {
    type: DataTypes.INTEGER,
    primaryKey: true,
    autoIncrement: true,
  },
  nombre: {
    type: DataTypes.STRING(10),
    allowNull: false,
    unique: true,
  },
}, {
  tableName: 'Tallas',
  timestamps: false,
});

module.exports = Talla;
