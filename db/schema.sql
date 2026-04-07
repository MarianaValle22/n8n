-- Esquema base para el generador de horarios (PostgreSQL)
-- carreras, cursos, prerequisitos y secciones.

DROP TABLE IF EXISTS schedule_results CASCADE;
DROP TABLE IF EXISTS student_inputs CASCADE;
DROP TABLE IF EXISTS course_sections CASCADE;
DROP TABLE IF EXISTS course_prerequisites CASCADE;
DROP TABLE IF EXISTS courses CASCADE;
DROP TABLE IF EXISTS semesters CASCADE;
DROP TABLE IF EXISTS careers CASCADE;

-- Carreras / programas académicos
CREATE TABLE careers (
                         career_id SERIAL PRIMARY KEY,
                         career_name VARCHAR(100) NOT NULL,
                         total_credits INT NOT NULL,
                         active BOOLEAN DEFAULT TRUE
);

-- Semestres sugeridos por carrera (estructura recomendada)
CREATE TABLE semesters (
                           semester_id SERIAL PRIMARY KEY,
                           career_id INT REFERENCES careers(career_id),
                           semester_number INT NOT NULL
);

-- Catálogo de cursos
CREATE TABLE courses (
                         course_id SERIAL PRIMARY KEY,
                         course_code VARCHAR(20) UNIQUE NOT NULL,
                         course_name VARCHAR(150) NOT NULL,
                         credits INT NOT NULL,
                         career_id INT REFERENCES careers(career_id),
                         recommended_semester INT,
                         description TEXT
);

-- Relación de prerequisitos (muchos a muchos)
CREATE TABLE course_prerequisites (
                                      id SERIAL PRIMARY KEY,
                                      course_id INT REFERENCES courses(course_id),
                                      prerequisite_course_id INT REFERENCES courses(course_id)
);

-- Grupos/secciones disponibles para cada curso (horarios)
CREATE TABLE course_sections (
                                 section_id SERIAL PRIMARY KEY,
                                 course_id INT REFERENCES courses(course_id),
                                 section_code VARCHAR(20),
                                 day_of_week VARCHAR(10),
                                 start_time TIME,
                                 end_time TIME,
                                 mode VARCHAR(20),  -- on-site, hybrid, online
                                 professor VARCHAR(100),
                                 room VARCHAR(50)
);

-- Historial_1: guarda lo que el estudiante pidió (por sesión) para trazabilidad
CREATE TABLE student_inputs (
                                input_id SERIAL PRIMARY KEY,
                                session_id VARCHAR(100),
                                semester_number INT,
                                target_credits INT,
                                preferred_days JSONB,
                                avoid_days JSONB,
                                max_gaps INT,
                                start_time_window TIME,
                                end_time_window TIME,
                                raw_input TEXT,
                                created_at TIMESTAMP DEFAULT NOW()
);

-- Historial_2: guardar resultados generados (por sesión) para historial / demo
CREATE TABLE schedule_results (
                                  result_id SERIAL PRIMARY KEY,
                                  session_id VARCHAR(100),
                                  selected_courses JSONB,
                                  score NUMERIC,
                                  created_at TIMESTAMP DEFAULT NOW()
);

-- Índices básicos para consultas típicas
CREATE INDEX idx_courses_career_id ON courses(career_id);
CREATE INDEX idx_course_sections_course_id ON course_sections(course_id);
CREATE INDEX idx_course_prereq_course_id ON course_prerequisites(course_id);
CREATE INDEX idx_course_prereq_prereq_id ON course_prerequisites(prerequisite_course_id);
CREATE INDEX idx_student_inputs_session_id ON student_inputs(session_id);
CREATE INDEX idx_schedule_results_session_id ON schedule_results(session_id);