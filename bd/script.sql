-- 1. Tabla base (No tiene dependencias)
CREATE TABLE usuarios (
    id_usuario SERIAL PRIMARY KEY,
    email VARCHAR(255) UNIQUE NOT NULL,
    nombre VARCHAR(255) NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    rol VARCHAR(50) NOT NULL
);

-- 2. Prestadores (Depende de usuarios para el administrador)
CREATE TABLE prestadores (
    id_prestador SERIAL PRIMARY KEY,
    razon_social VARCHAR(255) NOT NULL,
    nit VARCHAR(50) UNIQUE NOT NULL,
    estado VARCHAR(50) NOT NULL,
    id_administrador INT NOT NULL,
    CONSTRAINT fk_prestador_admin FOREIGN KEY (id_administrador) REFERENCES usuarios(id_usuario)
);

-- 3. Servicios (Depende de prestadores)
CREATE TABLE servicios (
    id_servicio SERIAL PRIMARY KEY,
    id_prestador INT NOT NULL,
    descripcion VARCHAR(255) NOT NULL,
    estado VARCHAR(50) NOT NULL,
    CONSTRAINT fk_servicio_prestador FOREIGN KEY (id_prestador) REFERENCES prestadores(id_prestador)
);

-- 4. Empleados (Depende de prestadores y usuarios)
CREATE TABLE empleados (
    id_empleado SERIAL PRIMARY KEY,
    id_prestador INT NOT NULL,
    id_usuario INT NOT NULL,
    cargo VARCHAR(100) NOT NULL,
    CONSTRAINT fk_empleado_prestador FOREIGN KEY (id_prestador) REFERENCES prestadores(id_prestador),
    CONSTRAINT fk_empleado_usuario FOREIGN KEY (id_usuario) REFERENCES usuarios(id_usuario)
);

-- 5. Reservas (Depende de usuarios, servicios y empleados)
CREATE TABLE reservas (
    id_reserva SERIAL PRIMARY KEY,
    id_cliente INT NOT NULL, -- Referencia a usuarios
    id_servicio INT NOT NULL,
    id_empleado INT, -- Dependiendo del modelo de negocio, podría ser opcional asignar empleado al instante
    fecha TIMESTAMP NOT NULL,
    estado VARCHAR(50) NOT NULL,
    CONSTRAINT fk_reserva_cliente FOREIGN KEY (id_cliente) REFERENCES usuarios(id_usuario),
    CONSTRAINT fk_reserva_servicio FOREIGN KEY (id_servicio) REFERENCES servicios(id_servicio),
    CONSTRAINT fk_reserva_empleado FOREIGN KEY (id_empleado) REFERENCES empleados(id_empleado)
);

-- ==========================================
-- MÓDULO CRM
-- ==========================================

-- 6. Casos de Servicio (Depende de usuarios, prestadores y reservas)
CREATE TABLE casos_servicio (
    id_caso SERIAL PRIMARY KEY,
    id_cliente INT NOT NULL,
    id_prestador INT NOT NULL,
    id_reserva INT, -- Opcional
    tipo VARCHAR(100) NOT NULL, -- Ej: Soporte, Queja, Duda
    estado VARCHAR(50) NOT NULL, -- Ej: Abierto, En Progreso, Resuelto
    descripcion_segura TEXT NOT NULL,
    CONSTRAINT fk_caso_cliente FOREIGN KEY (id_cliente) REFERENCES usuarios(id_usuario),
    CONSTRAINT fk_caso_prestador FOREIGN KEY (id_prestador) REFERENCES prestadores(id_prestador),
    CONSTRAINT fk_caso_reserva FOREIGN KEY (id_reserva) REFERENCES reservas(id_reserva)
);

-- 7. Interacciones CRM (Depende de usuarios, prestadores y empleados)
CREATE TABLE interacciones_crm (
    id_interaccion SERIAL PRIMARY KEY,
    id_cliente INT NOT NULL,
    id_prestador INT NOT NULL,
    id_empleado INT NOT NULL,
    canal VARCHAR(100) NOT NULL, -- Ej: Email, Teléfono, Presencial
    notas_seguimiento TEXT NOT NULL,
    fecha_registro TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_interaccion_cliente FOREIGN KEY (id_cliente) REFERENCES usuarios(id_usuario),
    CONSTRAINT fk_interaccion_prestador FOREIGN KEY (id_prestador) REFERENCES prestadores(id_prestador),
    CONSTRAINT fk_interaccion_empleado FOREIGN KEY (id_empleado) REFERENCES empleados(id_empleado)
);