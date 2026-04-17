-- ELIMINAR POLÍTICAS PREVIAS SI EXISTEN
do $$
declare
    policy_name text;
    table_name text;
begin
    for table_name, policy_name in
        select tablename, policyname
        from pg_policies
        where schemaname = 'public'
    loop
        execute format('drop policy if exists %I on %I', policy_name, table_name);
    end loop;
end $$;

--------------------------------------------------
-- ACTIVAR ROW LEVEL SECURITY (RLS)
--------------------------------------------------
alter table usuarios enable row level security;
alter table pedidos enable row level security;
alter table detalle_pedido enable row level security;
alter table mesas enable row level security;
alter table productos enable row level security;
alter table categorias enable row level security;
alter table mesero_mesas enable row level security;
alter table pagos enable row level security;
alter table eventos_pedido enable row level security;
alter table sesiones_usuario enable row level security;
alter table eventos_analitica enable row level security;
alter table roles enable row level security;

--------------------------------------------------
-- ELIMINAR FUNCIONES PREVIAS SI EXISTEN
--------------------------------------------------
drop function if exists obtener_rol_usuario_actual();

--------------------------------------------------
-- FUNCIÓN AUXILIAR: obtener rol actual del usuario
--------------------------------------------------
create or replace function obtener_rol_usuario_actual() 
returns varchar as $$
    select roles.nombre 
    from usuarios 
    join roles on usuarios.id_rol = roles.id 
    where usuarios.id = auth.uid()
    limit 1;
$$ language sql stable;

--------------------------------------------------
-- POLÍTICAS PARA ROLES
--------------------------------------------------
create policy "todos_ven_roles"
on roles
for select
using (true);

--------------------------------------------------
-- POLÍTICAS PARA USUARIOS
--------------------------------------------------
-- ADMINISTRADOR: acceso total a usuarios
create policy "administrador_usuarios_todos"
on usuarios
for all
using (
    auth.uid() in (
        select id from usuarios 
        where id_rol in (select id from roles where nombre = 'admin')
    )
);

-- USUARIO VE SU PROPIO PERFIL
create policy "usuario_ve_su_perfil"
on usuarios
for select
using (auth.uid() = id);

--------------------------------------------------
-- POLÍTICAS PARA PRODUCTOS
--------------------------------------------------
-- TODOS: ver productos activos
create policy "todos_ven_productos"
on productos
for select
using (disponible = true);

-- ADMINISTRADOR: gestionar productos
create policy "administrador_gestiona_productos"
on productos
for all
using (
    auth.uid() in (
        select id from usuarios 
        where id_rol in (select id from roles where nombre = 'admin')
    )
);

--------------------------------------------------
-- POLÍTICAS PARA CATEGORIAS
--------------------------------------------------
-- TODOS: ver categorías activas
create policy "todos_ven_categorias"
on categorias
for select
using (activo = true);

-- ADMINISTRADOR: gestionar categorías
create policy "administrador_gestiona_categorias"
on categorias
for all
using (
    auth.uid() in (
        select id from usuarios 
        where id_rol in (select id from roles where nombre = 'admin')
    )
);

--------------------------------------------------
-- POLÍTICAS PARA MESAS
--------------------------------------------------
-- TODOS: ver mesas
create policy "todos_ven_mesas"
on mesas
for select
using (true);

-- ADMINISTRADOR: gestionar mesas
create policy "administrador_gestiona_mesas"
on mesas
for all
using (
    auth.uid() in (
        select id from usuarios 
        where id_rol in (select id from roles where nombre = 'admin')
    )
);

--------------------------------------------------
-- POLÍTICAS PARA PEDIDOS
--------------------------------------------------

-- CLIENTE: crear pedidos (sin autenticación específica)
create policy "cliente_crea_pedidos"
on pedidos
for insert
with check (true);

-- CLIENTE: ver su pedido
create policy "cliente_ve_su_pedido"
on pedidos
for select
using (true);

-- MESERO: ver sus mesas y pedidos
create policy "mesero_ve_sus_pedidos"
on pedidos
for select
using (
    id_mesero_asignado = auth.uid()
    or
    id_mesa in (
        select id_mesa from mesero_mesas 
        where id_mesero = auth.uid() and activo = true
    )
);

-- MESERO: actualizar pedidos de sus mesas
create policy "mesero_actualiza_pedidos"
on pedidos
for update
using (
    id_mesero_asignado = auth.uid()
    or
    id_mesa in (
        select id_mesa from mesero_mesas 
        where id_mesero = auth.uid() and activo = true
    )
);

-- COCINA: ver pedidos aprobados, en_preparacion y listos
create policy "cocina_ve_pedidos"
on pedidos
for select
using (
    auth.uid() in (
        select id from usuarios 
        where id_rol in (select id from roles where nombre = 'cocina')
    )
    and
    id_estado in (
        select id from estados_pedido 
        where nombre in ('aprobado', 'en_preparacion', 'listo')
    )
);

-- CAJERO: ver pedidos entregados y listos para cobrar
create policy "cajero_ve_pedidos"
on pedidos
for select
using (
    auth.uid() in (
        select id from usuarios 
        where id_rol in (select id from roles where nombre = 'cajero')
    )
    and
    id_estado in (
        select id from estados_pedido 
        where nombre in ('entregado', 'listo')
    )
);

-- CAJERO: actualizar pedidos a cerrado
create policy "cajero_cierra_pedidos"
on pedidos
for update
using (
    auth.uid() in (
        select id from usuarios 
        where id_rol in (select id from roles where nombre = 'cajero')
    )
);

-- ADMINISTRADOR: acceso total a pedidos
create policy "administrador_gestiona_pedidos"
on pedidos
for all
using (
    auth.uid() in (
        select id from usuarios 
        where id_rol in (select id from roles where nombre = 'admin')
    )
);

--------------------------------------------------
-- POLÍTICAS PARA DETALLE_PEDIDO
--------------------------------------------------

-- CLIENTE: ver detalles de pedidos
create policy "cliente_ve_detalle"
on detalle_pedido
for select
using (true);

-- MESERO: ver detalles de sus pedidos
create policy "mesero_ve_detalles"
on detalle_pedido
for select
using (
    id_pedido in (
        select id from pedidos 
        where id_mesero_asignado = auth.uid()
        or id_mesa in (
            select id_mesa from mesero_mesas 
            where id_mesero = auth.uid() and activo = true
        )
    )
);

-- COCINA: ver detalles de pedidos en preparación
create policy "cocina_ve_detalles"
on detalle_pedido
for select
using (
    id_pedido in (
        select id from pedidos 
        where id_estado in (
            select id from estados_pedido 
            where nombre in ('aprobado', 'en_preparacion', 'listo')
        )
    )
);

-- ADMINISTRADOR: acceso total a detalles
create policy "administrador_gestiona_detalles"
on detalle_pedido
for all
using (
    auth.uid() in (
        select id from usuarios 
        where id_rol in (select id from roles where nombre = 'admin')
    )
);

--------------------------------------------------
-- POLÍTICAS PARA MESERO_MESAS
--------------------------------------------------

-- ADMINISTRADOR: gestionar asignaciones
create policy "administrador_gestiona_asignaciones"
on mesero_mesas
for all
using (
    auth.uid() in (
        select id from usuarios 
        where id_rol in (select id from roles where nombre = 'admin')
    )
);

-- MESERO: ver sus mesas asignadas
create policy "mesero_ve_sus_mesas"
on mesero_mesas
for select
using (id_mesero = auth.uid() and activo = true);

--------------------------------------------------
-- POLÍTICAS PARA PAGOS
--------------------------------------------------

-- CAJERO: ver y crear pagos
create policy "cajero_gestiona_pagos"
on pagos
for all
using (
    id_cajero = auth.uid()
    or
    auth.uid() in (
        select id from usuarios 
        where id_rol in (select id from roles where nombre = 'admin')
    )
);

-- ADMINISTRADOR: acceso total a pagos
create policy "administrador_ve_pagos"
on pagos
for select
using (
    auth.uid() in (
        select id from usuarios 
        where id_rol in (select id from roles where nombre = 'admin')
    )
);

--------------------------------------------------
-- POLÍTICAS PARA EVENTOS_PEDIDO
--------------------------------------------------

-- ADMINISTRADOR: ver eventos de auditoría
create policy "administrador_ve_eventos"
on eventos_pedido
for select
using (
    auth.uid() in (
        select id from usuarios 
        where id_rol in (select id from roles where nombre = 'admin')
    )
);

-- SISTEMA: crear eventos
create policy "sistema_crea_eventos"
on eventos_pedido
for insert
with check (true);

--------------------------------------------------
-- POLÍTICAS PARA SESIONES_USUARIO
--------------------------------------------------

-- ADMINISTRADOR: ver todas las sesiones
create policy "administrador_ve_sesiones"
on sesiones_usuario
for select
using (
    auth.uid() in (
        select id from usuarios 
        where id_rol in (select id from roles where nombre = 'admin')
    )
);

-- USUARIO: ver sus propias sesiones
create policy "usuario_ve_sus_sesiones"
on sesiones_usuario
for select
using (id_usuario = auth.uid());

-- SISTEMA: crear sesiones
create policy "sistema_crea_sesiones"
on sesiones_usuario
for insert
with check (true);

-- USUARIO: actualizar su sesión (cerrar)
create policy "usuario_cierra_sesion"
on sesiones_usuario
for update
using (id_usuario = auth.uid());

--------------------------------------------------
-- POLÍTICAS PARA EVENTOS_ANALITICA
--------------------------------------------------

-- ADMINISTRADOR: ver eventos analíticos
create policy "administrador_ve_analitica"
on eventos_analitica
for select
using (
    auth.uid() in (
        select id from usuarios 
        where id_rol in (select id from roles where nombre = 'admin')
    )
);

-- SISTEMA: crear eventos analíticos
create policy "sistema_crea_analitica"
on eventos_analitica
for insert
with check (true);