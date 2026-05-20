const { DataTypes } = require('sequelize');
const { sequelize } = require('../config/database');

const Pedido = sequelize.define('Pedido', {
  id: {
    type: DataTypes.INTEGER,
    primaryKey: true,
    autoIncrement: true,
  },
  usuario_id: {
    type: DataTypes.INTEGER,
    allowNull: false,
  },
  fecha_pedido: {
    type: DataTypes.DATE,
    defaultValue: DataTypes.NOW,
  },
  total: {
    type: DataTypes.DECIMAL(10, 2),
    allowNull: false,
    validate: { min: 0 },
  },
  estado: {
    type: DataTypes.ENUM('pendiente', 'confirmado', 'en_proceso', 'enviado', 'entregado', 'cancelado'),
    defaultValue: 'pendiente',
  },
  estado_pago: {
    type: DataTypes.ENUM('pendiente', 'procesando', 'pagado', 'reembolsado', 'fallido'),
    defaultValue: 'pendiente',
  },
  metodo_pago: {
    type: DataTypes.STRING(50),
  },
  id_transaccion: {
    type: DataTypes.STRING(255),
  },
  direccion_envio: {
    type: DataTypes.TEXT,
    allowNull: false,
  },
  notas: {
    type: DataTypes.TEXT,
  },
  fecha_actualizacion: {
    type: DataTypes.DATE,
    defaultValue: DataTypes.NOW,
  },
}, {
  tableName: 'Pedidos',
  timestamps: false,
});

module.exports = Pedido;
