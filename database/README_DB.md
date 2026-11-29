# 🗄️ Arquitectura de Datos — KIPU Labs (Supabase / PostgreSQL)

## Principios de Diseño (ADN Manantial)
1. **Data Management & Cero Alucinaciones:** El catálogo maestro (`carreras`) contiene las 40 opciones oficiales del CSV de Manantial (`C01`–`C40`) más 3 carreras de humanidades (`C41`–`C43`) con trazabilidad explícita de fuentes (`SUNEDU / Minedu`).
2. **Privacidad por Diseño (Zero-PII):** No almacenamos nombres reales, correos, colegios ni DNI de menores de edad. Cada sesión opera mediante un `codigo_retorno` anónimo (`KIPU-XXXX`) protegido por Row Level Security (RLS) y funciones `SECURITY DEFINER`.
3. **FinOps & Optimización:** Índices GIN sobre arreglos (`intereses_afines`, `cursos_relacionados`) y pre-filtrado determinístico en SQL (`buscar_carreras_candidatas`) para enviar solo el Top 10 al agente LLM, reduciendo consumo de tokens y latencia.

## Resumen de Tablas (`schema: public`)
| Tabla | Registros | Función |
| :--- | :---: | :--- |
| `carreras` | 43 | Catálogo oficial + expansiones trazables con escala de exigencia (0–20) y rangos de costo. |
| `perfiles_ficticios` | 10 | Casos de prueba oficiales (`P01`–`P10`) para autocompletado interactivo en evaluación. |
| `items_interactivos` | 30 | Estímulos dinámicos en 2 oleadas (10 Reels Nivel 1 + 17 Reels Nivel 2 adaptativos, 4 Micro-retos y 3 Trueques). |
| `sesiones_orientacion` | Dinámico | Memoria conductual anónima en JSONB (`senales_reel`, `senales_retos`, `tarjeta_realidad`, `caminos_recomendados`). |
