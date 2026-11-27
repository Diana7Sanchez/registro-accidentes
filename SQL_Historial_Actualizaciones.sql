-- SQL complementario para el historial de actualizaciones del Registro Técnico de Accidentes
-- Ejecutar una sola vez en Supabase > SQL Editor.

create table if not exists public.historial_actualizaciones_accidentes (
    id uuid primary key default gen_random_uuid(),
    reporte_id uuid not null references public.reportes_accidentes(id) on delete cascade,
    folio text,
    usuario_actualiza text not null,
    fecha_actualizacion timestamptz not null default now(),
    datos_anteriores jsonb not null,
    datos_nuevos jsonb not null
);

create index if not exists idx_historial_accidentes_reporte_id
    on public.historial_actualizaciones_accidentes(reporte_id);

create index if not exists idx_historial_accidentes_folio
    on public.historial_actualizaciones_accidentes(folio);

-- La aplicación utiliza la clave pública de Supabase y no solicita inicio de sesión.
-- Esta política permite insertar el registro de auditoría desde el formulario.
-- El nombre capturado identifica al usuario de manera declarativa, no autentica su identidad.
alter table public.historial_actualizaciones_accidentes enable row level security;

drop policy if exists "Permitir insertar historial desde formulario" on public.historial_actualizaciones_accidentes;
create policy "Permitir insertar historial desde formulario"
on public.historial_actualizaciones_accidentes
for insert
to anon, authenticated
with check (
    length(trim(usuario_actualiza)) > 0
    and reporte_id is not null
);
