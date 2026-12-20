-- Gym Squad access-control hardening.
-- Assumes the public.perfiles and public.asistencias tables and the fotos-gym
-- Storage bucket already exist. This file records the final database state
-- applied to the hosted Supabase project.

CREATE SCHEMA IF NOT EXISTS private;
REVOKE ALL ON SCHEMA private FROM PUBLIC, anon;
GRANT USAGE ON SCHEMA private TO authenticated;

CREATE OR REPLACE FUNCTION private.is_group_leader()
RETURNS boolean
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = ''
AS $$
    SELECT EXISTS (
        SELECT 1
        FROM public.perfiles
        WHERE id = (SELECT auth.uid())
          AND es_lider IS TRUE
          AND aprobado IS TRUE
          AND activo IS TRUE
    );
$$;

CREATE OR REPLACE FUNCTION private.is_approved_group_member()
RETURNS boolean
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = ''
AS $$
    SELECT EXISTS (
        SELECT 1
        FROM public.perfiles
        WHERE id = (SELECT auth.uid())
          AND aprobado IS TRUE
          AND activo IS TRUE
    );
$$;

REVOKE ALL ON FUNCTION private.is_group_leader() FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION private.is_approved_group_member() FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION private.is_group_leader() TO authenticated;
GRANT EXECUTE ON FUNCTION private.is_approved_group_member() TO authenticated;

-- Remove legacy helper functions from the exposed public schema.
DROP FUNCTION IF EXISTS public.is_group_leader();
DROP FUNCTION IF EXISTS public.is_approved_group_member();

DROP POLICY IF EXISTS perfiles_select_todos ON public.perfiles;
DROP POLICY IF EXISTS perfiles_select_group_members ON public.perfiles;
CREATE POLICY perfiles_select_group_members
ON public.perfiles FOR SELECT TO authenticated
USING (
    id = (SELECT auth.uid())
    OR (aprobado IS TRUE AND activo IS TRUE)
    OR (SELECT private.is_group_leader())
);

DROP POLICY IF EXISTS perfiles_insert_propio ON public.perfiles;
CREATE POLICY perfiles_insert_propio
ON public.perfiles FOR INSERT TO authenticated
WITH CHECK (
    id = (SELECT auth.uid())
    AND aprobado IS FALSE
    AND es_lider IS FALSE
    AND activo IS TRUE
);

DROP POLICY IF EXISTS lider_puede_aprobar ON public.perfiles;
CREATE POLICY lider_puede_aprobar
ON public.perfiles FOR UPDATE TO authenticated
USING ((SELECT private.is_group_leader()))
WITH CHECK (true);

DROP POLICY IF EXISTS asistencias_select_todos ON public.asistencias;
DROP POLICY IF EXISTS asistencias_select_group_members ON public.asistencias;
CREATE POLICY asistencias_select_group_members
ON public.asistencias FOR SELECT TO authenticated
USING ((SELECT private.is_approved_group_member()));

DROP POLICY IF EXISTS asistencias_insert_propio ON public.asistencias;
CREATE POLICY asistencias_insert_propio
ON public.asistencias FOR INSERT TO authenticated
WITH CHECK (
    perfil_id = (SELECT auth.uid())
    AND (SELECT private.is_approved_group_member())
);

DROP POLICY IF EXISTS lider_puede_borrar_asistencias ON public.asistencias;
CREATE POLICY lider_puede_borrar_asistencias
ON public.asistencias FOR DELETE TO authenticated
USING ((SELECT private.is_group_leader()));

REVOKE ALL PRIVILEGES ON TABLE public.perfiles, public.asistencias FROM anon, authenticated;
REVOKE INSERT (id, nombre, creado_en, aprobado, es_lider, activo),
        UPDATE (id, nombre, creado_en, aprobado, es_lider, activo)
ON TABLE public.perfiles FROM anon, authenticated;
REVOKE INSERT (id, perfil_id, foto_url, creado_en),
        UPDATE (id, perfil_id, foto_url, creado_en)
ON TABLE public.asistencias FROM anon, authenticated;

GRANT SELECT ON TABLE public.perfiles TO authenticated;
GRANT INSERT (id, nombre) ON TABLE public.perfiles TO authenticated;
GRANT UPDATE (aprobado, activo) ON TABLE public.perfiles TO authenticated;
GRANT SELECT, INSERT, DELETE ON TABLE public.asistencias TO authenticated;

UPDATE storage.buckets SET public = false WHERE id = 'fotos-gym';

DROP POLICY IF EXISTS fotos_gym_insert_logueados ON storage.objects;
DROP POLICY IF EXISTS fotos_gym_insert_propias ON storage.objects;
CREATE POLICY fotos_gym_insert_propias
ON storage.objects FOR INSERT TO authenticated
WITH CHECK (
    bucket_id = 'fotos-gym'
    AND name LIKE (SELECT auth.uid()::text) || '-%'
    AND (SELECT private.is_approved_group_member())
);

DROP POLICY IF EXISTS fotos_gym_select_autenticados ON storage.objects;
CREATE POLICY fotos_gym_select_autenticados
ON storage.objects FOR SELECT TO authenticated
USING (
    bucket_id = 'fotos-gym'
    AND (SELECT private.is_approved_group_member())
);

DROP POLICY IF EXISTS lider_puede_borrar_fotos ON storage.objects;
CREATE POLICY lider_puede_borrar_fotos
ON storage.objects FOR DELETE TO authenticated
USING (
    bucket_id = 'fotos-gym'
    AND (SELECT private.is_group_leader())
);

CREATE UNIQUE INDEX IF NOT EXISTS asistencias_un_fichaje_por_dia_idx
ON public.asistencias (
    perfil_id,
    ((creado_en AT TIME ZONE 'Europe/Madrid')::date)
);
