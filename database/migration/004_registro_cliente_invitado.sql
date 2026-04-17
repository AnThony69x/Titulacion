-- REGISTRO DE CLIENTE INVITADO (FLUJO QR)
-- Este script agrega campos en pedidos para guardar datos basicos del cliente invitado.
-- No modifica la autenticacion del personal del restaurante.

alter table if exists pedidos
    add column if not exists nombre_cliente_invitado varchar(120),
    add column if not exists telefono_cliente_invitado varchar(25),
    add column if not exists identificacion_cliente_invitado varchar(30),
    add column if not exists token_seguimiento_cliente varchar(120),
    add column if not exists creado_desde_qr boolean not null default false;

-- Evita duplicados de token cuando existe valor.
drop index if exists idx_pedidos_token_seguimiento_cliente;
create unique index idx_pedidos_token_seguimiento_cliente
    on pedidos (token_seguimiento_cliente)
    where token_seguimiento_cliente is not null;

-- Facilita filtros por pedidos creados desde QR.
drop index if exists idx_pedidos_creado_desde_qr;
create index idx_pedidos_creado_desde_qr
    on pedidos (creado_desde_qr);

-- Si el pedido es de QR, se exige nombre de cliente invitado.
do $$
begin
    if not exists (
        select 1
        from pg_constraint
        where conname = 'chk_pedido_qr_nombre'
    ) then
        alter table pedidos
        add constraint chk_pedido_qr_nombre
        check (
            creado_desde_qr = false
            or (
                nombre_cliente_invitado is not null
                and length(trim(nombre_cliente_invitado)) > 1
            )
        );
    end if;
end;
$$;
