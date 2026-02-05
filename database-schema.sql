-- InnerveCTF Database Schema
-- Run this in Supabase SQL Editor (https://supabase.com/dashboard -> SQL Editor)
-- WARNING: This will DELETE all existing data and recreate tables from scratch!

-- Drop existing tables (in reverse order of dependencies)
DROP TABLE IF EXISTS public.leaderboard CASCADE;
DROP TABLE IF EXISTS public.trek_progress CASCADE;
DROP TABLE IF EXISTS public.team_progress CASCADE;
DROP TABLE IF EXISTS public.questions CASCADE;
DROP TABLE IF EXISTS public.leagues CASCADE;
DROP TABLE IF EXISTS public.treks CASCADE;
DROP TABLE IF EXISTS public.users CASCADE;

-- 1. Create users table
CREATE TABLE public.users (
    id BIGSERIAL PRIMARY KEY,
    team_name TEXT UNIQUE NOT NULL,
    email TEXT UNIQUE NOT NULL,
    password TEXT NOT NULL,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- 2. Create treks table (Dev, DSA, ML, Systems)
CREATE TABLE public.treks (
    id BIGSERIAL PRIMARY KEY,
    name TEXT UNIQUE NOT NULL,
    description TEXT,
    icon TEXT,
    display_order INTEGER NOT NULL,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- 3. Create leagues table (Bronze, Silver, Gold)
CREATE TABLE public.leagues (
    id BIGSERIAL PRIMARY KEY,
    trek_id BIGINT REFERENCES public.treks(id) ON DELETE CASCADE,
    name TEXT NOT NULL,
    unlock_points INTEGER NOT NULL DEFAULT 0,
    display_order INTEGER NOT NULL,
    color TEXT,
    description TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    UNIQUE(trek_id, name)
);

-- 4. Create questions table
CREATE TABLE public.questions (
    id BIGSERIAL PRIMARY KEY,
    trek_id BIGINT REFERENCES public.treks(id) ON DELETE CASCADE,
    league_id BIGINT REFERENCES public.leagues(id) ON DELETE CASCADE,
    question_text TEXT NOT NULL,
    answer TEXT NOT NULL,
    points INTEGER NOT NULL DEFAULT 10,
    difficulty TEXT,
    display_order INTEGER,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- 5. Create team_progress table
CREATE TABLE public.team_progress (
    id BIGSERIAL PRIMARY KEY,
    team_id BIGINT REFERENCES public.users(id) ON DELETE CASCADE,
    question_id BIGINT REFERENCES public.questions(id) ON DELETE CASCADE,
    trek_id BIGINT REFERENCES public.treks(id) ON DELETE CASCADE,
    attempts INTEGER DEFAULT 0,
    is_solved BOOLEAN DEFAULT FALSE,
    points_earned INTEGER DEFAULT 0,
    solved_at TIMESTAMPTZ,
    last_attempt_at TIMESTAMPTZ DEFAULT NOW(),
    created_at TIMESTAMPTZ DEFAULT NOW(),
    UNIQUE(team_id, question_id)
);

-- 6. Create trek_progress table (tracks points per trek for each team)
CREATE TABLE public.trek_progress (
    id BIGSERIAL PRIMARY KEY,
    team_id BIGINT REFERENCES public.users(id) ON DELETE CASCADE,
    trek_id BIGINT REFERENCES public.treks(id) ON DELETE CASCADE,
    total_points INTEGER DEFAULT 0,
    questions_solved INTEGER DEFAULT 0,
    current_league_id BIGINT REFERENCES public.leagues(id),
    last_updated TIMESTAMPTZ DEFAULT NOW(),
    UNIQUE(team_id, trek_id)
);

-- 7. Create leaderboard table
CREATE TABLE public.leaderboard (
    id BIGSERIAL PRIMARY KEY,
    team_id BIGINT REFERENCES public.users(id) ON DELETE CASCADE UNIQUE,
    total_score INTEGER DEFAULT 0,
    questions_solved INTEGER DEFAULT 0,
    last_updated TIMESTAMPTZ DEFAULT NOW()
);

-- 8. Create RPC function to update team scores
CREATE EXTENSION IF NOT EXISTS pgcrypto;
CREATE OR REPLACE FUNCTION update_team_score(p_team_id BIGINT, p_trek_id BIGINT, p_points INTEGER)
RETURNS VOID AS $$
DECLARE
    v_new_total INTEGER;
    v_new_league_id BIGINT;
BEGIN
    -- Update trek-specific progress
    INSERT INTO public.trek_progress (team_id, trek_id, total_points, questions_solved, last_updated)
    VALUES (p_team_id, p_trek_id, p_points, 1, NOW())
    ON CONFLICT (team_id, trek_id) 
    DO UPDATE SET 
        total_points = trek_progress.total_points + p_points,
        questions_solved = trek_progress.questions_solved + 1,
        last_updated = NOW()
    RETURNING total_points INTO v_new_total;
    
    -- Determine current league based on points
    SELECT id INTO v_new_league_id
    FROM public.leagues
    WHERE trek_id = p_trek_id AND unlock_points <= v_new_total
    ORDER BY unlock_points DESC
    LIMIT 1;
    
    -- Update current league
    UPDATE public.trek_progress
    SET current_league_id = v_new_league_id
    WHERE team_id = p_team_id AND trek_id = p_trek_id;
    
    -- Update overall leaderboard
    INSERT INTO public.leaderboard (team_id, total_score, questions_solved, last_updated)
    VALUES (p_team_id, p_points, 1, NOW())
    ON CONFLICT (team_id) 
    DO UPDATE SET 
        total_score = leaderboard.total_score + p_points,
        questions_solved = leaderboard.questions_solved + 1,
        last_updated = NOW();
END;
$$ LANGUAGE plpgsql;

-- 8b. Secure answer submission (server-side validation)
CREATE OR REPLACE FUNCTION submit_answer_secure(
    p_team_id BIGINT,
    p_question_id BIGINT,
    p_submitted_answer TEXT
)
RETURNS TABLE(success BOOLEAN, is_correct BOOLEAN, points_earned INTEGER, attempts INTEGER, message TEXT) AS $$
DECLARE
    q RECORD;
    progress RECORD;
    new_attempts INTEGER;
    max_attempts INTEGER := 25;
    is_match BOOLEAN := FALSE;
BEGIN
    IF NOT EXISTS (SELECT 1 FROM public.users u WHERE u.id = p_team_id) THEN
        RETURN QUERY SELECT FALSE, FALSE, 0, 0, 'Team not found. Please sign in again.';
        RETURN;
    END IF;

    SELECT id, trek_id, league_id, points, answer
    INTO q
    FROM public.questions
    WHERE id = p_question_id;

    IF q.id IS NULL THEN
        RETURN QUERY SELECT FALSE, FALSE, 0, 0, 'Question not found';
        RETURN;
    END IF;

    SELECT tp.attempts, tp.is_solved
    INTO progress
    FROM public.team_progress tp
    WHERE tp.team_id = p_team_id AND tp.question_id = p_question_id;

    IF progress.is_solved = TRUE THEN
        RETURN QUERY SELECT FALSE, TRUE, q.points, COALESCE(progress.attempts, 0) AS attempts, 'Question already solved';
        RETURN;
    END IF;

    new_attempts := COALESCE(progress.attempts, 0) + 1;

    IF new_attempts > max_attempts THEN
        RETURN QUERY SELECT FALSE, FALSE, 0, new_attempts AS attempts, 'Maximum attempts reached';
        RETURN;
    END IF;

    IF q.answer LIKE '$2%' THEN
        is_match := crypt(p_submitted_answer, q.answer) = q.answer
            OR crypt(lower(p_submitted_answer), q.answer) = q.answer;
    ELSE
        is_match := lower(p_submitted_answer) = lower(q.answer);
    END IF;

    INSERT INTO public.team_progress (
        team_id,
        question_id,
        trek_id,
        attempts,
        is_solved,
        points_earned,
        solved_at,
        last_attempt_at
    ) VALUES (
        p_team_id,
        p_question_id,
        q.trek_id,
        new_attempts,
        is_match,
        CASE WHEN is_match THEN q.points ELSE 0 END,
        CASE WHEN is_match THEN NOW() ELSE NULL END,
        NOW()
    )
    ON CONFLICT (team_id, question_id)
    DO UPDATE SET
        attempts = new_attempts,
        is_solved = is_match,
        points_earned = CASE WHEN is_match THEN q.points ELSE team_progress.points_earned END,
        solved_at = CASE WHEN is_match THEN NOW() ELSE team_progress.solved_at END,
        last_attempt_at = NOW();

    IF is_match THEN
        PERFORM update_team_score(p_team_id, q.trek_id, q.points);
        RETURN QUERY SELECT TRUE, TRUE, q.points, new_attempts AS attempts, 'Correct answer! Points awarded.';
    ELSE
        RETURN QUERY SELECT TRUE, FALSE, 0, new_attempts AS attempts, 'Incorrect answer. Try again!';
    END IF;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

GRANT EXECUTE ON FUNCTION public.submit_answer_secure(BIGINT, BIGINT, TEXT) TO anon, authenticated;

-- 9. Create indexes for better performance
CREATE INDEX IF NOT EXISTS idx_questions_trek ON public.questions(trek_id);
CREATE INDEX IF NOT EXISTS idx_questions_league ON public.questions(league_id);
CREATE INDEX IF NOT EXISTS idx_leagues_trek ON public.leagues(trek_id);
CREATE INDEX IF NOT EXISTS idx_progress_team ON public.team_progress(team_id);
CREATE INDEX IF NOT EXISTS idx_progress_question ON public.team_progress(question_id);
CREATE INDEX IF NOT EXISTS idx_trek_progress_team ON public.trek_progress(team_id);
CREATE INDEX IF NOT EXISTS idx_trek_progress_trek ON public.trek_progress(trek_id);
CREATE INDEX IF NOT EXISTS idx_leaderboard_score ON public.leaderboard(total_score DESC);

-- 10. Enable Row Level Security (RLS)
ALTER TABLE public.users ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.treks ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.leagues ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.questions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.team_progress ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.trek_progress ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.leaderboard ENABLE ROW LEVEL SECURITY;

-- 11. Create RLS Policies (allow all for now - adjust based on your needs)
CREATE POLICY "Enable read access for all users" ON public.users FOR SELECT USING (true);
CREATE POLICY "Enable insert for all users" ON public.users FOR INSERT WITH CHECK (true);

CREATE POLICY "Enable read access for all treks" ON public.treks FOR SELECT USING (true);

CREATE POLICY "Enable read access for all leagues" ON public.leagues FOR SELECT USING (true);

CREATE POLICY "Enable read access for all questions" ON public.questions FOR SELECT USING (true);

CREATE POLICY "Enable all access for team_progress" ON public.team_progress FOR ALL USING (true);

CREATE POLICY "Enable all access for trek_progress" ON public.trek_progress FOR ALL USING (true);

CREATE POLICY "Enable read access for leaderboard" ON public.leaderboard FOR SELECT USING (true);
CREATE POLICY "Enable insert/update for leaderboard" ON public.leaderboard FOR ALL USING (true);

-- 12. Insert Treks
INSERT INTO public.treks (name, description, icon, display_order) VALUES
('Dev', 'Web Development & Programming Challenges', '💻', 1),
('DSA', 'Data Structures & Algorithms', '🧮', 2),
('ML', 'Machine Learning & AI', '🤖', 3),
('Systems', 'Operating Systems & Computer Architecture', '⚙️', 4);

-- 13. Insert Leagues for Each Trek
-- Dev Trek Leagues
INSERT INTO public.leagues (trek_id, name, unlock_points, display_order, color, description) VALUES
((SELECT id FROM public.treks WHERE name = 'Dev'), 'Bronze', 0, 1, '#CD7F32', 'Beginner level challenges'),
((SELECT id FROM public.treks WHERE name = 'Dev'), 'Silver', 1000, 2, '#C0C0C0', 'Intermediate challenges'),
((SELECT id FROM public.treks WHERE name = 'Dev'), 'Gold', 2500, 3, '#FFD700', 'Advanced challenges');

-- DSA Trek Leagues
INSERT INTO public.leagues (trek_id, name, unlock_points, display_order, color, description) VALUES
((SELECT id FROM public.treks WHERE name = 'DSA'), 'Bronze', 0, 1, '#CD7F32', 'Basic data structures'),
((SELECT id FROM public.treks WHERE name = 'DSA'), 'Silver', 1000, 2, '#C0C0C0', 'Intermediate algorithms'),
((SELECT id FROM public.treks WHERE name = 'DSA'), 'Gold', 2500, 3, '#FFD700', 'Advanced problems');

-- ML Trek Leagues
INSERT INTO public.leagues (trek_id, name, unlock_points, display_order, color, description) VALUES
((SELECT id FROM public.treks WHERE name = 'ML'), 'Bronze', 0, 1, '#CD7F32', 'ML fundamentals'),
((SELECT id FROM public.treks WHERE name = 'ML'), 'Silver', 1000, 2, '#C0C0C0', 'Model building'),
((SELECT id FROM public.treks WHERE name = 'ML'), 'Gold', 2500, 3, '#FFD700', 'Advanced ML');

-- Systems Trek Leagues
INSERT INTO public.leagues (trek_id, name, unlock_points, display_order, color, description) VALUES
((SELECT id FROM public.treks WHERE name = 'Systems'), 'Bronze', 0, 1, '#CD7F32', 'Basic OS concepts'),
((SELECT id FROM public.treks WHERE name = 'Systems'), 'Silver', 1000, 2, '#C0C0C0', 'System internals'),
((SELECT id FROM public.treks WHERE name = 'Systems'), 'Gold', 2500, 3, '#FFD700', 'Advanced systems');
-- ============================================================================
-- 14. Insert Sample Questions
-- ============================================================================

-- DEV TREK - Bronze League Questions
INSERT INTO public.questions (trek_id, league_id, question_text, answer, points, difficulty, display_order) VALUES
((SELECT id FROM public.treks WHERE name = 'Dev'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'Dev') AND name = 'Bronze'),
 'What is the full form of HTML?', 'HyperText Markup Language', 510, 'easy', 1),

((SELECT id FROM public.treks WHERE name = 'Dev'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'Dev') AND name = 'Bronze'),
 'What color is #FF0000 in CSS?', 'red', 75, 'easy', 2),

((SELECT id FROM public.treks WHERE name = 'Dev'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'Dev') AND name = 'Bronze'),
 'Which keyword is used to declare a constant in JavaScript?', 'const', 100, 'easy', 3),

((SELECT id FROM public.treks WHERE name = 'Dev'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'Dev') AND name = 'Bronze'),
 'What HTTP status code indicates success?', '200', 125, 'easy', 4),

((SELECT id FROM public.treks WHERE name = 'Dev'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'Dev') AND name = 'Bronze'),
 'What git command is used to save changes?', 'commit', 150, 'easy', 5);

-- DEV TREK - Silver League Questions
INSERT INTO public.questions (trek_id, league_id, question_text, answer, points, difficulty, display_order) VALUES
((SELECT id FROM public.treks WHERE name = 'Dev'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'Dev') AND name = 'Silver'),
 'What React hook is used for side effects?', 'useEffect', 2000, 'medium', 1),

((SELECT id FROM public.treks WHERE name = 'Dev'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'Dev') AND name = 'Silver'),
 'Which HTTP method is used to update a resource?', 'PUT', 225, 'medium', 2),

((SELECT id FROM public.treks WHERE name = 'Dev'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'Dev') AND name = 'Silver'),
 'What SQL keyword retrieves data from a database?', 'SELECT', 250, 'medium', 3),

((SELECT id FROM public.treks WHERE name = 'Dev'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'Dev') AND name = 'Silver'),
 'What does JWT stand for?', 'JSON Web Token', 275, 'medium', 4),

((SELECT id FROM public.treks WHERE name = 'Dev'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'Dev') AND name = 'Silver'),
 'What command installs all dependencies from package.json?', 'npm install', 300, 'medium', 5);

-- DEV TREK - Gold League Questions
INSERT INTO public.questions (trek_id, league_id, question_text, answer, points, difficulty, display_order) VALUES
((SELECT id FROM public.treks WHERE name = 'Dev'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'Dev') AND name = 'Gold'),
 'What keyword is used to wait for a promise in async functions?', 'await', 400, 'hard', 1),

((SELECT id FROM public.treks WHERE name = 'Dev'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'Dev') AND name = 'Gold'),
 'What port does WebSocket typically use for secure connections?', '443', 450, 'hard', 2),

((SELECT id FROM public.treks WHERE name = 'Dev'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'Dev') AND name = 'Gold'),
 'What file defines a Docker image?', 'Dockerfile', 500, 'hard', 3),

((SELECT id FROM public.treks WHERE name = 'Dev'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'Dev') AND name = 'Gold'),
 'In GraphQL, what is used to modify data?', 'mutation', 550, 'hard', 4),

((SELECT id FROM public.treks WHERE name = 'Dev'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'Dev') AND name = 'Gold'),
 'What does CI stand for in CI/CD?', 'Continuous Integration', 600, 'hard', 5);

-- ============================================================================
-- ML TREK - Bronze League Questions
INSERT INTO public.questions (trek_id, league_id, question_text, answer, points, difficulty, display_order) VALUES
((SELECT id FROM public.treks WHERE name = 'ML'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'ML') AND name = 'Bronze'),
 'What type of ML uses labeled data?', 'supervised', 50, 'easy', 1),

((SELECT id FROM public.treks WHERE name = 'ML'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'ML') AND name = 'Bronze'),
 'What does linear regression predict?', 'continuous values', 75, 'easy', 2),

((SELECT id FROM public.treks WHERE name = 'ML'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'ML') AND name = 'Bronze'),
 'What algorithm is used for binary classification?', 'logistic regression', 100, 'easy', 3),

((SELECT id FROM public.treks WHERE name = 'ML'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'ML') AND name = 'Bronze'),
 'What percentage is typically used for training data?', '80', 125, 'easy', 4),

((SELECT id FROM public.treks WHERE name = 'ML'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'ML') AND name = 'Bronze'),
 'What happens when a model learns training data too well?', 'overfitting', 150, 'easy', 5);

-- ML TREK - Silver League Questions
INSERT INTO public.questions (trek_id, league_id, question_text, answer, points, difficulty, display_order) VALUES
((SELECT id FROM public.treks WHERE name = 'ML'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'ML') AND name = 'Silver'),
 'What activation function is most common in hidden layers?', 'ReLU', 200, 'medium', 1),

((SELECT id FROM public.treks WHERE name = 'ML'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'ML') AND name = 'Silver'),
 'What does gradient descent minimize?', 'loss function', 225, 'medium', 2),

((SELECT id FROM public.treks WHERE name = 'ML'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'ML') AND name = 'Silver'),
 'What metric measures node impurity?', 'Gini', 250, 'medium', 3),

((SELECT id FROM public.treks WHERE name = 'ML'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'ML') AND name = 'Silver'),
 'What algorithm is used for clustering?', 'K-Means', 275, 'medium', 4),

((SELECT id FROM public.treks WHERE name = 'ML'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'ML') AND name = 'Silver'),
 'What are the two main types of regularization?', 'L1 and L2', 300, 'medium', 5);

-- ML TREK - Gold League Questions
INSERT INTO public.questions (trek_id, league_id, question_text, answer, points, difficulty, display_order) VALUES
((SELECT id FROM public.treks WHERE name = 'ML'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'ML') AND name = 'Gold'),
 'What layer reduces spatial dimensions in CNN?', 'pooling', 400, 'hard', 1),

((SELECT id FROM public.treks WHERE name = 'ML'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'ML') AND name = 'Gold'),
 'What problem do LSTMs solve in RNNs?', 'vanishing gradient', 450, 'hard', 2),

((SELECT id FROM public.treks WHERE name = 'ML'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'ML') AND name = 'Gold'),
 'What technique combines multiple weak learners?', 'boosting', 500, 'hard', 3),

((SELECT id FROM public.treks WHERE name = 'ML'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'ML') AND name = 'Gold'),
 'What mechanism allows models to focus on relevant parts?', 'attention', 550, 'hard', 4),

((SELECT id FROM public.treks WHERE name = 'ML'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'ML') AND name = 'Gold'),
 'What large model is used for NLP tasks?', 'BERT', 600, 'hard', 5);

-- ============================================================================
-- SYSTEMS TREK - Bronze League Questions
INSERT INTO public.questions (trek_id, league_id, question_text, answer, points, difficulty, display_order) VALUES
((SELECT id FROM public.treks WHERE name = 'Systems'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'Systems') AND name = 'Bronze'),
 'What is the core of an operating system called?', 'kernel', 50, 'easy', 1),

((SELECT id FROM public.treks WHERE name = 'Systems'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'Systems') AND name = 'Bronze'),
 'What is lighter than a process?', 'thread', 75, 'easy', 2),

((SELECT id FROM public.treks WHERE name = 'Systems'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'Systems') AND name = 'Bronze'),
 'What is the fastest type of memory?', 'cache', 100, 'easy', 3),

((SELECT id FROM public.treks WHERE name = 'Systems'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'Systems') AND name = 'Bronze'),
 'What structure organizes files hierarchically?', 'directory tree', 125, 'easy', 4),

((SELECT id FROM public.treks WHERE name = 'Systems'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'Systems') AND name = 'Bronze'),
 'What algorithm gives each process equal CPU time?', 'Round Robin', 150, 'easy', 5);

-- SYSTEMS TREK - Silver League Questions
INSERT INTO public.questions (trek_id, league_id, question_text, answer, points, difficulty, display_order) VALUES
((SELECT id FROM public.treks WHERE name = 'Systems'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'Systems') AND name = 'Silver'),
 'What technique allows using disk as RAM?', 'paging', 200, 'medium', 1),

((SELECT id FROM public.treks WHERE name = 'Systems'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'Systems') AND name = 'Silver'),
 'How many conditions must hold for deadlock?', '4', 225, 'medium', 2),

((SELECT id FROM public.treks WHERE name = 'Systems'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'Systems') AND name = 'Silver'),
 'What mechanism handles asynchronous events?', 'interrupt', 250, 'medium', 3),

((SELECT id FROM public.treks WHERE name = 'Systems'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'Systems') AND name = 'Silver'),
 'What mechanism allows processes to share data?', 'shared memory', 275, 'medium', 4),

((SELECT id FROM public.treks WHERE name = 'Systems'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'Systems') AND name = 'Silver'),
 'What algorithm moves disk head like an elevator?', 'SCAN', 300, 'medium', 5);

-- SYSTEMS TREK - Gold League Questions
INSERT INTO public.questions (trek_id, league_id, question_text, answer, points, difficulty, display_order) VALUES
((SELECT id FROM public.treks WHERE name = 'Systems'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'Systems') AND name = 'Gold'),
 'What algorithm replaces the least recently used page?', 'LRU', 400, 'hard', 1),

((SELECT id FROM public.treks WHERE name = 'Systems'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'Systems') AND name = 'Gold'),
 'What primitive provides mutual exclusion?', 'mutex', 450, 'hard', 2),

((SELECT id FROM public.treks WHERE name = 'Systems'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'Systems') AND name = 'Gold'),
 'What structure tracks free disk blocks?', 'bitmap', 500, 'hard', 3),

((SELECT id FROM public.treks WHERE name = 'Systems'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'Systems') AND name = 'Gold'),
 'What table maps logical to physical addresses?', 'segment table', 550, 'hard', 4),

((SELECT id FROM public.treks WHERE name = 'Systems'), 
 (SELECT id FROM public.leagues WHERE trek_id = (SELECT id FROM public.treks WHERE name = 'Systems') AND name = 'Gold'),
 'What is saved during context switch?', 'PCB', 600, 'hard', 5);

