INSERT INTO users (email, password_hash, role) VALUES 
('client@mail.ru', 'hash_client', 'client'),
('trainer@mail.ru', 'hash_trainer', 'trainer'),
('admin@mail.ru', 'hash_admin', 'admin');

INSERT INTO client_profiles (user_id, first_name, last_name, height, weight, birth_date, target_calories) VALUES 
(1, 'Иван', 'Иванов', 180.5, 75.0, '1995-05-15', 2200);

INSERT INTO trainer_client_links (trainer_id, client_id) VALUES 
(2, 1);

INSERT INTO exercises (title, description, video_url, target_muscle_group, ai_model_tag) VALUES 
('Приседания', 'Классические приседания с собственным весом', 'https://youtube.com/squat', 'Ноги', 'squat'),
('Отжимания', 'Отжимания от пола', 'https://youtube.com/pushup', 'Грудь', 'push_up');

INSERT INTO workout_plans (client_id, trainer_id, title) VALUES 
(1, 2, 'Программа для новичка (3 раза в неделю)');

INSERT INTO workout_plan_items (plan_id, exercise_id, sets, reps, target_weight) VALUES 
(1, 1, 3, 15, 0),
(1, 2, 3, 10, 0);

INSERT INTO workout_sessions (client_id, plan_id, started_at, finished_at, total_calories_burned) VALUES 
(1, 1, '2026-11-13 18:00:00', '2026-11-13 18:45:00', 350.5);

INSERT INTO ai_analysis_results (session_id, exercise_id, reps_counted, form_score, errors_json) VALUES 
(1, 1, 15, 0.85, '{"knee_over_toe": 2, "back_straight": "ok", "depth": "good"}'),
(1, 2, 9, 0.90, '{"elbow_flare": 1, "core": "ok"}');

INSERT INTO food_products (name, calories_per_100g, protein, fat, carbs) VALUES 
('Куриная грудка отварная', 165.0, 31.0, 3.6, 0.0),
('Гречка отварная', 110.0, 4.0, 1.0, 20.0),
('Яблоко', 52.0, 0.3, 0.2, 14.0);

INSERT INTO nutrition_plans (client_id, trainer_id, daily_calorie_target, protein_target, fat_target, carbs_target) VALUES 
(1, 2, 2200, 150.0, 70.0, 250.0);

INSERT INTO food_diaries (client_id, product_id, meal_type, weight_grams, consumed_at, calculated_calories) VALUES 
(1, 1, 'lunch', 200.0, '2026-11-13 13:00:00', 330.0),
(1, 2, 'lunch', 150.0, '2026-11-13 13:05:00', 165.0),
(1, 3, 'snack', 100.0, '2026-11-13 16:00:00', 52.0);

INSERT INTO reports (client_id, trainer_id, period_start, period_end, pdf_url, status) VALUES 
(1, 2, '2026-11-01', '2026-11-13', 'https://wellalign-storage.com/reports/report_1.pdf', 'pending');