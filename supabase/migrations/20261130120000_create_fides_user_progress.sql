-- Progresso individual de estudos e orações do Fides et Oratio.
-- O conteúdo é comum a todos; somente o progresso e os favoritos pertencem ao usuário autenticado.

BEGIN;

CREATE TABLE IF NOT EXISTS public.fides_user_progress (
  user_id uuid PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  completed_studies text[] NOT NULL DEFAULT '{}'::text[],
  completed_prayers text[] NOT NULL DEFAULT '{}'::text[],
  favorites text[] NOT NULL DEFAULT '{}'::text[],
  updated_at timestamptz NOT NULL DEFAULT now()
);

REVOKE ALL ON TABLE public.fides_user_progress FROM PUBLIC;
REVOKE ALL ON TABLE public.fides_user_progress FROM anon;
REVOKE ALL ON TABLE public.fides_user_progress FROM authenticated;
GRANT SELECT, INSERT, UPDATE ON TABLE public.fides_user_progress TO authenticated;
GRANT ALL ON TABLE public.fides_user_progress TO service_role;

ALTER TABLE public.fides_user_progress ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS fides_progress_select_own ON public.fides_user_progress;
CREATE POLICY fides_progress_select_own
  ON public.fides_user_progress
  FOR SELECT TO authenticated
  USING (user_id = (SELECT auth.uid()));

DROP POLICY IF EXISTS fides_progress_insert_own ON public.fides_user_progress;
CREATE POLICY fides_progress_insert_own
  ON public.fides_user_progress
  FOR INSERT TO authenticated
  WITH CHECK (user_id = (SELECT auth.uid()));

DROP POLICY IF EXISTS fides_progress_update_own ON public.fides_user_progress;
CREATE POLICY fides_progress_update_own
  ON public.fides_user_progress
  FOR UPDATE TO authenticated
  USING (user_id = (SELECT auth.uid()))
  WITH CHECK (user_id = (SELECT auth.uid()));

CREATE OR REPLACE FUNCTION public.fides_progress_set_updated_at()
RETURNS trigger
LANGUAGE plpgsql
SET search_path = ''
AS $$
BEGIN
  NEW.updated_at := pg_catalog.now();
  RETURN NEW;
END;
$$;

REVOKE ALL ON FUNCTION public.fides_progress_set_updated_at() FROM PUBLIC;
REVOKE ALL ON FUNCTION public.fides_progress_set_updated_at() FROM anon;
REVOKE ALL ON FUNCTION public.fides_progress_set_updated_at() FROM authenticated;
GRANT EXECUTE ON FUNCTION public.fides_progress_set_updated_at() TO authenticated;
GRANT EXECUTE ON FUNCTION public.fides_progress_set_updated_at() TO service_role;

DROP TRIGGER IF EXISTS fides_progress_set_updated_at ON public.fides_user_progress;
CREATE TRIGGER fides_progress_set_updated_at
  BEFORE UPDATE ON public.fides_user_progress
  FOR EACH ROW
  EXECUTE FUNCTION public.fides_progress_set_updated_at();

COMMENT ON TABLE public.fides_user_progress IS
  'Progresso privado por conta do Fides et Oratio; o conteúdo de formação não é armazenado aqui.';

COMMIT;
