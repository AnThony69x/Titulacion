-- PRUEBAS SQL RAPIDAS
-- Objetivo: validar estructura, datos base e integridad.
-- Este script NO inserta, actualiza ni elimina datos.

set client_min_messages to warning;

--------------------------------------------------
-- 1) TABLAS CLAVE PRESENTES (debe devolver 13 filas en OK)
--------------------------------------------------
with tablas_esperadas as (
    select unnest(array[
        'roles',
        'usuarios',
        'mesas',
        'mesero_mesas',
        'categorias',
        'productos',
        'estados_pedido',
        'pedidos',
        'detalle_pedido',
        'pagos',
        'eventos_pedido',
        'sesiones_usuario',
        'eventos_analitica'
    ]) as tabla
),
tablas_publicas as (
    select table_name as tabla
    from information_schema.tables
    where table_schema = 'public'
        and table_type = 'BASE TABLE'
)
select
    te.tabla as tabla_esperada,
    case when tp.tabla is not null then 'OK' else 'FALTA' end as estado
from tablas_esperadas te
left join tablas_publicas tp on tp.tabla = te.tabla
order by te.tabla;

do $$
declare
    faltantes int;
begin
    with tablas_esperadas as (
        select unnest(array[
            'roles',
            'usuarios',
            'mesas',
            'mesero_mesas',
            'categorias',
            'productos',
            'estados_pedido',
            'pedidos',
            'detalle_pedido',
            'pagos',
            'eventos_pedido',
            'sesiones_usuario',
            'eventos_analitica'
        ]) as tabla
    )
    select count(*) into faltantes
    from tablas_esperadas te
    left join information_schema.tables t
            on t.table_schema = 'public'
            and t.table_name = te.tabla
            and t.table_type = 'BASE TABLE'
    where t.table_name is null;

    if faltantes > 0 then
        raise exception 'TEST FALLIDO: faltan % tablas esperadas en schema public.', faltantes;
    end if;

    raise notice 'TEST TABLAS OK: 13 tablas principales presentes.';
end;
$$;

-- 2) CONTEO DE REGISTROS (catalogos base y demo)
--------------------------------------------------
with conteos as (
    select 'roles' as tabla, count(*) as cantidad from roles
    union all
    select 'estados_pedido', count(*) from estados_pedido
    union all
    select 'categorias', count(*) from categorias
    union all
    select 'usuarios', count(*) from usuarios
    union all
    select 'mesas', count(*) from mesas
    union all
    select 'productos', count(*) from productos
    union all
    select 'pedidos', count(*) from pedidos
    union all
    select 'detalle_pedido', count(*) from detalle_pedido
    union all
    select 'mesero_mesas', count(*) from mesero_mesas
    union all
    select 'pagos', count(*) from pagos
    union all
    select 'eventos_pedido', count(*) from eventos_pedido
    union all
    select 'sesiones_usuario', count(*) from sesiones_usuario
    union all
    select 'eventos_analitica', count(*) from eventos_analitica
)
select *
from conteos
order by tabla;

--------------------------------------------------
-- 3) VALIDACION MINIMA DE CATALOGOS BASE
-- Esperado: roles >= 5, estados_pedido >= 6, categorias >= 5
--------------------------------------------------
with validaciones as (
    select 'roles >= 5' as prueba, (select count(*) from roles) >= 5 as cumple
    union all
    select 'estados_pedido >= 6', (select count(*) from estados_pedido) >= 6
    union all
    select 'categorias >= 5', (select count(*) from categorias) >= 5
)
select
    prueba,
    case when cumple then 'OK' else 'FALLO' end as estado
from validaciones;

--------------------------------------------------
-- 4) DUPLICADOS EN CAMPOS UNICOS (debe devolver 0 filas)
--------------------------------------------------
select 'usuarios.correo' as prueba, correo as valor, count(*) as repeticiones
from usuarios
group by correo
having count(*) > 1

union all

select 'roles.nombre' as prueba, nombre as valor, count(*) as repeticiones
from roles
group by nombre
having count(*) > 1

union all

select 'mesas.numero' as prueba, numero::text as valor, count(*) as repeticiones
from mesas
group by numero
having count(*) > 1

union all

select 'mesas.codigo_qr' as prueba, codigo_qr as valor, count(*) as repeticiones
from mesas
group by codigo_qr
having count(*) > 1

union all

select
    'mesero_mesas.(id_mesero,id_mesa)' as prueba,
    (id_mesero::text || '|' || id_mesa::text) as valor,
    count(*) as repeticiones
from mesero_mesas
group by id_mesero, id_mesa
having count(*) > 1

union all

select 'pagos.id_pedido' as prueba, id_pedido::text as valor, count(*) as repeticiones
from pagos
group by id_pedido
having count(*) > 1

union all

select 'pedidos.token_seguimiento_cliente' as prueba, token_seguimiento_cliente as valor, count(*) as repeticiones
from pedidos
where token_seguimiento_cliente is not null
group by token_seguimiento_cliente
having count(*) > 1;

--------------------------------------------------
-- 5) HUERFANOS REFERENCIALES
-- Debe devolver 16 filas y TODAS con filas_huerfanas = 0
--------------------------------------------------
select 'mesero_mesas -> usuarios(id_mesero)' as prueba, count(*) as filas_huerfanas
from mesero_mesas mm
left join usuarios u on u.id = mm.id_mesero
where u.id is null

union all

select 'mesero_mesas -> mesas(id_mesa)' as prueba, count(*) as filas_huerfanas
from mesero_mesas mm
left join mesas m on m.id = mm.id_mesa
where m.id is null

union all

select 'productos -> categorias(id_categoria)' as prueba, count(*) as filas_huerfanas
from productos p
left join categorias c on c.id = p.id_categoria
where c.id is null

union all

select 'pedidos -> mesas(id_mesa)' as prueba, count(*) as filas_huerfanas
from pedidos pe
left join mesas m on m.id = pe.id_mesa
where m.id is null

union all

select 'pedidos -> estados_pedido(id_estado)' as prueba, count(*) as filas_huerfanas
from pedidos pe
left join estados_pedido ep on ep.id = pe.id_estado
where ep.id is null

union all

select 'pedidos -> usuarios(id_mesero_asignado)' as prueba, count(*) as filas_huerfanas
from pedidos pe
left join usuarios u on u.id = pe.id_mesero_asignado
where pe.id_mesero_asignado is not null
    and u.id is null

union all

select 'pedidos -> usuarios(id_usuario_aprobó)' as prueba, count(*) as filas_huerfanas
from pedidos pe
left join usuarios u on u.id = pe.id_usuario_aprobó
where pe.id_usuario_aprobó is not null
    and u.id is null

union all

select 'pedidos -> usuarios(id_usuario_cobró)' as prueba, count(*) as filas_huerfanas
from pedidos pe
left join usuarios u on u.id = pe.id_usuario_cobró
where pe.id_usuario_cobró is not null
    and u.id is null

union all

select 'detalle_pedido -> pedidos(id_pedido)' as prueba, count(*) as filas_huerfanas
from detalle_pedido dp
left join pedidos p on p.id = dp.id_pedido
where p.id is null

union all

select 'detalle_pedido -> productos(id_producto)' as prueba, count(*) as filas_huerfanas
from detalle_pedido dp
left join productos p on p.id = dp.id_producto
where p.id is null

union all

select 'pagos -> pedidos(id_pedido)' as prueba, count(*) as filas_huerfanas
from pagos pa
left join pedidos p on p.id = pa.id_pedido
where p.id is null

union all

select 'pagos -> usuarios(id_cajero)' as prueba, count(*) as filas_huerfanas
from pagos pa
left join usuarios u on u.id = pa.id_cajero
where u.id is null

union all

select 'eventos_pedido -> pedidos(id_pedido)' as prueba, count(*) as filas_huerfanas
from eventos_pedido ev
left join pedidos p on p.id = ev.id_pedido
where p.id is null

union all

select 'eventos_pedido -> usuarios(id_usuario)' as prueba, count(*) as filas_huerfanas
from eventos_pedido ev
left join usuarios u on u.id = ev.id_usuario
where ev.id_usuario is not null
    and u.id is null

union all

select 'sesiones_usuario -> usuarios(id_usuario)' as prueba, count(*) as filas_huerfanas
from sesiones_usuario su
left join usuarios u on u.id = su.id_usuario
where u.id is null

union all

select 'eventos_analitica -> usuarios(id_usuario)' as prueba, count(*) as filas_huerfanas
from eventos_analitica ea
left join usuarios u on u.id = ea.id_usuario
where ea.id_usuario is not null
    and u.id is null;

do $$
declare
        total_fallos int;
begin
        with huerfanos as (
                select count(*) as filas_huerfanas
                from mesero_mesas mm
                left join usuarios u on u.id = mm.id_mesero
                where u.id is null

                union all

                select count(*) as filas_huerfanas
                from mesero_mesas mm
                left join mesas m on m.id = mm.id_mesa
                where m.id is null

                union all

                select count(*) as filas_huerfanas
                from productos p
                left join categorias c on c.id = p.id_categoria
                where c.id is null

                union all

                select count(*) as filas_huerfanas
                from pedidos pe
                left join mesas m on m.id = pe.id_mesa
                where m.id is null

                union all

                select count(*) as filas_huerfanas
                from pedidos pe
                left join estados_pedido ep on ep.id = pe.id_estado
                where ep.id is null

                union all

                select count(*) as filas_huerfanas
                from pedidos pe
                left join usuarios u on u.id = pe.id_mesero_asignado
                where pe.id_mesero_asignado is not null
                    and u.id is null

                union all

                select count(*) as filas_huerfanas
                from pedidos pe
                left join usuarios u on u.id = pe.id_usuario_aprobó
                where pe.id_usuario_aprobó is not null
                    and u.id is null

                union all

                select count(*) as filas_huerfanas
                from pedidos pe
                left join usuarios u on u.id = pe.id_usuario_cobró
                where pe.id_usuario_cobró is not null
                    and u.id is null

                union all

                select count(*) as filas_huerfanas
                from detalle_pedido dp
                left join pedidos p on p.id = dp.id_pedido
                where p.id is null

                union all

                select count(*) as filas_huerfanas
                from detalle_pedido dp
                left join productos p on p.id = dp.id_producto
                where p.id is null

                union all

                select count(*) as filas_huerfanas
                from pagos pa
                left join pedidos p on p.id = pa.id_pedido
                where p.id is null

                union all

                select count(*) as filas_huerfanas
                from pagos pa
                left join usuarios u on u.id = pa.id_cajero
                where u.id is null

                union all

                select count(*) as filas_huerfanas
                from eventos_pedido ev
                left join pedidos p on p.id = ev.id_pedido
                where p.id is null

                union all

                select count(*) as filas_huerfanas
                from eventos_pedido ev
                left join usuarios u on u.id = ev.id_usuario
                where ev.id_usuario is not null
                    and u.id is null

                union all

                select count(*) as filas_huerfanas
                from sesiones_usuario su
                left join usuarios u on u.id = su.id_usuario
                where u.id is null

                union all

                select count(*) as filas_huerfanas
                from eventos_analitica ea
                left join usuarios u on u.id = ea.id_usuario
                where ea.id_usuario is not null
                    and u.id is null
        )
        select count(*) into total_fallos
        from huerfanos
        where filas_huerfanas > 0;

        if total_fallos > 0 then
                raise exception 'TEST FALLIDO: existen referencias huerfanas en % validaciones.', total_fallos;
        end if;

        raise notice 'TEST FK OK: no se detectaron referencias huerfanas.';
end;
$$;

--------------------------------------------------
-- 6) ASSERT BASE (falla si faltan datos minimos)
--------------------------------------------------
do $$
declare
    cantidad_roles int;
    cantidad_estados int;
    cantidad_categorias int;
begin
    select count(*) into cantidad_roles from roles;
    select count(*) into cantidad_estados from estados_pedido;
    select count(*) into cantidad_categorias from categorias;

    if cantidad_roles < 5 then
        raise exception 'TEST FALLIDO: roles < 5. Valor actual: %', cantidad_roles;
    end if;

    if cantidad_estados < 6 then
        raise exception 'TEST FALLIDO: estados_pedido < 6. Valor actual: %', cantidad_estados;
    end if;

    if cantidad_categorias < 5 then
        raise exception 'TEST FALLIDO: categorias < 5. Valor actual: %', cantidad_categorias;
    end if;

    raise notice 'TEST BASE OK: catalogos minimos cargados correctamente.';
end;
$$;

--------------------------------------------------
-- 7) ASSERT DEMO OPCIONAL
-- Si detecta usuarios demo, valida minimos demo.
--------------------------------------------------
do $$
declare
    tiene_demo boolean;
    cantidad_usuarios_demo int;
    cantidad_mesas_demo int;
begin
    select exists (
        select 1
        from usuarios
        where correo in (
            'admin@restaurante.com',
            'juan.perez@restaurante.com',
            'maria.garcia@restaurante.com'
        )
    ) into tiene_demo;

    if tiene_demo then
        select count(*) into cantidad_usuarios_demo
        from usuarios
        where correo in (
            'admin@restaurante.com',
            'juan.perez@restaurante.com',
            'maria.garcia@restaurante.com',
            'carlos@restaurante.com',
            'ana@restaurante.com',
            'pedro@restaurante.com'
        );

        select count(*) into cantidad_mesas_demo
        from mesas
        where numero between 1 and 8;

        if cantidad_usuarios_demo < 6 then
            raise exception 'TEST DEMO FALLIDO: usuarios demo < 6. Valor actual: %', cantidad_usuarios_demo;
        end if;

        if cantidad_mesas_demo < 8 then
            raise exception 'TEST DEMO FALLIDO: mesas demo < 8. Valor actual: %', cantidad_mesas_demo;
        end if;

        raise notice 'TEST DEMO OK: datos demo minimos cargados.';
    else
        raise notice 'TEST DEMO OMITIDO: no se detectaron datos demo.';
    end if;
end;
$$;

--------------------------------------------------
-- 8) CAMPOS DE CLIENTE INVITADO EN PEDIDOS
-- Debe devolver OK con 5 columnas encontradas
--------------------------------------------------
select
    case when count(*) = 5 then 'OK' else 'FALLO' end as estado,
    count(*) as columnas_encontradas
from information_schema.columns
where table_schema = 'public'
    and table_name = 'pedidos'
    and column_name in (
        'nombre_cliente_invitado',
        'telefono_cliente_invitado',
        'identificacion_cliente_invitado',
        'token_seguimiento_cliente',
        'creado_desde_qr'
    );

do $$
declare
    columnas_encontradas int;
begin
    select count(*) into columnas_encontradas
    from information_schema.columns
    where table_schema = 'public'
        and table_name = 'pedidos'
        and column_name in (
            'nombre_cliente_invitado',
            'telefono_cliente_invitado',
            'identificacion_cliente_invitado',
            'token_seguimiento_cliente',
            'creado_desde_qr'
        );

    if columnas_encontradas <> 5 then
        raise exception 'TEST FALLIDO: columnas de cliente invitado incompletas en pedidos. Encontradas: %', columnas_encontradas;
    end if;

    raise notice 'TEST CAMPOS INVITADO OK: 5 columnas encontradas en pedidos.';
end;
$$;

--------------------------------------------------
-- 9) VALIDACION DE TOKEN Y DATOS INVITADO
-- Debe devolver 0 filas
--------------------------------------------------
with pedidos_qr as (
    select
        id,
        token_seguimiento_cliente,
        nombre_cliente_invitado,
        creado_desde_qr
    from pedidos
),
tokens_duplicados as (
    select token_seguimiento_cliente
    from pedidos_qr
    where token_seguimiento_cliente is not null
    group by token_seguimiento_cliente
    having count(*) > 1
)
select
    'token_o_dato_invalido' as prueba,
    id as id_pedido,
    token_seguimiento_cliente,
    nombre_cliente_invitado
from pedidos_qr
where
    (creado_desde_qr = true and (
        token_seguimiento_cliente is null
        or length(trim(token_seguimiento_cliente)) < 12
        or token_seguimiento_cliente !~ '^[A-Za-z0-9_-]+$'
        or nombre_cliente_invitado is null
        or length(trim(nombre_cliente_invitado)) < 2
    ))
    or
    (creado_desde_qr = false and token_seguimiento_cliente is not null)

union all

select
    'token_duplicado' as prueba,
    null::uuid as id_pedido,
    d.token_seguimiento_cliente,
    null::varchar as nombre_cliente_invitado
from tokens_duplicados d;

do $$
declare
    filas_invalidas int;
begin
    with pedidos_qr as (
        select
            id,
            token_seguimiento_cliente,
            nombre_cliente_invitado,
            creado_desde_qr
        from pedidos
    ),
    tokens_duplicados as (
        select token_seguimiento_cliente
        from pedidos_qr
        where token_seguimiento_cliente is not null
        group by token_seguimiento_cliente
        having count(*) > 1
    ),
    invalidos as (
        select id
        from pedidos_qr
        where
            (creado_desde_qr = true and (
                token_seguimiento_cliente is null
                or length(trim(token_seguimiento_cliente)) < 12
                or token_seguimiento_cliente !~ '^[A-Za-z0-9_-]+$'
                or nombre_cliente_invitado is null
                or length(trim(nombre_cliente_invitado)) < 2
            ))
            or
            (creado_desde_qr = false and token_seguimiento_cliente is not null)

        union all

        select null::uuid
        from tokens_duplicados
    )
    select count(*) into filas_invalidas from invalidos;

    if filas_invalidas > 0 then
        raise exception 'TEST FALLIDO: se detectaron % pedidos con token/datos de invitado invalidos.', filas_invalidas;
    end if;

    raise notice 'TEST TOKEN INVITADO OK: tokens y datos de invitado coherentes.';
end;
$$;

--------------------------------------------------
-- 10) ESTRUCTURA DE MIGRACION QR EN PEDIDOS
-- Validacion interna via DO block (sin salida tabular intermedia).
--------------------------------------------------
do $$
declare
    cantidad_indices int;
    existe_check int;
begin
    select count(*) into cantidad_indices
    from pg_indexes
    where schemaname = 'public'
        and tablename = 'pedidos'
        and indexname in (
            'idx_pedidos_token_seguimiento_cliente',
            'idx_pedidos_creado_desde_qr'
        );

    select count(*) into existe_check
    from pg_constraint
    where conname = 'chk_pedido_qr_nombre';

    if cantidad_indices <> 2 then
        raise exception 'TEST FALLIDO: faltan indices de migracion QR en pedidos. Encontrados: %', cantidad_indices;
    end if;

    if existe_check <> 1 then
        raise exception 'TEST FALLIDO: no existe constraint chk_pedido_qr_nombre en pedidos.';
    end if;

    raise notice 'TEST ESTRUCTURA QR OK: indices y constraint de pedidos invitado presentes.';
end;
$$;

--------------------------------------------------
-- 12) MENSAJE FINAL DE EXITO
-- Si el script llega aqui sin excepciones, todas las validaciones pasaron.
--------------------------------------------------
select
    'TEST VALIDO: todas las validaciones se ejecutaron sin errores.' as resultado_final;

--------------------------------------------------
-- 11) ASSERT DEMO PEDIDOS INVITADO (opcional)
-- Si detecta tokens demo, valida minimos del seed 009.
--------------------------------------------------
do $$
declare
    tiene_demo_qr boolean;
    cantidad_pedidos_qr int;
    cantidad_detalles_qr int;
begin
    select exists (
        select 1
        from pedidos
        where token_seguimiento_cliente in (
            'QRM1-INVITADO-0001',
            'QRM4-INVITADO-0002'
        )
    ) into tiene_demo_qr;

    if tiene_demo_qr then
        select count(*) into cantidad_pedidos_qr
        from pedidos
        where token_seguimiento_cliente in (
            'QRM1-INVITADO-0001',
            'QRM4-INVITADO-0002'
        );

        select count(*) into cantidad_detalles_qr
        from detalle_pedido dp
        join pedidos p on p.id = dp.id_pedido
        where p.token_seguimiento_cliente in (
            'QRM1-INVITADO-0001',
            'QRM4-INVITADO-0002'
        );

        if cantidad_pedidos_qr < 2 then
            raise exception 'TEST DEMO QR FALLIDO: pedidos invitado demo < 2. Valor actual: %', cantidad_pedidos_qr;
        end if;

        if cantidad_detalles_qr < 5 then
            raise exception 'TEST DEMO QR FALLIDO: detalles de pedidos invitado demo < 5. Valor actual: %', cantidad_detalles_qr;
        end if;

        raise notice 'TEST DEMO QR OK: seed de pedidos invitado cargado.';
    else
        raise notice 'TEST DEMO QR OMITIDO: no se detectaron tokens demo de invitado.';
    end if;
end;
$$;
