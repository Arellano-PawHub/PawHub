-- ============================================
-- CONFIGURACIÓN DE SUPABASE PARA PAWHUB
-- ============================================
-- Ejecuta este SQL en el SQL Editor de Supabase:
-- https://supabase.com/dashboard/project/ggvkuccszqxtjjmfdqlv/sql/new

-- 1. Crear tabla waitlist (si no existe)
CREATE TABLE IF NOT EXISTS waitlist (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  email TEXT NOT NULL UNIQUE,
  pet_name TEXT NOT NULL,
  pet_type TEXT NOT NULL,
  locale TEXT DEFAULT 'es',
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 2. Habilitar Row Level Security
ALTER TABLE waitlist ENABLE ROW LEVEL SECURITY;

-- 3. Eliminar políticas existentes (para evitar conflictos)
DROP POLICY IF EXISTS "Allow anonymous inserts" ON waitlist;
DROP POLICY IF EXISTS "Allow public inserts" ON waitlist;
DROP POLICY IF EXISTS "Enable insert for anon" ON waitlist;
DROP POLICY IF EXISTS "Enable insert for all" ON waitlist;

-- 4. Crear política para permitir inserciones anónimas (DESDE EL NAVEGADOR)
CREATE POLICY "Allow anonymous inserts" ON waitlist
  FOR INSERT
  TO anon
  WITH CHECK (true);

-- 5. Crear política para permitir inserciones desde usuarios autenticados
CREATE POLICY "Allow authenticated inserts" ON waitlist
  FOR INSERT
  TO authenticated
  WITH CHECK (true);

-- 6. Crear índices para mejorar rendimiento
CREATE INDEX IF NOT EXISTS idx_waitlist_email ON waitlist(email);
CREATE INDEX IF NOT EXISTS idx_waitlist_created_at ON waitlist(created_at DESC);

-- 7. Verificar configuración
SELECT 
  tablename,
  relrowsecurity as rls_enabled,
  relforcerowsecurity as rls_forced
FROM pg_tables 
JOIN pg_class ON pg_tables.tablename = pg_class.relname
WHERE tablename = 'waitlist';
