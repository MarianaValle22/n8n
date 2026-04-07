-- Consultas para probar la BD y para que n8n/Python recuperen la información

-- 0) Validación rápida de la carga del seed
SELECT COUNT(*) AS careers FROM careers;
SELECT COUNT(*) AS courses FROM courses;
SELECT COUNT(*) AS prereqs FROM course_prerequisites;
SELECT COUNT(*) AS sections FROM course_sections;

-- 1) Ver carreras activas
SELECT career_id, career_name, total_credits, active
FROM careers
WHERE active = TRUE
ORDER BY career_name;

-- 2) Traer el catálogo completo de cursos de una carrera (Para que el LLM vea qué existe)
SELECT
    c.course_code,
    c.course_name,
    c.credits,
    c.recommended_semester,
    c.description
FROM courses c
         JOIN careers ca ON ca.career_id = c.career_id
WHERE ca.career_name = 'Software Engineering'
ORDER BY c.recommended_semester NULLS LAST, c.course_code;

-- 3) Cursos por tipo (obligatoria / electiva / énfasis)
-- El tipo se identifica por la description (TYPE:CORE / TYPE:ELECTIVE / TYPE:EMPHASIS)
SELECT
    c.course_code,
    c.course_name,
    c.credits,
    c.recommended_semester,
    c.description
FROM courses c
         JOIN careers ca ON ca.career_id = c.career_id
WHERE ca.career_name = 'Software Engineering'
  AND c.description ILIKE '%TYPE:CORE%'
ORDER BY c.recommended_semester NULLS LAST, c.course_code;

-- 4) Cursos de énfasis filtrando por TRACK (ej: DATA / FIN)
SELECT
    c.course_code,
    c.course_name,
    c.credits,
    c.recommended_semester,
    c.description
FROM courses c
         JOIN careers ca ON ca.career_id = c.career_id
WHERE ca.career_name = 'Software Engineering'
  AND c.description ILIKE '%TYPE:EMPHASIS%'
  AND c.description ILIKE '%TRACK:DATA%'
ORDER BY c.recommended_semester NULLS LAST, c.course_code;

-- 5) Ver prerequisitos de un curso (por code)
-- El 'SE301' es el curso a revisar
SELECT
    c.course_code AS course,
    c.course_name AS course_name,
    p.course_code AS prereq_code,
    p.course_name AS prereq_name
FROM course_prerequisites cp
         JOIN courses c ON cp.course_id = c.course_id
         JOIN courses p ON cp.prerequisite_course_id = p.course_id
WHERE c.course_code = 'SE301'
ORDER BY p.course_code;

-- 6) Ver horarios (secciones) de un curso
SELECT
    c.course_code,
    c.course_name,
    cs.section_code,
    cs.day_of_week,
    cs.start_time,
    cs.end_time,
    cs.mode,
    cs.professor,
    cs.room
FROM course_sections cs
         JOIN courses c ON c.course_id = cs.course_id
WHERE c.course_code = 'SE301'
ORDER BY cs.day_of_week, cs.start_time, cs.section_code;

-- 7) Traer horarios para una lista de cursos (para que el motor combine opciones)
SELECT
    c.course_code,
    c.course_name,
    c.credits,
    cs.section_code,
    cs.day_of_week,
    cs.start_time,
    cs.end_time,
    cs.mode
FROM course_sections cs
         JOIN courses c ON c.course_id = cs.course_id
WHERE c.course_code = ANY(ARRAY['SE201','SE202','SE301','BA301'])
ORDER BY c.course_code, cs.day_of_week, cs.start_time;

-- 8) Cursos que el estudiante ya puede ver/tomar (Si no le faltan prerequisitos)
WITH completed AS (
    SELECT unnest(ARRAY['SE101','SE201'])::varchar AS course_code
),
     target_career AS (
         SELECT career_id FROM careers WHERE career_name = 'Software Engineering'
     ),
     prereq_map AS (
         SELECT
             c.course_id,
             c.course_code,
             p.course_code AS prereq_code
         FROM course_prerequisites cp
                  JOIN courses c ON cp.course_id = c.course_id
                  JOIN courses p ON cp.prerequisite_course_id = p.course_id
     ),
     missing_prereqs AS (
         SELECT
             pm.course_code,
             COUNT(*) AS missing_count
         FROM prereq_map pm
                  LEFT JOIN completed cc ON cc.course_code = pm.prereq_code
         WHERE cc.course_code IS NULL
         GROUP BY pm.course_code
     )
SELECT
    c.course_code,
    c.course_name,
    c.credits,
    c.recommended_semester,
    COALESCE(mp.missing_count, 0) AS missing_prereqs
FROM courses c
         JOIN target_career tc ON tc.career_id = c.career_id
         LEFT JOIN missing_prereqs mp ON mp.course_code = c.course_code
WHERE COALESCE(mp.missing_count, 0) = 0
ORDER BY c.recommended_semester NULLS LAST, c.course_code;

-- 9) Vista para “resumen” por curso (útil para RAG)
-- Para dejar en una sola fila: info del curso + prereqs + resumen de secciones
CREATE OR REPLACE VIEW course_rag_view AS
SELECT
    c.course_code,
    c.course_name,
    c.credits,
    ca.career_name,
    c.recommended_semester,
    c.description,
    COALESCE(STRING_AGG(DISTINCT p.course_code, ', '), '') AS prerequisites,
    COALESCE(
            STRING_AGG(
                DISTINCT (cs.section_code || ' ' || cs.day_of_week || ' ' ||
               to_char(cs.start_time, 'HH24:MI') || '-' || to_char(cs.end_time, 'HH24:MI') ||
               ' (' || cs.mode || ')'),
                    ' | '
            ),
            ''
    ) AS sections_summary
FROM courses c
         JOIN careers ca ON ca.career_id = c.career_id
         LEFT JOIN course_prerequisites cp ON cp.course_id = c.course_id
         LEFT JOIN courses p ON p.course_id = cp.prerequisite_course_id
         LEFT JOIN course_sections cs ON cs.course_id = c.course_id
GROUP BY
    c.course_code, c.course_name, c.credits, ca.career_name, c.recommended_semester, c.description;

-- Probar la vista ('Software Engineering' es la carrera a revisar)
SELECT *
FROM course_rag_view
WHERE career_name = 'Software Engineering'
ORDER BY recommended_semester NULLS LAST, course_code;