-- ============================================================================
-- ESQUEMA OFICIAL DE BASE DE DATOS - KIPU LABS (HACK[CIS] UNI 2026 - MANANTIAL)
-- Motor: PostgreSQL 15+ (Supabase)
-- ============================================================================

-- 1. TABLA DE CARRERAS (Catálogo oficial C01-C40 + Expansiones trazables C41+)
CREATE TABLE IF NOT EXISTS carreras (
    id VARCHAR(10) PRIMARY KEY,
    nombre TEXT NOT NULL,
    tipo TEXT NOT NULL,
    area TEXT NOT NULL,
    duracion_anios INT NOT NULL,
    pension_mensual_min_soles_ref INT NOT NULL,
    pension_mensual_max_soles_ref INT NOT NULL,
    etiqueta_costo TEXT NOT NULL,
    indice_exigencia_0_20 NUMERIC(4,1) NOT NULL,
    requisitos TEXT NOT NULL,
    cursos_relacionados TEXT[] NOT NULL,
    intereses_afines TEXT[] NOT NULL,
    salidas_laborales TEXT[] NOT NULL,
    es_oficial_csv BOOLEAN DEFAULT true,
    fuente_datos TEXT DEFAULT 'CSV Oficial Manantial (HACK[CIS] 2026)',
    costo_es_referencial BOOLEAN DEFAULT false,
    CONSTRAINT chk_pension_valida CHECK (pension_mensual_max_soles_ref >= pension_mensual_min_soles_ref AND pension_mensual_min_soles_ref >= 0),
    CONSTRAINT chk_exigencia_rango CHECK (indice_exigencia_0_20 >= 0 AND indice_exigencia_0_20 <= 20),
    CONSTRAINT chk_fuente_no_vacia CHECK (LENGTH(TRIM(fuente_datos)) > 5)
);

CREATE INDEX IF NOT EXISTS idx_carreras_intereses ON carreras USING GIN (intereses_afines);
CREATE INDEX IF NOT EXISTS idx_carreras_cursos ON carreras USING GIN (cursos_relacionados);

-- 2. BANCO DE PRUEBAS OFICIAL (10 Perfiles Ficticios Manantial: P01 - P10)
CREATE TABLE IF NOT EXISTS perfiles_ficticios (
    id VARCHAR(10) PRIMARY KEY,
    edad INT NOT NULL,
    grado TEXT NOT NULL,
    ciudad TEXT NOT NULL,
    intereses TEXT[] NOT NULL,
    fortalezas TEXT[] NOT NULL,
    nota_matematica VARCHAR(5),
    nota_comunicacion VARCHAR(5),
    nota_ciencia_tecnologia VARCHAR(5),
    nota_ciencias_sociales VARCHAR(5),
    nota_ingles VARCHAR(5),
    nota_arte_cultura VARCHAR(5),
    nota_educacion_trabajo VARCHAR(5),
    presupuesto_mensual_soles INT NOT NULL,
    rango_presupuesto TEXT NOT NULL,
    preferencia TEXT NOT NULL,
    preocupacion TEXT NOT NULL
);

-- 3. CATÁLOGO DINÁMICO DE ESTÍMULOS (Reels 2 Oleadas, Micro-retos y Trueques)
CREATE TABLE IF NOT EXISTS items_interactivos (
    id VARCHAR(15) PRIMARY KEY,
    modulo TEXT NOT NULL,
    nivel_profundidad INT DEFAULT 1,
    area_objetivo TEXT DEFAULT 'General',
    titulo TEXT NOT NULL,
    descripcion TEXT NOT NULL,
    tags_csv TEXT[] NOT NULL,
    metadata JSONB DEFAULT '{}'::jsonb
);

-- 4. SESIONES ANÓNIMAS (Privacidad por Diseño - Zero PII)
CREATE TABLE IF NOT EXISTS sesiones_orientacion (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    codigo_retorno VARCHAR(15) UNIQUE NOT NULL,
    alias_explorador TEXT DEFAULT 'Explorador',
    perfil_demo_id VARCHAR(10) REFERENCES perfiles_ficticios(id) NULL,
    xp_acumulado INT DEFAULT 0,
    nivel INT DEFAULT 1,
    chat_nexi JSONB DEFAULT '[]'::jsonb,
    filtro_suave JSONB DEFAULT '{}'::jsonb,
    senales_reel JSONB DEFAULT '[]'::jsonb,
    senales_retos JSONB DEFAULT '{}'::jsonb,
    senales_valores JSONB DEFAULT '[]'::jsonb,
    foda_personal JSONB DEFAULT '{}'::jsonb,
    tarjeta_realidad JSONB DEFAULT '{}'::jsonb,
    caminos_recomendados JSONB DEFAULT '[]'::jsonb,
    historial_reruteo JSONB DEFAULT '[]'::jsonb,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- ============================================================================
-- SEGURIDAD (ROW LEVEL SECURITY & FUNCIONES RPC)
-- ============================================================================
ALTER TABLE carreras ENABLE ROW LEVEL SECURITY;
ALTER TABLE perfiles_ficticios ENABLE ROW LEVEL SECURITY;
ALTER TABLE items_interactivos ENABLE ROW LEVEL SECURITY;
ALTER TABLE sesiones_orientacion ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Publico_carreras" ON carreras FOR SELECT USING (true);
CREATE POLICY "Permitir_insertar_carreras" ON carreras FOR INSERT WITH CHECK (true);
CREATE POLICY "Permitir_editar_carreras" ON carreras FOR UPDATE USING (true) WITH CHECK (true);
CREATE POLICY "Publico_perfiles" ON perfiles_ficticios FOR SELECT USING (true);
CREATE POLICY "Publico_items" ON items_interactivos FOR SELECT USING (true);

CREATE OR REPLACE FUNCTION proteger_carreras_oficiales()
RETURNS TRIGGER AS $$
BEGIN
  IF OLD.es_oficial_csv = true THEN
    RAISE EXCEPTION 'No se puede eliminar una carrera oficial del CSV de Manantial.';
  END IF;
  RETURN OLD;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_proteger_carreras
BEFORE DELETE ON carreras
FOR EACH ROW EXECUTE FUNCTION proteger_carreras_oficiales();

CREATE OR REPLACE FUNCTION crear_sesion_segura(p_alias TEXT DEFAULT 'Explorador', p_perfil_demo_id VARCHAR DEFAULT NULL)
RETURNS VARCHAR LANGUAGE plpgsql SECURITY DEFINER AS $$
DECLARE v_codigo VARCHAR(15);
BEGIN
  v_codigo := 'KIPU-' || LPAD(FLOOR(RANDOM() * 10000)::TEXT, 4, '0');
  INSERT INTO sesiones_orientacion (codigo_retorno, alias_explorador, perfil_demo_id)
  VALUES (v_codigo, COALESCE(NULLIF(TRIM(p_alias), ''), 'Explorador'), p_perfil_demo_id);
  RETURN v_codigo;
END;
$$;

CREATE OR REPLACE FUNCTION obtener_sesion_segura(p_codigo VARCHAR)
RETURNS SETOF sesiones_orientacion LANGUAGE sql SECURITY DEFINER AS $$
  SELECT * FROM sesiones_orientacion WHERE codigo_retorno = p_codigo LIMIT 1;
$$;

CREATE OR REPLACE FUNCTION actualizar_sesion_segura(p_codigo VARCHAR, p_datos JSONB)
RETURNS void LANGUAGE plpgsql SECURITY DEFINER AS $$
BEGIN
  UPDATE sesiones_orientacion
  SET
    chat_nexi = COALESCE(p_datos->'chat_nexi', chat_nexi),
    filtro_suave = COALESCE(p_datos->'filtro_suave', filtro_suave),
    senales_reel = COALESCE(p_datos->'senales_reel', senales_reel),
    senales_retos = COALESCE(p_datos->'senales_retos', senales_retos),
    senales_valores = COALESCE(p_datos->'senales_valores', senales_valores),
    foda_personal = COALESCE(p_datos->'foda_personal', foda_personal),
    tarjeta_realidad = COALESCE(p_datos->'tarjeta_realidad', tarjeta_realidad),
    caminos_recomendados = COALESCE(p_datos->'caminos_recomendados', caminos_recomendados),
    historial_reruteo = COALESCE(p_datos->'historial_reruteo', historial_reruteo),
    xp_acumulado = COALESCE((p_datos->>'xp_acumulado')::INT, xp_acumulado),
    nivel = COALESCE((p_datos->>'nivel')::INT, nivel),
    updated_at = NOW()
  WHERE codigo_retorno = p_codigo;
END;
$$;

CREATE OR REPLACE FUNCTION buscar_carreras_candidatas(p_tags TEXT[], p_presupuesto_max INT DEFAULT 5000)
RETURNS TABLE (
  id VARCHAR, nombre TEXT, tipo TEXT, area TEXT, duracion_anios INT,
  etiqueta_costo TEXT, indice_exigencia_0_20 NUMERIC, requisitos TEXT,
  salidas_laborales TEXT[], fuente_datos TEXT, es_oficial_csv BOOLEAN, coincidencias INT
) LANGUAGE sql SECURITY DEFINER AS $$
  SELECT c.id, c.nombre, c.tipo, c.area, c.duracion_anios, c.etiqueta_costo,
         c.indice_exigencia_0_20, c.requisitos, c.salidas_laborales, c.fuente_datos, c.es_oficial_csv,
         COALESCE(CARDINALITY(ARRAY(SELECT UNNEST(c.intereses_afines) INTERSECT SELECT UNNEST(p_tags))), 0) AS coincidencias
  FROM carreras c
  WHERE c.pension_mensual_min_soles_ref <= p_presupuesto_max
  ORDER BY coincidencias DESC, c.pension_mensual_min_soles_ref ASC
  LIMIT 10;
$$;

CREATE OR REPLACE FUNCTION obtener_items_adaptativos(p_areas_ganadoras TEXT[], p_limite INT DEFAULT 5)
RETURNS SETOF items_interactivos LANGUAGE sql SECURITY DEFINER AS $$
  SELECT * FROM items_interactivos
  WHERE modulo = 'reel_intereses' AND nivel_profundidad = 2 AND area_objetivo = ANY(p_areas_ganadoras)
  LIMIT p_limite;
$$;
