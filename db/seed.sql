-- Datos de ejemplo para demo (P2)
-- Tipos en courses.description:
-- TYPE:CORE;  TYPE:ELECTIVE;  TYPE:EMPHASIS; TRACK:<X>;

-- Si vuelves a correr el seed, limpia datos primero (mantiene el schema)
TRUNCATE TABLE schedule_results RESTART IDENTITY CASCADE;
TRUNCATE TABLE student_inputs RESTART IDENTITY CASCADE;
TRUNCATE TABLE course_sections RESTART IDENTITY CASCADE;
TRUNCATE TABLE course_prerequisites RESTART IDENTITY CASCADE;
TRUNCATE TABLE courses RESTART IDENTITY CASCADE;
TRUNCATE TABLE semesters RESTART IDENTITY CASCADE;
TRUNCATE TABLE careers RESTART IDENTITY CASCADE;

-- 1) Carreras
INSERT INTO careers (career_name, total_credits, active)
VALUES
    ('Software Engineering', 160, TRUE),
    ('Business Administration', 150, TRUE);

-- 2) Semestres (8 por carrera)
INSERT INTO semesters (career_id, semester_number)
SELECT c.career_id, s.sem
FROM careers c
         CROSS JOIN (SELECT generate_series(1,8) AS sem) s;

-- 3) Cursos (por carrera)
-- Career 1: Software Engineering
INSERT INTO courses (course_code, course_name, credits, career_id, recommended_semester, description)
VALUES
    ('SE101', 'Programming Fundamentals', 3, (SELECT career_id FROM careers WHERE career_name='Software Engineering'), 1, 'TYPE:CORE;'),
    ('SE102', 'Discrete Mathematics', 3, (SELECT career_id FROM careers WHERE career_name='Software Engineering'), 1, 'TYPE:CORE;'),
    ('SE201', 'Data Structures', 3, (SELECT career_id FROM careers WHERE career_name='Software Engineering'), 2, 'TYPE:CORE;'),
    ('SE202', 'Object-Oriented Programming', 3, (SELECT career_id FROM careers WHERE career_name='Software Engineering'), 2, 'TYPE:CORE;'),
    ('SE301', 'Databases', 3, (SELECT career_id FROM careers WHERE career_name='Software Engineering'), 3, 'TYPE:CORE;'),
    ('SE302', 'Software Engineering Methods', 3, (SELECT career_id FROM careers WHERE career_name='Software Engineering'), 3, 'TYPE:CORE;'),

    ('SE-E01', 'Intro to Cloud', 2, (SELECT career_id FROM careers WHERE career_name='Software Engineering'), 3, 'TYPE:ELECTIVE;'),
    ('SE-E02', 'Mobile Development Basics', 2, (SELECT career_id FROM careers WHERE career_name='Software Engineering'), 4, 'TYPE:ELECTIVE;'),
    ('SE-E03', 'UI/UX Foundations', 2, (SELECT career_id FROM careers WHERE career_name='Software Engineering'), 4, 'TYPE:ELECTIVE;'),
    ('SE-E04', 'DevOps Fundamentals', 2, (SELECT career_id FROM careers WHERE career_name='Software Engineering'), 5, 'TYPE:ELECTIVE;'),

    -- Énfasis (4 materias, 2-3 créditos)
    ('SE-EM01', 'Data Analytics I', 2, (SELECT career_id FROM careers WHERE career_name='Software Engineering'), 5, 'TYPE:EMPHASIS; TRACK:DATA;'),
    ('SE-EM02', 'Data Analytics II', 2, (SELECT career_id FROM careers WHERE career_name='Software Engineering'), 6, 'TYPE:EMPHASIS; TRACK:DATA;'),
    ('SE-EM03', 'Machine Learning Basics', 3, (SELECT career_id FROM careers WHERE career_name='Software Engineering'), 6, 'TYPE:EMPHASIS; TRACK:DATA;'),
    ('SE-EM04', 'Applied AI Project', 3, (SELECT career_id FROM careers WHERE career_name='Software Engineering'), 7, 'TYPE:EMPHASIS; TRACK:DATA;');

-- Career 2: Business Administration
INSERT INTO courses (course_code, course_name, credits, career_id, recommended_semester, description)
VALUES
    ('BA101', 'Principles of Management', 3, (SELECT career_id FROM careers WHERE career_name='Business Administration'), 1, 'TYPE:CORE;'),
    ('BA102', 'Microeconomics', 3, (SELECT career_id FROM careers WHERE career_name='Business Administration'), 1, 'TYPE:CORE;'),
    ('BA201', 'Accounting I', 3, (SELECT career_id FROM careers WHERE career_name='Business Administration'), 2, 'TYPE:CORE;'),
    ('BA202', 'Statistics for Business', 3, (SELECT career_id FROM careers WHERE career_name='Business Administration'), 2, 'TYPE:CORE;'),
    ('BA301', 'Operations Management', 3, (SELECT career_id FROM careers WHERE career_name='Business Administration'), 3, 'TYPE:CORE;'),
    ('BA302', 'Marketing Fundamentals', 3, (SELECT career_id FROM careers WHERE career_name='Business Administration'), 3, 'TYPE:CORE;'),

    ('BA-E01', 'Negotiation Skills', 2, (SELECT career_id FROM careers WHERE career_name='Business Administration'), 4, 'TYPE:ELECTIVE;'),
    ('BA-E02', 'Business Law Basics', 2, (SELECT career_id FROM careers WHERE career_name='Business Administration'), 4, 'TYPE:ELECTIVE;'),
    ('BA-E03', 'Digital Marketing', 2, (SELECT career_id FROM careers WHERE career_name='Business Administration'), 5, 'TYPE:ELECTIVE;'),
    ('BA-E04', 'Project Management Intro', 2, (SELECT career_id FROM careers WHERE career_name='Business Administration'), 5, 'TYPE:ELECTIVE;'),

    -- Énfasis (4 materias, 2-3 créditos)
    ('BA-EM01', 'Corporate Finance I', 3, (SELECT career_id FROM careers WHERE career_name='Business Administration'), 5, 'TYPE:EMPHASIS; TRACK:FIN;'),
    ('BA-EM02', 'Corporate Finance II', 3, (SELECT career_id FROM careers WHERE career_name='Business Administration'), 6, 'TYPE:EMPHASIS; TRACK:FIN;'),
    ('BA-EM03', 'Investment Analysis', 2, (SELECT career_id FROM careers WHERE career_name='Business Administration'), 6, 'TYPE:EMPHASIS; TRACK:FIN;'),
    ('BA-EM04', 'Financial Modeling Workshop', 2, (SELECT career_id FROM careers WHERE career_name='Business Administration'), 7, 'TYPE:EMPHASIS; TRACK:FIN;');

-- 4) Prerrequisitos (pocos pero útiles para demo)
INSERT INTO course_prerequisites(course_id, prerequisite_course_id)
VALUES
    ((SELECT course_id FROM courses WHERE course_code='SE201'), (SELECT course_id FROM courses WHERE course_code='SE101')),
    ((SELECT course_id FROM courses WHERE course_code='SE202'), (SELECT course_id FROM courses WHERE course_code='SE101')),
    ((SELECT course_id FROM courses WHERE course_code='SE301'), (SELECT course_id FROM courses WHERE course_code='SE201')),
    ((SELECT course_id FROM courses WHERE course_code='SE302'), (SELECT course_id FROM courses WHERE course_code='SE202')),
    ((SELECT course_id FROM courses WHERE course_code='SE-EM02'), (SELECT course_id FROM courses WHERE course_code='SE-EM01')),
    ((SELECT course_id FROM courses WHERE course_code='SE-EM04'), (SELECT course_id FROM courses WHERE course_code='SE-EM03')),

    ((SELECT course_id FROM courses WHERE course_code='BA201'), (SELECT course_id FROM courses WHERE course_code='BA101')),
    ((SELECT course_id FROM courses WHERE course_code='BA202'), (SELECT course_id FROM courses WHERE course_code='BA102')),
    ((SELECT course_id FROM courses WHERE course_code='BA301'), (SELECT course_id FROM courses WHERE course_code='BA202')),
    ((SELECT course_id FROM courses WHERE course_code='BA-EM02'), (SELECT course_id FROM courses WHERE course_code='BA-EM01'));

-- 5) Secciones (2 por curso)
-- A: Lunes 08-10 (muchos ahí para que existan conflictos)
INSERT INTO course_sections (course_id, section_code, day_of_week, start_time, end_time, mode, professor, room)
SELECT
    c.course_id,
    'A',
    'Monday',
    '08:00'::time,
    '10:00'::time,
    'on-site',
    'Staff',
    'Room 101'
FROM courses c;

-- B: Miércoles 14-16
INSERT INTO course_sections (course_id, section_code, day_of_week, start_time, end_time, mode, professor, room)
SELECT
    c.course_id,
    'B',
    'Wednesday',
    '14:00'::time,
    '16:00'::time,
    'hybrid',
    'Staff',
    'Room 202'
FROM courses c;