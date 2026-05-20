const { sequelize } = require('../config/database');
const Usuario = require('./Usuario');
const Categoria = require('./Categoria');
const Talla = require('./Talla');
const Color = require('./Color');
const Producto = require('./Producto');
const ProductoTalla = require('./ProductoTalla');
const ProductoColor = require('./ProductoColor');
const ProductoImagen = require('./ProductoImagen');
const Carrito = require('./Carrito');
const CarritoItem = require('./CarritoItem');
const Pedido = require('./Pedido');
const DetallePedido = require('./DetallePedido');

// --- Asociaciones ---

// Categoria -> Productos
Categoria.hasMany(Producto, { foreignKey: 'categoria_id' });
Producto.belongsTo(Categoria, { foreignKey: 'categoria_id' });

// Producto <-> Talla (M:N)
Producto.belongsToMany(Talla, {
  through: ProductoTalla,
  foreignKey: 'producto_id',
  otherKey: 'talla_id',
});
Talla.belongsToMany(Producto, {
  through: ProductoTalla,
  foreignKey: 'talla_id',
  otherKey: 'producto_id',
});
Producto.hasMany(ProductoTalla, { foreignKey: 'producto_id' });
ProductoTalla.belongsTo(Producto, { foreignKey: 'producto_id' });
ProductoTalla.belongsTo(Talla, { foreignKey: 'talla_id' });

// Producto <-> Color (M:N)
Producto.belongsToMany(Color, {
  through: ProductoColor,
  foreignKey: 'producto_id',
  otherKey: 'color_id',
});
Color.belongsToMany(Producto, {
  through: ProductoColor,
  foreignKey: 'color_id',
  otherKey: 'producto_id',
});

// Producto -> Imagenes
Producto.hasMany(ProductoImagen, { foreignKey: 'producto_id', as: 'imagenes' });
ProductoImagen.belongsTo(Producto, { foreignKey: 'producto_id' });

// Usuario -> Carrito
Usuario.hasOne(Carrito, { foreignKey: 'usuario_id' });
Carrito.belongsTo(Usuario, { foreignKey: 'usuario_id' });

// Carrito -> Items
Carrito.hasMany(CarritoItem, { foreignKey: 'carrito_id' });
CarritoItem.belongsTo(Carrito, { foreignKey: 'carrito_id' });
CarritoItem.belongsTo(Producto, { foreignKey: 'producto_id' });
CarritoItem.belongsTo(Talla, { foreignKey: 'talla_id' });
CarritoItem.belongsTo(Color, { foreignKey: 'color_id' });

// Usuario -> Pedidos
Usuario.hasMany(Pedido, { foreignKey: 'usuario_id' });
Pedido.belongsTo(Usuario, { foreignKey: 'usuario_id' });

// Pedido -> Detalle
Pedido.hasMany(DetallePedido, { foreignKey: 'pedido_id' });
DetallePedido.belongsTo(Pedido, { foreignKey: 'pedido_id' });
DetallePedido.belongsTo(Producto, { foreignKey: 'producto_id' });
DetallePedido.belongsTo(Talla, { foreignKey: 'talla_id' });
DetallePedido.belongsTo(Color, { foreignKey: 'color_id' });

const syncDatabase = async (force = false) => {
  try {
    await sequelize.sync({ force });
    console.log('Base de datos sincronizada correctamente.');
  } catch (error) {
    console.error('Error al sincronizar base de datos:', error.message);
  }
};

module.exports = {
  sequelize,
  Usuario,
  Categoria,
  Talla,
  Color,
  Producto,
  ProductoTalla,
  ProductoColor,
  ProductoImagen,
  Carrito,
  CarritoItem,
  Pedido,
  DetallePedido,
  syncDatabase,
};
